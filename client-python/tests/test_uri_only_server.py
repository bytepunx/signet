"""Characterises grpcio against a server certificate with only a SPIFFE URI SAN
(I-0051), which is the certificate signet presents.

It passes while the gap exists, and its failure on a new grpcio is the sign that
the bridge in ``signet_client._tls_bridge`` may no longer be needed. The gap was
measured with grpcio 1.83.1: ``grpc.secure_channel`` runs a hostname check
that accepts a DNS name or IP address SAN only, ``grpc.ssl_target_name_override``
changes the name the check expects and not what it accepts, and neither ``grpc``
nor ``grpc.experimental`` offers a hook that checks the peer's certificate in
its place.
"""

from __future__ import annotations

import inspect

import grpc
import grpc.experimental
import pytest
from cryptography import x509

from signet.v1 import secrets_pb2_grpc

from . import uri_only_server as uos

_HOSTNAME_ERROR = "Hostname Verification Check failed"


@pytest.fixture
def signet():
    ca = uos.Ca()
    with uos.Server(ca) as server:
        yield server, uos.Source(ca), ca


def _credentials(source, ca):
    svid = source.get_x509_context().default_svid
    return grpc.ssl_channel_credentials(
        root_certificates=uos.pem(ca.cert),
        private_key=uos.key_pem(svid.private_key),
        certificate_chain=uos.pem(svid.cert_chain[0]),
    )


def _get_secret(target, credentials, options):
    with grpc.secure_channel(target, credentials, options=options) as channel:
        stub = secrets_pb2_grpc.SecretsServiceStub(channel)
        return stub.GetSecret(uos.secret_request(), timeout=5)


def test_the_server_certificate_has_one_uri_and_no_dns_ip_or_subject_name(signet):
    server, _, _ = signet
    san = server.cert.extensions.get_extension_for_class(x509.SubjectAlternativeName)
    assert san.value.get_values_for_type(x509.UniformResourceIdentifier) == [
        uos.SERVER_ID
    ]
    assert san.value.get_values_for_type(x509.DNSName) == []
    assert san.value.get_values_for_type(x509.IPAddress) == []
    assert len(server.cert.subject) == 0


@pytest.mark.parametrize(
    "options",
    [[], [("grpc.ssl_target_name_override", "signet")]],
    ids=["no override", "ssl_target_name_override"],
)
def test_grpc_refuses_the_certificate_with_a_hostname_error(signet, options):
    server, source, ca = signet
    with pytest.raises(grpc.RpcError) as refused:
        _get_secret(server.target, _credentials(source, ca), options)
    assert refused.value.code() == grpc.StatusCode.UNAVAILABLE
    assert _HOSTNAME_ERROR in refused.value.details()


def test_the_server_accepts_the_client_certificate_and_grpc_closes_after_the_handshake(
    signet,
):
    server, source, ca = signet
    with pytest.raises(grpc.RpcError):
        _get_secret(server.target, _credentials(source, ca), [])
    assert server.refused == []


def test_grpc_offers_no_hook_that_checks_the_peer_in_place_of_the_hostname():
    modules = {"grpc": grpc, "grpc.experimental": grpc.experimental}
    hooks = [
        f"{module}.{name}"
        for module, namespace in modules.items()
        for name in dir(namespace)
        if any(word in name.lower() for word in ("verif", "peer", "authoriz", "hostname"))
    ]
    assert hooks == []
    parameters = inspect.signature(grpc.ssl_channel_credentials).parameters
    assert list(parameters) == ["root_certificates", "private_key", "certificate_chain"]
