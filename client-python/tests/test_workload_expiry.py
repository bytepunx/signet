"""A channel from dial_workload keeps working after the SVID it was dialed with
expires (I-0045).

Real TLS handshakes, no SPIRE: the X.509 source is a fake that rotates when a
test says. The server is two pieces. A TLS front requires a client certificate,
refuses an expired one, and closes each connection when its certificate
expires, as signet's server does (ADR-0004); grpc-python gives a server no way
to close one connection. Behind it a gRPC server answers in plaintext. The
server certificate has one SPIFFE URI SAN and nothing else, as signet's has.
"""

from __future__ import annotations

import datetime
import queue
import select
import socket
import ssl
import threading
import time
from concurrent import futures
from types import SimpleNamespace

import grpc
import pytest
import spiffe
from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.x509.oid import NameOID

from signet.v1 import secrets_pb2 as pb
from signet.v1 import secrets_pb2_grpc
from signet_client import acquire_lock, dial_workload, secrets_client, watch_bundle

# Certificate times have whole seconds, and the client closes a connection one
# second before its SVID expires: the first SVID serves for at least four.
_FIRST_LIFETIME = datetime.timedelta(seconds=6)
_LONG = datetime.timedelta(minutes=10)


def _now():
    return datetime.datetime.now(datetime.timezone.utc)


def _eventually(condition, timeout=5.0):
    deadline = time.monotonic() + timeout
    while not condition():
        assert time.monotonic() < deadline, "condition not met in time"
        time.sleep(0.01)


def _sleep_past(moment):
    time.sleep(max(0.0, (moment - _now()).total_seconds()) + 0.5)


def _pem(cert):
    return cert.public_bytes(serialization.Encoding.PEM)


def _key_pem(key):
    return key.private_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption(),
    )


class _Ca:
    def __init__(self):
        self._key = ec.generate_private_key(ec.SECP256R1())
        self._name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, "ca")])
        self.cert = self._sign(
            self._name,
            self._key,
            _LONG,
            x509.BasicConstraints(ca=True, path_length=None),
        )

    def issue(self, name, lifetime, extension=None):
        key = ec.generate_private_key(ec.SECP256R1())
        subject = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, name)])
        extension = extension or x509.BasicConstraints(ca=False, path_length=None)
        return key, self._sign(subject, key, lifetime, extension)

    def _sign(self, subject, key, lifetime, extension):
        return (
            x509.CertificateBuilder()
            .subject_name(subject)
            .issuer_name(self._name)
            .public_key(key.public_key())
            .serial_number(x509.random_serial_number())
            .not_valid_before(_now() - datetime.timedelta(seconds=5))
            .not_valid_after(_now() + lifetime)
            .add_extension(extension, critical=False)
            .sign(self._key, hashes.SHA256())
        )


class _Source:
    """Stands in for spiffe.X509Source, holding the SVID last rotated to."""

    def __init__(self, ca):
        self._ca = ca
        self._svid = None

    def rotate(self, name, lifetime=_LONG):
        """Replaces the SVID and returns when the new one expires."""
        key, cert = self._ca.issue(name, lifetime)
        self._svid = SimpleNamespace(private_key=key, cert_chain=[cert])
        return cert.not_valid_after_utc

    def get_x509_context(self):
        bundle = SimpleNamespace(x509_authorities={self._ca.cert})
        return SimpleNamespace(
            default_svid=self._svid,
            x509_bundle_set=SimpleNamespace(
                get_bundle_for_trust_domain=lambda trust_domain: bundle
            ),
        )

    def close(self):
        pass


class _Front:
    """The TLS side of signet's workload listener."""

    def __init__(self, ca, backend_port, directory):
        key, cert = ca.issue(
            "signet",
            _LONG,
            x509.SubjectAlternativeName(
                [x509.UniformResourceIdentifier("spiffe://example.org/ns/signet")]
            ),
        )
        (directory / "server.key").write_bytes(_key_pem(key))
        (directory / "server.crt").write_bytes(_pem(cert))
        self._context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        self._context.load_cert_chain(directory / "server.crt", directory / "server.key")
        self._context.load_verify_locations(cadata=_pem(ca.cert).decode())
        self._context.verify_mode = ssl.CERT_REQUIRED
        self._context.set_alpn_protocols(["h2"])
        # No session resumption, which would skip the client certificate check.
        self._context.options |= ssl.OP_NO_TICKET
        self._context.num_tickets = 0

        self.handshakes = []  # the client name of each accepted handshake
        self.refused = []  # why each refused client certificate was refused
        self.client_at = {}  # backend source port -> client name
        self._backend_port = backend_port
        self._sockets = []
        self._listener = socket.create_server(("127.0.0.1", 0))
        self.port = self._listener.getsockname()[1]
        threading.Thread(target=self._accept, daemon=True).start()

    def close(self):
        for sock in [self._listener, *self._sockets]:
            try:
                sock.shutdown(socket.SHUT_RDWR)
            except OSError:
                pass  # already closed
        self._listener.close()

    def _accept(self):
        while True:
            try:
                connection, _ = self._listener.accept()
            except OSError:
                return  # closed
            threading.Thread(
                target=self._serve, args=(connection,), daemon=True
            ).start()

    def _serve(self, connection):
        try:
            tls = self._context.wrap_socket(connection, server_side=True)
        except ssl.SSLCertVerificationError as e:
            self.refused.append(e.verify_message)
            connection.close()
            return
        except OSError:
            connection.close()  # the client gave up during the handshake
            return
        cert = x509.load_der_x509_certificate(tls.getpeercert(binary_form=True))
        name = cert.subject.get_attributes_for_oid(NameOID.COMMON_NAME)[0].value
        self.handshakes.append(name)
        with tls, socket.create_connection(("127.0.0.1", self._backend_port)) as back:
            self.client_at[back.getsockname()[1]] = name
            self._sockets += [tls, back]
            try:
                self._forward(tls, back, cert.not_valid_after_utc)
            except OSError:
                pass  # either end went away

    def _forward(self, tls, back, expires):
        """Copies both ways until an end closes or the certificate expires."""
        while (remaining := (expires - _now()).total_seconds()) > 0:
            if tls.pending():
                ready = [tls]
            else:
                ready = select.select([tls, back], [], [], remaining)[0]
            for source in ready:
                data = source.recv(65536)
                if not data or _now() >= expires:
                    return
                (back if source is tls else tls).sendall(data)


