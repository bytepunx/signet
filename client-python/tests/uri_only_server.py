"""A TLS gRPC server whose certificate is what signet's is: one SPIFFE URI SAN,
and no DNS name, IP address, or common name that names the host (I-0051).

Real TLS handshakes, no SPIRE. The server is two pieces, as in
test_workload_expiry.py: a TLS front that requires a client certificate, and
behind it a gRPC server that answers ``GetSecret`` in plaintext. A test picks
the SANs of the server certificate and the authority that signs it, so that the
same server also stands in for a signet of another trust domain, one with a DNS
name and no URI, one with two URIs, and one the bundle does not validate.
"""

from __future__ import annotations

import datetime
import os
import select
import socket
import ssl
import tempfile
import threading
from concurrent import futures
from types import SimpleNamespace
from typing import List, Optional

import grpc
from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.x509.oid import NameOID

from signet.v1 import secrets_pb2 as pb
from signet.v1 import secrets_pb2_grpc

SERVER_ID = "spiffe://example.org/ns/signet/sa/signet"
CLIENT_ID = "spiffe://example.org/ns/default/sa/workload"
LIFETIME = datetime.timedelta(minutes=10)
SECRET_VALUE = b"the-secret"


def now() -> datetime.datetime:
    return datetime.datetime.now(datetime.timezone.utc)


def pem(cert: x509.Certificate) -> bytes:
    return cert.public_bytes(serialization.Encoding.PEM)


def key_pem(key) -> bytes:
    return key.private_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption(),
    )


def uri_sans(*spiffe_ids: str) -> x509.SubjectAlternativeName:
    """A SAN extension holding one URI per SPIFFE ID."""
    return x509.SubjectAlternativeName(
        [x509.UniformResourceIdentifier(i) for i in spiffe_ids]
    )


class Ca:
    """A certificate authority that signs leaves with the SANs a test names."""

    def __init__(self, name: str = "ca", lifetime: datetime.timedelta = LIFETIME) -> None:
        self._key = ec.generate_private_key(ec.SECP256R1())
        self._name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, name)])
        self.cert = self._sign(
            self._name,
            self._key,
            lifetime,
            x509.BasicConstraints(ca=True, path_length=None),
        )

    def issue(
        self,
        sans: Optional[x509.SubjectAlternativeName],
        lifetime: datetime.timedelta = LIFETIME,
    ):
        """Returns ``(key, certificate)`` for a leaf. A leaf has no subject name
        that could stand in for a missing DNS SAN, as signet's has none.
        """
        key = ec.generate_private_key(ec.SECP256R1())
        cert = self._sign(
            x509.Name([]),
            key,
            lifetime,
            x509.BasicConstraints(ca=False, path_length=None),
            sans,
        )
        return key, cert

    def _sign(self, subject, key, lifetime, basic, sans=None) -> x509.Certificate:
        builder = (
            x509.CertificateBuilder()
            .subject_name(subject)
            .issuer_name(self._name)
            .public_key(key.public_key())
            .serial_number(x509.random_serial_number())
            .not_valid_before(now() - datetime.timedelta(seconds=5))
            .not_valid_after(now() + lifetime)
            .add_extension(basic, critical=True)
            # Python 3.13 verifies strictly, and wants the key identifiers a
            # SPIRE-issued certificate has.
            .add_extension(
                x509.SubjectKeyIdentifier.from_public_key(key.public_key()),
                critical=False,
            )
            .add_extension(
                x509.AuthorityKeyIdentifier.from_issuer_public_key(
                    self._key.public_key()
                ),
                critical=False,
            )
        )
        if sans is not None:
            builder = builder.add_extension(sans, critical=False)
        return builder.sign(self._key, hashes.SHA256())


class Source:
    """Stands in for ``spiffe.X509Source``, holding one SVID and one bundle."""

    def __init__(self, ca: Ca, client_id: str = CLIENT_ID) -> None:
        self._ca = ca
        self._bundle = SimpleNamespace(x509_authorities={ca.cert})
        self.rotate(client_id)

    def rotate(self, client_id: str = CLIENT_ID) -> None:
        """Replaces the SVID with a new one for ``client_id``."""
        key, cert = self._ca.issue(uri_sans(client_id))
        self._svid = SimpleNamespace(private_key=key, cert_chain=[cert])

    def get_x509_context(self):
        return SimpleNamespace(
            default_svid=self._svid,
            x509_bundle_set=SimpleNamespace(
                get_bundle_for_trust_domain=lambda trust_domain: self._bundle
            ),
        )

    def close(self) -> None:
        pass


