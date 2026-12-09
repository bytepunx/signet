"""Tests for signet_client._tls_bridge's TlsBridge, against the server of
uri_only_server.py, whose certificate has only a SPIFFE URI SAN (I-0051).

Real TLS handshakes, no SPIRE, and no ``dial_workload``: grpc connects to the
bridge's unix socket in plaintext, as the dialed channel will.
"""

from __future__ import annotations

import datetime
import os
import socket
import stat
import threading
import time
from types import SimpleNamespace

import grpc
import pytest

from signet.v1 import secrets_pb2_grpc
from signet_client._tls_bridge import TlsBridge, _Refused, spiffe_id_of
from signet_client.errors import SignetError

from . import uri_only_server as uos

_TRUST_DOMAIN = "example.org"
_PREFACE = b"PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n" + b"\x00\x00\x00\x04\x00\x00\x00\x00\x00"


@pytest.fixture
def ca():
    return uos.Ca()


@pytest.fixture
def bridges():
    made = []

    def make(server, ca, *, deadline=None, margin=datetime.timedelta(seconds=1)):
        source = uos.Source(ca)
        context = source.get_x509_context()
        bundle = context.x509_bundle_set.get_bundle_for_trust_domain(_TRUST_DOMAIN)
        bridge = TlsBridge(
            server if isinstance(server, str) else server.target,
            context.default_svid,
            bundle.x509_authorities,
            _TRUST_DOMAIN,
            deadline or uos.now() + datetime.timedelta(minutes=5),
            expiry_margin=margin,
        )
        made.append(bridge)
        return bridge

    yield make
    for bridge in made:
        bridge.close()


def _get_secret(bridge):
    with grpc.insecure_channel(bridge.address) as channel:
        stub = secrets_pb2_grpc.SecretsServiceStub(channel)
        return stub.GetSecret(uos.secret_request(), timeout=5)


def _raw(bridge):
    """A plain socket to the bridge, with the HTTP/2 preface sent and the
    server's first frame, its SETTINGS, read back through the bridge.
    """
    sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    sock.settimeout(5)
    sock.connect(bridge.address.removeprefix("unix:"))
    sock.sendall(_PREFACE)
    assert sock.recv(65536)
    return sock


def _read_until_closed(sock):
    """Reads what remains, which is the server's SETTINGS acknowledgement, until
    the bridge closes the connection.
    """
    while sock.recv(65536):
        pass


def test_a_client_through_the_bridge_connects_to_a_uri_only_certificate(ca, bridges):
    with uos.Server(ca) as server:
        bridge = bridges(server, ca)

        assert _get_secret(bridge).value == uos.SECRET_VALUE

        assert server.handshakes == 1
        assert bridge.refusal is None
        assert bridge.peer_not_after == min(
            ca.cert.not_valid_after_utc, server.cert.not_valid_after_utc
        )


@pytest.mark.parametrize(
    ("server_sans", "server_ca", "reason"),
    [
        (uos.uri_sans("spiffe://other.org/ns/signet"), False, "not a member of trust domain"),
        (uos.dns_sans("localhost"), False, "0 URI SANs"),
        (
            uos.uri_sans(uos.SERVER_ID, "spiffe://example.org/other"),
            False,
            "2 URI SANs",
        ),
        (uos.uri_sans("https://example.org/path"), False, "not a SPIFFE ID"),
        (uos.uri_sans(uos.SERVER_ID), True, "TLS handshake"),
    ],
    ids=[
        "another trust domain",
        "a DNS SAN and no URI",
        "two URIs",
        "a URI that is not a SPIFFE ID",
        "a chain the bundle does not validate",
    ],
)
def test_a_server_certificate_that_is_not_a_member_of_the_trust_domain_is_refused(
    ca, bridges, server_sans, server_ca, reason
):
    with uos.Server(ca, server_sans, uos.Ca("another") if server_ca else None) as server:
        bridge = bridges(server, ca)

        with pytest.raises(grpc.RpcError) as refused:
            _get_secret(bridge)

        assert refused.value.code() == grpc.StatusCode.UNAVAILABLE
        assert reason in bridge.refusal


def test_a_target_that_cannot_be_reached_fails_the_call_unavailable(ca, bridges):
    with socket.create_server(("127.0.0.1", 0)) as listener:
        target = f"127.0.0.1:{listener.getsockname()[1]}"
    bridge = bridges(target, ca)

    with pytest.raises(grpc.RpcError) as refused:
        _get_secret(bridge)

    assert refused.value.code() == grpc.StatusCode.UNAVAILABLE
    assert f"connect to 127.0.0.1:{target.rsplit(':', 1)[1]}" in bridge.refusal


