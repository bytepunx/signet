"""The TLS side of a dialed workload connection, in the process (ADR-0010).

grpc-python accepts a server certificate with a DNS name or IP address SAN only,
and signet's has one SPIFFE URI SAN. So a connection to signet is made here,
with Python's ``ssl``, and grpc-python talks to this bridge in plaintext over a
unix socket that only the process's own user can reach. The bridge presents the
client SVID, trusts the trust bundle, and in place of the hostname check
requires that the server's certificate has exactly one URI SAN, a SPIFFE ID that
is a member of the trust domain, as go-spiffe's ``AuthorizeMemberOf`` does.

A bridge serves one SVID and trust bundle, and ends each connection at its
``deadline``, or one ``expiry_margin`` before the first certificate of the
server's verified chain expires, trust anchor included, whichever is first
(ADR-0009). A connection whose chain cannot be read is refused.
"""

from __future__ import annotations

import logging
import os
import select
import shutil
import socket
import ssl
import struct
import tempfile
import threading
from datetime import datetime, timedelta, timezone
from typing import Callable, List, Optional, Tuple
from urllib.parse import urlsplit

from .errors import SignetError

_logger = logging.getLogger(__name__)

# The longest a connection waits to reach the target and to finish the TLS
# handshake.
_CONNECT_SECONDS = 10.0
_HANDSHAKE_SECONDS = 10.0

# The longest a connection's loop sleeps before it reads the wall clock again,
# so that a suspended host or a clock set forward is noticed.
_CLOCK_CHECK_SECONDS = 1.0

_CHUNK = 65536

def _utc_now() -> datetime:
    return datetime.now(timezone.utc)


class _Refused(Exception):
    """A connection that was not made, and why."""


def spiffe_id_of(leaf, trust_domain: str) -> str:
    """Returns the SPIFFE ID of ``leaf``, a certificate from ``cryptography``.

    Raises:
        _Refused: unless the certificate is not a CA's and has exactly one URI
            SAN, a SPIFFE ID with a path that is a member of ``trust_domain``.
    """
    from cryptography import x509

    try:
        basic = leaf.extensions.get_extension_for_class(x509.BasicConstraints)
        if basic.value.ca:
            raise _Refused("the server's certificate is a CA certificate")
    except x509.ExtensionNotFound:
        pass
    try:
        san = leaf.extensions.get_extension_for_class(x509.SubjectAlternativeName)
        uris = san.value.get_values_for_type(x509.UniformResourceIdentifier)
    except x509.ExtensionNotFound:
        uris = []
    if len(uris) != 1:
        raise _Refused(
            f"the server's certificate has {len(uris)} URI SANs, and a SPIFFE "
            f"ID has exactly one"
        )
    parts = urlsplit(uris[0])
    if (
        parts.scheme != "spiffe"
        or not parts.netloc
        or parts.query
        or parts.fragment
        or not parts.path.startswith("/")
        or "?" in uris[0]
        or "#" in uris[0]
    ):
        raise _Refused(f"the server's URI SAN {uris[0]!r} is not a SPIFFE ID")
    if parts.netloc != trust_domain:
        raise _Refused(
            f"the server's SPIFFE ID {uris[0]!r} is not a member of trust "
            f"domain {trust_domain!r}"
        )
    return uris[0]


def _split_target(target: str) -> Tuple[str, int]:
    host, sep, port = target.rpartition(":")
    host = host.strip("[]")
    if not sep or not host or not port.isdigit():
        raise SignetError(
            f"signet: the target {target!r} is not host:port, which is what a "
            f"dialed workload channel connects to"
        )
    return host, int(port)


class _Connection:
    """One grpc connection to the bridge, and the TLS connection behind it."""

    def __init__(self, app: socket.socket) -> None:
        self.app = app
        self.tls: Optional[ssl.SSLSocket] = None
        self.peer_not_after: Optional[datetime] = None
        self.peer_spiffe_id: Optional[str] = None
        self.closed = threading.Event()
        self.thread: Optional[threading.Thread] = None

    def close(self) -> None:
        """Ends the connection from any thread. Its own thread closes the sockets."""
        self.closed.set()
        for sock in (self.app, self.tls):
            if sock is None:
                continue
            try:
                sock.shutdown(socket.SHUT_RDWR)
            except OSError:
                pass  # already closed, or never connected