class _Servicer(secrets_pb2_grpc.SecretsServiceServicer):
    def GetSecret(self, request, context):
        return pb.GetSecretResponse(value=SECRET_VALUE)


class Server:
    """A signet look-alike on ``127.0.0.1:port``.

    ``ca`` is the authority the server trusts for client certificates.
    ``server_sans`` are the SANs of the server certificate, which lasts
    ``server_lifetime`` and is signed by ``server_ca`` when given, and by ``ca``
    otherwise. ``handshakes`` counts the
    TLS handshakes that completed, and ``refused`` holds the reason each client
    certificate was refused.
    """

    def __init__(
        self,
        ca: Ca,
        server_sans: Optional[x509.SubjectAlternativeName] = None,
        server_ca: Optional[Ca] = None,
        server_lifetime: datetime.timedelta = LIFETIME,
    ) -> None:
        sans = uri_sans(SERVER_ID) if server_sans is None else server_sans
        key, cert = (server_ca or ca).issue(sans, server_lifetime)
        self.cert = cert
        self._context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        self._load_chain(cert, key)
        self._context.load_verify_locations(cadata=pem(ca.cert).decode())
        self._context.verify_mode = ssl.CERT_REQUIRED
        self._context.set_alpn_protocols(["h2"])
        # No session resumption, which would skip the client certificate check.
        self._context.options |= ssl.OP_NO_TICKET
        self._context.num_tickets = 0

        self.handshakes = 0
        self.refused: List[str] = []
        self._grpc = grpc.server(futures.ThreadPoolExecutor(max_workers=4))
        secrets_pb2_grpc.add_SecretsServiceServicer_to_server(_Servicer(), self._grpc)
        self._backend_port = self._grpc.add_insecure_port("127.0.0.1:0")
        self._grpc.start()
        self._sockets: List[socket.socket] = []
        self._mu = threading.Lock()
        self._listener = socket.create_server(("127.0.0.1", 0))
        self.port = self._listener.getsockname()[1]
        self.target = f"127.0.0.1:{self.port}"
        threading.Thread(target=self._accept, daemon=True).start()

    def _load_chain(self, cert: x509.Certificate, key) -> None:
        # ssl takes a certificate and key from files only, so they are written
        # and removed at once. They are throwaway test keys.
        with tempfile.TemporaryDirectory() as directory:
            chain, private = (os.path.join(directory, n) for n in ("c.pem", "k.pem"))
            with open(chain, "wb") as f:
                f.write(pem(cert))
            with open(private, "wb") as f:
                f.write(key_pem(key))
            self._context.load_cert_chain(chain, private)

    def close(self) -> None:
        self._listener.close()
        with self._mu:
            sockets, self._sockets = self._sockets, []
        for sock in sockets:
            try:
                sock.shutdown(socket.SHUT_RDWR)
            except OSError:
                pass  # already closed
        self._grpc.stop(0).wait()

    def __enter__(self) -> "Server":
        return self

    def __exit__(self, exc_type, exc, tb) -> None:
        self.close()

    def _accept(self) -> None:
        while True:
            try:
                connection, _ = self._listener.accept()
            except OSError:
                return  # closed
            threading.Thread(
                target=self._serve, args=(connection,), daemon=True
            ).start()

    def _serve(self, connection: socket.socket) -> None:
        try:
            tls = self._context.wrap_socket(connection, server_side=True)
        except ssl.SSLCertVerificationError as e:
            self.refused.append(e.verify_message)
            connection.close()
            return
        except OSError:
            connection.close()  # the client gave up during the handshake
            return
        self.handshakes += 1
        try:
            with tls, socket.create_connection(
                ("127.0.0.1", self._backend_port)
            ) as back:
                with self._mu:
                    self._sockets += [tls, back]
                self._forward(tls, back)
        except OSError:
            pass  # either end went away, or the server closed

    @staticmethod
    def _forward(tls: ssl.SSLSocket, back: socket.socket) -> None:
        """Copies both ways until an end closes."""
        while True:
            ready = [tls] if tls.pending() else select.select([tls, back], [], [])[0]
            for source in ready:
                data = source.recv(65536)
                if not data:
                    return
                (back if source is tls else tls).sendall(data)


def secret_request() -> pb.GetSecretRequest:
    return pb.GetSecretRequest(namespace="default", service="example", name="key")


def dns_sans(*names: str) -> x509.SubjectAlternativeName:
    """A SAN extension holding one DNS name per name."""
    return x509.SubjectAlternativeName([x509.DNSName(n) for n in names])