class _Signet(secrets_pb2_grpc.SecretsServiceServicer):
    """Answers with the name of the client certificate each call came in on."""

    def __init__(self):
        self.front = None
        self.watches = []  # (client name, queue of changes), one per stream
        self.stopped = threading.Event()

    def _client(self, context):
        return self.front.client_at[int(context.peer().rsplit(":", 1)[1])]

    def GetSecret(self, request, context):
        while request.name == "never" and context.is_active():
            if self.stopped.wait(0.05):
                break
        return pb.GetSecretResponse(value=self._client(context).encode())

    def WatchServiceBundle(self, request, context):
        changes = queue.Queue()
        self.watches.append((self._client(context), changes))
        while context.is_active() and not self.stopped.is_set():
            try:
                changes.get(timeout=0.05)
            except queue.Empty:
                continue
            yield pb.WatchServiceBundleResponse(
                event_type=pb.WatchServiceBundleResponse.EVENT_TYPE_CHANGED
            )

    def AcquireRestartLock(self, request_iterator, context):
        next(request_iterator)
        yield pb.AcquireRestartLockResponse(
            message_type=pb.AcquireRestartLockResponse.MESSAGE_TYPE_ACQUIRED,
            token=self._client(context),
        )
        for _ in request_iterator:
            pass

    def publish_change(self):
        for _, changes in list(self.watches):
            changes.put(True)


@pytest.fixture
def signet(tmp_path, monkeypatch):
    """A running server, and dial() to reach it with a first, short SVID."""
    ca = _Ca()
    servicer = _Signet()
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=16))
    secrets_pb2_grpc.add_SecretsServiceServicer_to_server(servicer, server)
    backend_port = server.add_insecure_port("127.0.0.1:0")
    server.start()
    front = servicer.front = _Front(ca, backend_port, tmp_path)
    source = _Source(ca)
    monkeypatch.setattr(spiffe, "X509Source", lambda **kwargs: source)
    channels = []

    def dial():
        expires = source.rotate("first", _FIRST_LIFETIME)
        channel, _ = dial_workload(
            f"localhost:{front.port}", "unix:///tmp/agent.sock", "example.org"
        )
        channels.append(channel)
        return channel, expires

    yield SimpleNamespace(dial=dial, source=source, front=front, servicer=servicer)

    for channel in channels:
        channel.close()
    servicer.stopped.set()
    server.stop(0).wait()
    front.close()


def _carried_by(client):
    """Makes one call and returns the name of the certificate that carried it."""
    return client.GetSecret(pb.GetSecretRequest(), timeout=3).value.decode()


def test_stub_made_before_a_rotation_answers_after_the_first_svid_expires(signet):
    channel, first_expires = signet.dial()
    client = secrets_client(channel)
    assert _carried_by(client) == "first"

    signet.source.rotate("second")
    _sleep_past(first_expires)

    assert _carried_by(client) == "second"
    assert signet.front.handshakes == ["first", "second"]
    assert signet.front.refused == []


def test_streams_end_at_the_expiry_and_a_watch_reopens_on_the_new_svid(signet):
    channel, first_expires = signet.dial()
    client = secrets_client(channel)
    watch = watch_bundle(client, "ns", "svc")
    try:
        _eventually(lambda: len(signet.servicer.watches) == 1)
        call = client.GetSecret.future(pb.GetSecretRequest(name="never"))
        stream = client.WatchServiceBundle(pb.WatchServiceBundleRequest())
        lock = acquire_lock(client, "ns", "svc", ttl_seconds=60)
        assert lock.token == "first"

        # A rotation cuts nothing.
        signet.source.rotate("second")
        assert _carried_by(client) == "second"
        assert not call.done()
        assert stream.is_active()
        assert not lock.lost_event.is_set()

        # The first SVID's connection closes before the certificate expires.
        assert lock.lost_event.wait(_FIRST_LIFETIME.total_seconds())
        assert _now() < first_expires
        assert lock.lost_error.__cause__.code() == grpc.StatusCode.CANCELLED
        _eventually(call.done)
        assert call.code() == grpc.StatusCode.CANCELLED
        with pytest.raises(grpc.RpcError) as cut:
            next(stream)
        assert cut.value.code() == grpc.StatusCode.CANCELLED
        lock.release()

        _sleep_past(first_expires)
        _eventually(lambda: "second" in [name for name, _ in signet.servicer.watches])
        signet.servicer.publish_change()
        assert watch.wait_for_change(timeout=3)
        assert signet.front.refused == []

        # Closing the channel ends the streams still open on it, without hanging.
        held = acquire_lock(client, "ns", "svc", ttl_seconds=60)
        closer = threading.Thread(target=channel.close, daemon=True)
        closer.start()
        closer.join(timeout=5)
        assert not closer.is_alive()
        assert held.lost_event.wait(3)
        held.release()
    finally:
        watch.close(timeout=3)