class TlsBridge:
    """Listens on a unix socket and makes each connection grpc opens to it a
    verified TLS connection to ``target``.

    ``svid`` has ``private_key`` and ``cert_chain``, and ``authorities`` are the
    trust bundle's certificates, as ``spiffe.X509Source`` gives them.

    Raises:
        SignetError: if ``target`` is not ``host:port``, or the SVID's chain and
            key cannot be loaded.
    """

    def __init__(
        self,
        target: str,
        svid,
        authorities,
        trust_domain: str,
        deadline: datetime,
        *,
        expiry_margin: timedelta = timedelta(seconds=1),
        now: Callable[[], datetime] = _utc_now,
    ) -> None:
        self._host, self._port = _split_target(target)
        self._trust_domain = trust_domain
        self._deadline = deadline
        self._expiry_margin = expiry_margin
        self._now = now
        self._mu = threading.Lock()
        self._connections: List[_Connection] = []
        self._closed = threading.Event()
        self.refusal: Optional[str] = None
        """Why the latest connection was refused, or ``None``."""

        self._directory = tempfile.mkdtemp(prefix="signet-")  # mode 0700
        try:
            self._context = self._tls_context(svid, authorities)
            self._path = os.path.join(self._directory, "bridge.sock")
            self._listener = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
            self._listener.bind(self._path)
            os.chmod(self._path, 0o600)
            self._listener.listen()
            self._listener.settimeout(0.2)
        except BaseException:
            shutil.rmtree(self._directory, ignore_errors=True)
            raise
        self._accepter = threading.Thread(
            target=self._accept, daemon=True, name="signet-tls-bridge"
        )
        self._accepter.start()

    @property
    def address(self) -> str:
        """The grpc target of the bridge's socket."""
        return f"unix:{self._path}"

    @property
    def directory(self) -> str:
        """The private directory that holds the socket, gone once closed."""
        return self._directory

    @property
    def peer_not_after(self) -> Optional[datetime]:
        """When the first certificate of the newest verified server chain, trust
        anchor included, expires, or ``None``.
        """
        with self._mu:
            for connection in reversed(self._connections):
                if connection.peer_not_after is not None:
                    return connection.peer_not_after
        return None

    def close(self) -> None:
        """Ends every connection and removes the socket and its directory."""
        self._closed.set()
        self._accepter.join()
        self._listener.close()
        with self._mu:
            connections = list(self._connections)
        for connection in connections:
            connection.close()
        for connection in connections:
            if connection.thread is not None:
                connection.thread.join()
        shutil.rmtree(self._directory, ignore_errors=True)

    def _tls_context(self, svid, authorities) -> ssl.SSLContext:
        from cryptography.hazmat.primitives import serialization

        context = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
        context.check_hostname = False  # replaced by the SPIFFE ID check
        context.verify_mode = ssl.CERT_REQUIRED
        context.set_alpn_protocols(["h2"])
        context.load_verify_locations(
            cadata="".join(
                c.public_bytes(serialization.Encoding.PEM).decode()
                for c in authorities
            )
        )
        # ssl loads a certificate and key from files only. They are written in
        # the private directory, and removed as soon as ssl has read them.
        chain_file = os.path.join(self._directory, "chain.pem")
        key_file = os.path.join(self._directory, "key.pem")
        try:
            self._write(
                chain_file,
                b"".join(
                    c.public_bytes(serialization.Encoding.PEM) for c in svid.cert_chain
                ),
            )
            self._write(
                key_file,
                svid.private_key.private_bytes(
                    encoding=serialization.Encoding.PEM,
                    format=serialization.PrivateFormat.PKCS8,
                    encryption_algorithm=serialization.NoEncryption(),
                ),
            )
            try:
                context.load_cert_chain(chain_file, key_file)
            except (ssl.SSLError, OSError) as e:
                raise SignetError(f"signet: load the SPIFFE SVID: {e}") from e
        finally:
            for path in (chain_file, key_file):
                try:
                    os.unlink(path)
                except FileNotFoundError:
                    pass
        return context

    @staticmethod
    def _write(path: str, data: bytes) -> None:
        descriptor = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
        with os.fdopen(descriptor, "wb") as f:
            f.write(data)

    def _accept(self) -> None:
        while not self._closed.is_set():
            try:
                app, _ = self._listener.accept()
            except socket.timeout:
                continue
            except OSError:
                return  # closed
            connection = _Connection(app)
            connection.thread = threading.Thread(
                target=self._serve,
                args=(connection,),
                daemon=True,
                name="signet-tls-bridge-connection",
            )
            with self._mu:
                self._connections = [c for c in self._connections if c.thread.is_alive()]
                self._connections.append(connection)
            connection.thread.start()

    def _serve(self, connection: _Connection) -> None:
        app = connection.app
        try:
            try:
                self._check_peer_user(app)
                self._open(connection)
            except _Refused as e:
                self._refuse(connection, str(e))
                return
            self._copy(connection)
        finally:
            for sock in (connection.tls, app):
                if sock is not None:
                    sock.close()
            connection.closed.set()

    @staticmethod
    def _check_peer_user(app: socket.socket) -> None:
        """Refuses a caller that is not this process's user, where the
        platform says who the caller is.
        """
        if not hasattr(socket, "SO_PEERCRED") or not hasattr(os, "getuid"):
            return
        _, uid, _ = struct.unpack(
            "3i", app.getsockopt(socket.SOL_SOCKET, socket.SO_PEERCRED, struct.calcsize("3i"))
        )
        if uid != os.getuid():
            raise _Refused("the caller of the bridge's socket is another user")

    def _open(self, connection: _Connection) -> None:
        """Makes and verifies the TLS connection behind ``connection``."""
        from cryptography import x509

        try:
            raw = socket.create_connection(
                (self._host, self._port), timeout=_CONNECT_SECONDS
            )
        except OSError as e:
            raise _Refused(f"connect to {self._host}:{self._port}: {e}") from e
        try:
            raw.settimeout(_HANDSHAKE_SECONDS)
            tls = self._context.wrap_socket(raw, server_hostname=None)
        except (ssl.SSLError, OSError) as e:
            raw.close()
            raise _Refused(f"TLS handshake with {self._host}:{self._port}: {e}") from e
        connection.tls = tls
        try:
            leaf = x509.load_der_x509_certificate(tls.getpeercert(binary_form=True))
            connection.peer_spiffe_id = spiffe_id_of(leaf, self._trust_domain)
            chain = [x509.load_der_x509_certificate(d) for d in self._verified_chain(tls)]
        except _Refused:
            raise
        except Exception as e:
            raise _Refused(f"read the server's certificate: {e}") from e
        if tls.selected_alpn_protocol() != "h2":
            raise _Refused("the server did not negotiate HTTP/2")
        connection.peer_not_after = min(c.not_valid_after_utc for c in chain)
        self.refusal = None

    @staticmethod
    def _verified_chain(tls: ssl.SSLSocket) -> List[bytes]:
        """Returns the DER of the chain ``ssl`` verified, the leaf first and the
        trust anchor last.

        Python 3.13 has this on ``SSLSocket``. Before it, only the private
        ``_sslobj`` has it, with ``_ssl.Certificate`` items (probed in 3.10).

        Raises:
            _Refused: if this Python cannot give the chain, or it is empty.
        """
        public = getattr(tls, "get_verified_chain", None)
        if public is not None:
            chain = list(public())
        else:
            private = getattr(getattr(tls, "_sslobj", None), "get_verified_chain", None)
            if private is None:
                raise _Refused(
                    "this Python cannot give the server's verified certificate "
                    "chain, so its expiry cannot be watched"
                )
            chain = [c.public_bytes(ssl._ssl.ENCODING_DER) for c in private()]
        if not chain:
            raise _Refused("the server's verified certificate chain is empty")
        return chain

    def _refuse(self, connection: _Connection, reason: str) -> None:
        """Closes grpc's connection before the HTTP/2 handshake, which grpc
        reports as ``UNAVAILABLE`` at once, and keeps the reason.
        """
        self.refusal = reason
        _logger.warning("tls bridge refused a connection", extra={"reason": reason})
        connection.close()

    def _cut_time(self, connection: _Connection) -> datetime:
        return min(self._deadline, connection.peer_not_after) - self._expiry_margin

    def _copy(self, connection: _Connection) -> None:
        """Copies bytes between grpc and the server until either ends, or the
        connection's cut time passes.
        """
        app, tls = connection.app, connection.tls
        cut = self._cut_time(connection)
        tls.setblocking(False)
        try:
            while not connection.closed.is_set():
                remaining = (cut - self._now()).total_seconds()
                if remaining <= 0:
                    return
                if tls.pending():
                    readable = [tls]  # decrypted bytes select cannot see
                else:
                    readable = select.select(
                        [app, tls], [], [], min(remaining, _CLOCK_CHECK_SECONDS)
                    )[0]
                if tls in readable and not self._tls_to_app(tls, app):
                    return
                if app in readable and not self._app_to_tls(app, tls, cut):
                    return
        except OSError:
            return  # either end went away, or the bridge closed

    @staticmethod
    def _tls_to_app(tls: ssl.SSLSocket, app: socket.socket) -> bool:
        """Copies what the server has sent. False when the server is done."""
        while True:
            try:
                data = tls.recv(_CHUNK)
            except (ssl.SSLWantReadError, ssl.SSLWantWriteError):
                return True
            except ssl.SSLZeroReturnError:
                return False
            if not data:
                return False
            app.sendall(data)
            if not tls.pending():
                return True

    def _app_to_tls(self, app: socket.socket, tls: ssl.SSLSocket, cut: datetime) -> bool:
        """Copies what grpc has sent. False when grpc is done."""
        data = app.recv(_CHUNK)
        if not data:
            return False
        view = memoryview(data)
        while view:
            if self._now() >= cut:
                return False
            try:
                view = view[tls.send(view):]
            except ssl.SSLWantWriteError:
                select.select([], [tls], [], _CLOCK_CHECK_SECONDS)
            except ssl.SSLWantReadError:
                select.select([tls], [], [], _CLOCK_CHECK_SECONDS)
        return True
