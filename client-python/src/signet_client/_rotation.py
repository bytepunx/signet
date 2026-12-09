"""A ``grpc.Channel`` that follows SVID rotation, used by
:func:`~signet_client.workload.dial_workload`.

grpc-python fixes a channel's client certificate when the channel is made, so
this one holds an underlying channel, and so a connection, per SVID. Each call
reads the source's current SVID and runs on its channel. A channel closes just
before its SVID expires, and no call is made on an expired one. Its bridge also
closes it one second before the first certificate of the server's chain, trust
anchor included, expires (ADR-0009).

Each connection's TLS runs in a :class:`~signet_client._tls_bridge.TlsBridge`,
because grpc-python refuses signet's certificate, which has only a SPIFFE URI
(ADR-0010).
"""

from __future__ import annotations

import functools
import threading
from datetime import datetime, timedelta, timezone
from typing import Callable, List, Optional, Tuple

import grpc

from ._tls_bridge import TlsBridge
from .errors import SignetError

# A connection closes this long before the first certificate of its SVID's
# chain expires, so nothing crosses it afterwards.
_EXPIRY_MARGIN = timedelta(seconds=1)

# The longest a connection's expiry thread sleeps before it reads the wall
# clock again, so that a suspended host or a clock set forward is noticed.
_CLOCK_CHECK_SECONDS = 1.0

_CLOSED = "Cannot invoke RPC on closed channel!"


class _Unavailable(grpc.RpcError):
    """The ``UNAVAILABLE`` error of a call that was never started."""

    def __init__(self, details: str) -> None:
        super().__init__(details)
        self._details = details

    def code(self) -> grpc.StatusCode:
        return grpc.StatusCode.UNAVAILABLE

    def details(self) -> str:
        return self._details


class _BridgedChannel:
    """A channel to a :class:`TlsBridge`, which closes with it."""

    def __init__(self, channel: grpc.Channel, bridge: TlsBridge) -> None:
        self._channel = channel
        self._bridge = bridge

    @property
    def refusal(self) -> Optional[str]:
        """Why the bridge last refused a connection, or ``None``."""
        return self._bridge.refusal

    def close(self) -> None:
        try:
            self._channel.close()
        finally:
            self._bridge.close()

    def __getattr__(self, name: str):
        return getattr(self._channel, name)


def _open_channel(
    target: str, svid, authorities, trust_domain: str = ""
) -> _BridgedChannel:
    """Opens a channel that presents ``svid`` and trusts ``authorities``, through
    a bridge that checks the server is a member of ``trust_domain``.

    Raises:
        SignetError: if ``target`` is not ``host:port``, or the SVID cannot be
            loaded.
    """
    bridge = TlsBridge(
        target,
        svid,
        authorities,
        trust_domain,
        # The bridge's cut at the SVID is half a margin before it, the 0.5 s
        # backstop to the channel's own, which closes first at a full margin and
        # ends its calls with CANCELLED. The server's expiry gets the full margin.
        min(c.not_valid_after_utc for c in svid.cert_chain) + _EXPIRY_MARGIN / 2,
        expiry_margin=_EXPIRY_MARGIN,
    )
    try:
        # Its own subchannel pool: closing this channel closes its connection.
        channel = grpc.insecure_channel(
            bridge.address, options=[("grpc.use_local_subchannel_pool", 1)]
        )
    except BaseException:
        bridge.close()
        raise
    return _BridgedChannel(channel, bridge)


def _utc_now() -> datetime:
    return datetime.now(timezone.utc)


class _Connection:
    """The channel of one SVID and trust bundle, and when it must close."""

    def __init__(self, channel: grpc.Channel, key, deadline: datetime) -> None:
        self.channel = channel
        self.key = key
        self.deadline = deadline
        self.retired = threading.Event()
        self.expiry_thread: Optional[threading.Thread] = None

    def close(self) -> None:
        self.retired.set()
        self.channel.close()


class _MultiCallable:
    """One method of a :class:`RotatingChannel`. It picks the connection when
    it is invoked, not when the stub that holds it is made.
    """

    def __init__(self, owner: "RotatingChannel", kind: str, args, kwargs) -> None:
        self._owner = owner
        self._kind = kind
        self._args = args
        self._kwargs = kwargs

    def __call__(self, *args, **kwargs):
        return self._invoke("__call__", args, kwargs)

    def with_call(self, *args, **kwargs):
        return self._invoke("with_call", args, kwargs)

    def future(self, *args, **kwargs):
        return self._invoke("future", args, kwargs)

    def _invoke(self, how: str, args, kwargs):
        connection = self._owner._current()
        try:
            method = getattr(connection.channel, self._kind)(
                *self._args, **self._kwargs
            )
            return getattr(method, how)(*args, **kwargs)
        except grpc.RpcError as e:
            reason = getattr(connection.channel, "refusal", None)
            if (
                how == "future"
                or reason is None
                or not hasattr(e, "code")
                or e.code() != grpc.StatusCode.UNAVAILABLE
            ):
                raise
            raise _Unavailable(f"signet: {reason} ({e.details()})") from e
        except ValueError as e:
            if connection.retired.is_set():
                raise _Unavailable(
                    "signet: the connection closed as the call started"
                ) from e
            raise