def test_closing_the_bridge_ends_a_connection_copied_through_it(ca, bridges):
    with uos.Server(ca) as server:
        bridge = bridges(server, ca)
        sock = _raw(bridge)

        bridge.close()

        _read_until_closed(sock)
        sock.close()


def test_a_connection_ends_one_margin_before_the_deadline(ca, bridges):
    with uos.Server(ca) as server:
        deadline = uos.now() + datetime.timedelta(seconds=3)
        bridge = bridges(server, ca, deadline=deadline)
        sock = _raw(bridge)
        started = time.monotonic()

        _read_until_closed(sock)

        assert 1.0 < time.monotonic() - started < 2.5
        sock.close()


def test_a_connection_ends_one_margin_before_the_server_certificate_expires(ca, bridges):
    with uos.Server(ca, server_lifetime=datetime.timedelta(seconds=4)) as server:
        bridge = bridges(server, ca)
        sock = _raw(bridge)

        _read_until_closed(sock)

        assert uos.now() < server.cert.not_valid_after_utc
        sock.close()


def test_a_connection_ends_one_margin_before_the_trust_anchor_expires(bridges):
    root = uos.Ca(lifetime=datetime.timedelta(seconds=4))
    with uos.Server(root) as server:
        bridge = bridges(server, root)
        sock = _raw(bridge)

        _read_until_closed(sock)

        # The server's certificate lasts ten minutes. The root's expiry ends it.
        assert bridge.peer_not_after == root.cert.not_valid_after_utc
        assert uos.now() < root.cert.not_valid_after_utc
        sock.close()


def test_a_chain_that_ssl_does_not_give_is_refused():
    with pytest.raises(_Refused, match="cannot give the server's verified"):
        TlsBridge._verified_chain(SimpleNamespace())


def test_the_public_verified_chain_is_used_where_ssl_has_it():
    tls = SimpleNamespace(get_verified_chain=lambda: [b"leaf", b"root"])

    assert TlsBridge._verified_chain(tls) == [b"leaf", b"root"]


def test_the_socket_is_in_a_private_directory_that_holds_no_key_and_is_gone_after_close(
    ca, bridges
):
    with uos.Server(ca) as server:
        bridge = bridges(server, ca)
        directory = bridge.directory

        assert stat.S_IMODE(os.stat(directory).st_mode) == 0o700
        assert os.listdir(directory) == ["bridge.sock"]
        assert stat.S_IMODE(os.stat(os.path.join(directory, "bridge.sock")).st_mode) == 0o600

        bridge.close()

        assert not os.path.exists(directory)


def test_no_thread_stays_after_close(ca, bridges):
    with uos.Server(ca) as server:
        bridge = bridges(server, ca)
        _get_secret(bridge)
        sock = _raw(bridge)

        bridge.close()

        sock.close()
        assert [
            t.name for t in threading.enumerate() if t.name.startswith("signet-tls-bridge")
        ] == []


def test_a_target_that_is_not_host_and_port_is_an_error(ca):
    source = uos.Source(ca)
    context = source.get_x509_context()
    with pytest.raises(SignetError, match="not host:port"):
        TlsBridge(
            "signet.internal",
            context.default_svid,
            {ca.cert},
            _TRUST_DOMAIN,
            uos.now() + datetime.timedelta(minutes=1),
        )


@pytest.mark.parametrize(
    ("sans", "reason"),
    [
        (None, "0 URI SANs"),
        (uos.uri_sans("spiffe://example.org"), "not a SPIFFE ID"),
        (uos.uri_sans("spiffe://example.org/a?b=c"), "not a SPIFFE ID"),
        (uos.uri_sans("spiffe://example.org:8443/a"), "not a member"),
        (uos.uri_sans("spiffe://user@example.org/a"), "not a member"),
        (uos.uri_sans("spiffe://Example.org/a"), "not a member"),
    ],
)
def test_a_server_id_must_be_a_spiffe_id_with_a_path_in_the_trust_domain(ca, sans, reason):
    _, leaf = ca.issue(sans)

    with pytest.raises(_Refused, match=reason):
        spiffe_id_of(leaf, _TRUST_DOMAIN)


def test_the_id_of_a_member_of_the_trust_domain_is_returned(ca):
    _, leaf = ca.issue(uos.uri_sans(uos.SERVER_ID))

    assert spiffe_id_of(leaf, _TRUST_DOMAIN) == uos.SERVER_ID
