"""Connection helper for signet's workload-facing SecretsService, authenticated
via SPIFFE mTLS.

Requires the optional ``spiffe`` extra: ``pip install signet-client[workload]``.
That package (PyPI: ``spiffe``, https://github.com/HewlettPackard/py-spiffe)
is the actively-maintained Python SPIFFE Workload API client — confirmed via
its PyPI release history and GitHub activity while building this module (see
client-python/README.md's "SPIFFE support" section for the full writeup).
grpc-python accepts a server certificate with a DNS name or IP address only,
and has no hook to check the server's SPIFFE ID in place of that, so the TLS
connection to signet is made in a bridge in the process (ADR-0010).
"""

from __future__ import annotations

from typing import Optional, Tuple

import grpc

from signet.v1 import secrets_pb2_grpc

from ._rotation import RotatingChannel
from .errors import SignetError

__all__ = ["dial_workload", "secrets_client"]


def secrets_client(channel: grpc.Channel) -> secrets_pb2_grpc.SecretsServiceStub:
    """Returns a SecretsService client bound to ``channel``."""
    return secrets_pb2_grpc.SecretsServiceStub(channel)


def dial_workload(
    addr: str,
    socket_path: str,
    trust_domain: str,
    timeout: Optional[float] = None,
):
    """Opens a gRPC channel to signet's workload listener, authenticating via
    SPIFFE mTLS.

    ``socket_path`` is the SPIFFE Workload API socket (e.g.
    ``unix:///run/spire/sockets/agent.sock``); ``trust_domain`` must match
    the trust domain of the target signet instance.

    Returns a ``(channel, source)`` pair. ``source`` is the underlying
    ``spiffe.X509Source``, which owns a background connection to the
    Workload API and must be closed alongside the channel:

        channel, source = dial_workload(addr, socket_path, trust_domain)
        try:
            client = secrets_client(channel)
            ...
        finally:
            channel.close()
            source.close()

    ``channel`` follows the SVID as the source rotates it, so it is dialed
    once. It holds one connection per SVID: new calls use the current one,
    and a connection closes one second before its SVID expires, ending the
    calls, streams, and restart lock still on it with ``CANCELLED``. One
    second before the server's certificate chain, trust anchor included,
    expires, the connection closes too, and what is on it ends with
    ``UNAVAILABLE``. A later call connects again, and gets the server's
    current certificate, or ``UNAVAILABLE`` if that has expired. With no
    unexpired SVID a call raises a ``grpc.RpcError`` with ``UNAVAILABLE``.

    ``channel`` is also usable with :func:`~signet_client.admin.gitops_client`
    for the subset of GitOpsService reachable this way (``SyncBundle``,
    ``PatchServiceConfig``, ``GetSOPSPublicKey``) without needing an admin
    bearer token at all. See ``gitops_client``'s docstring and
    ``examples/gitops_workload``.

    Authorization note: the TLS connection to signet is made by a bridge in the
    process, on a unix socket that only the process's own user can reach
    (ADR-0010). Like the Go client's ``tlsconfig.AuthorizeMemberOf``, it trusts
    only certificate chains that validate against ``trust_domain``'s own X.509
    CA bundle (fetched from the Workload API), and refuses a server whose
    certificate does not have exactly one URI SAN, a SPIFFE ID that is a member
    of ``trust_domain``. signet's certificate has no DNS name, so grpc-python's
    own hostname check is not used. A call that fails because the bridge
    refused the server, or could not reach it, raises a ``grpc.RpcError`` with
    ``UNAVAILABLE``, and ``__call__`` and ``with_call`` give the reason in its
    details.

    Raises:
        SignetError: if the optional ``spiffe`` package isn't installed, the
            Workload API can't be reached, ``trust_domain`` is malformed, no
            X.509 bundle is available for it, the SVID has expired, or the
            channel fails to dial.
    """
    try:
        from spiffe import TrustDomain, X509Source
    except ImportError as e:
        raise SignetError(
            "signet: dial_workload requires the optional 'spiffe' package; "
            "install with `pip install signet-client[workload]` (see "
            "client-python/README.md's SPIFFE section)"
        ) from e

    try:
        td = TrustDomain(trust_domain)
    except Exception as e:
        raise SignetError(
            f"signet: invalid trust domain {trust_domain!r}: {e}"
        ) from e

    try:
        source = X509Source(socket_path=socket_path, timeout_in_seconds=timeout)
    except Exception as e:
        raise SignetError(
            f"signet: connect to SPIFFE workload API at {socket_path!r}: {e}"
        ) from e

    try:
        channel = RotatingChannel(addr, source, td)
    except SignetError:
        source.close()
        raise
    except Exception as e:
        source.close()
        raise SignetError(f"signet: dial {addr}: {e}") from e

    return channel, source
