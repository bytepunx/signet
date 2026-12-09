"""dial_workload reaches a server whose certificate has only a SPIFFE URI SAN,
as signet's has (I-0051).

Real TLS handshakes, no SPIRE: the X.509 source is a fake. Before the TLS
bridge, grpc-python refused this certificate with a hostname error, and no call
was made (see test_uri_only_server.py).
"""

from __future__ import annotations

import tempfile

import grpc
import pytest
import spiffe

from signet_client import dial_workload, secrets_client

from . import uri_only_server as uos


@pytest.fixture
def dial(monkeypatch):
    """dial(server, source) returns the channel dial_workload makes."""
    channels = []

    def dial(server, source):
        monkeypatch.setattr(spiffe, "X509Source", lambda **kwargs: source)
        channel, _ = dial_workload(
            server.target, "unix:///tmp/agent.sock", "example.org"
        )
        channels.append(channel)
        return channel

    yield dial

    for channel in channels:
        channel.close()


def test_a_call_reaches_a_server_certificate_with_only_a_spiffe_uri(dial):
    ca = uos.Ca()
    with uos.Server(ca) as server:
        client = secrets_client(dial(server, uos.Source(ca)))

        response = client.GetSecret(uos.secret_request(), timeout=5)

        assert response.value == uos.SECRET_VALUE
        assert server.handshakes == 1


def test_a_server_of_another_trust_domain_fails_the_call_unavailable_with_the_reason(
    dial,
):
    ca = uos.Ca()
    with uos.Server(ca, uos.uri_sans("spiffe://other.org/ns/signet")) as server:
        client = secrets_client(dial(server, uos.Source(ca)))

        with pytest.raises(grpc.RpcError) as refused:
            client.GetSecret(uos.secret_request(), timeout=5)

        assert refused.value.code() == grpc.StatusCode.UNAVAILABLE
        assert "not a member of trust domain 'example.org'" in refused.value.details()


def test_a_rotation_opens_a_new_connection_for_the_next_call(dial):
    ca = uos.Ca()
    source = uos.Source(ca)
    with uos.Server(ca) as server:
        client = secrets_client(dial(server, source))
        client.GetSecret(uos.secret_request(), timeout=5)
        client.GetSecret(uos.secret_request(), timeout=5)
        assert server.handshakes == 1

        source.rotate("spiffe://example.org/ns/default/sa/rotated")
        client.GetSecret(uos.secret_request(), timeout=5)

        assert server.handshakes == 2


def test_closing_the_channel_leaves_no_bridge_directory(dial, tmp_path, monkeypatch):
    monkeypatch.setenv("TMPDIR", str(tmp_path))
    monkeypatch.setattr(tempfile, "tempdir", None)
    ca = uos.Ca()
    with uos.Server(ca) as server:
        channel = dial(server, uos.Source(ca))
        secrets_client(channel).GetSecret(uos.secret_request(), timeout=5)
        assert list(tmp_path.iterdir())

        channel.close()

        assert list(tmp_path.iterdir()) == []