class RotatingChannel(grpc.Channel):
    """A channel to ``target`` that presents the current SVID of ``source``.

    ``source`` is a ``spiffe.X509Source``, which stays the caller's to close.
    A rotation moves new calls to a new connection and cuts none: the earlier
    connection closes when its own SVID expires, ending the calls still on it
    with ``CANCELLED``, or ``UNAVAILABLE`` when the server's certificate chain
    expires first. With no unexpired SVID, a call raises a
    ``grpc.RpcError`` with ``UNAVAILABLE`` and opens no connection.

    Raises:
        SignetError: if the source holds no unexpired SVID, or no X.509 bundle
            for ``trust_domain``, when the channel is made.
    """

    def __init__(
        self,
        target: str,
        source,
        trust_domain,
        *,
        open_channel: Optional[Callable[..., grpc.Channel]] = None,
        now: Callable[[], datetime] = _utc_now,
    ) -> None:
        self._target = target
        self._source = source
        self._trust_domain = trust_domain
        self._open_channel = open_channel or functools.partial(
            _open_channel, trust_domain=str(trust_domain)
        )
        self._now = now
        # Reentrant: subscribe() holds it while it reads the current connection.
        self._mu = threading.RLock()
        self._connections: List[_Connection] = []  # newest last
        self._subscribers: List[Tuple[Callable, bool]] = []
        self._closed = False
        try:
            self._current()
        except _Unavailable as e:
            raise SignetError(e.details()) from e

    def unary_unary(self, *args, **kwargs):
        return _MultiCallable(self, "unary_unary", args, kwargs)

    def unary_stream(self, *args, **kwargs):
        return _MultiCallable(self, "unary_stream", args, kwargs)

    def stream_unary(self, *args, **kwargs):
        return _MultiCallable(self, "stream_unary", args, kwargs)

    def stream_stream(self, *args, **kwargs):
        return _MultiCallable(self, "stream_stream", args, kwargs)

    def subscribe(self, callback, try_to_connect=False) -> None:
        """Reports the connectivity of the newest connection to ``callback``."""
        with self._mu:
            try:
                latest = self._current()
            except _Unavailable:
                latest = None  # subscribed when a usable SVID arrives
            self._subscribers.append((callback, try_to_connect))
            if latest is not None:
                latest.channel.subscribe(callback, try_to_connect)

    def unsubscribe(self, callback) -> None:
        with self._mu:
            self._subscribers = [s for s in self._subscribers if s[0] != callback]
            if self._connections:
                self._connections[-1].channel.unsubscribe(callback)

    def close(self) -> None:
        """Closes every connection, ending the calls on them."""
        with self._mu:
            self._closed = True
            connections, self._connections = self._connections, []
        # Outside the lock: closing waits for calls to end, and a call's done
        # callback may use this channel.
        for connection in connections:
            connection.close()
        for connection in connections:
            connection.expiry_thread.join()

    def __enter__(self) -> "RotatingChannel":
        return self

    def __exit__(self, exc_type, exc, tb) -> None:
        self.close()

    def _current(self) -> _Connection:
        """The connection for the source's current SVID, opened if need be."""
        with self._mu:
            if self._closed:
                raise ValueError(_CLOSED)
            try:
                context = self._source.get_x509_context()
                svid = context.default_svid
                bundle = context.x509_bundle_set.get_bundle_for_trust_domain(
                    self._trust_domain
                )
            except Exception as e:
                raise _Unavailable(f"signet: read the SPIFFE SVID: {e}") from e
            if bundle is None:
                raise _Unavailable(
                    f"signet: no X.509 bundle available for trust domain "
                    f"{str(self._trust_domain)!r} (is the Workload API federated "
                    f"with it?)"
                )

            chain = tuple(svid.cert_chain)
            expires = min(c.not_valid_after_utc for c in chain)
            deadline = expires - _EXPIRY_MARGIN
            if self._now() >= deadline:
                raise _Unavailable(
                    f"signet: the SPIFFE SVID expired at {expires.isoformat()} and "
                    f"the Workload API has sent no newer one"
                )

            authorities = frozenset(bundle.x509_authorities)
            key = (chain, authorities)
            latest = self._connections[-1] if self._connections else None
            if latest and latest.key == key and not latest.retired.is_set():
                return latest

            try:
                channel = self._open_channel(self._target, svid, authorities)
            except SignetError as e:
                raise _Unavailable(str(e)) from e
            connection = _Connection(channel, key, deadline)
            for callback, try_to_connect in self._subscribers:
                if latest and not latest.retired.is_set():
                    latest.channel.unsubscribe(callback)
                connection.channel.subscribe(callback, try_to_connect)
            connection.expiry_thread = threading.Thread(
                target=self._close_at_expiry,
                args=(connection,),
                daemon=True,
                name="signet-svid-expiry",
            )
            self._connections.append(connection)
            connection.expiry_thread.start()
            return connection

    def _close_at_expiry(self, connection: _Connection) -> None:
        while True:
            remaining = (connection.deadline - self._now()).total_seconds()
            if remaining <= 0:
                break
            if connection.retired.wait(min(remaining, _CLOCK_CHECK_SECONDS)):
                return
        connection.close()
        with self._mu:
            if connection in self._connections:
                self._connections.remove(connection)
