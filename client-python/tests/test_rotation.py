"""Tests for signet_client._rotation's RotatingChannel.

No network: the X.509 source, the underlying channels, and the clock are fakes.
The real handshakes are in test_workload_expiry.py.
"""

from __future__ import annotations

import datetime
import threading
import time

import grpc
import pytest

from signet.v1 import secrets_pb2 as pb
from signet.v1 import secrets_pb2_grpc
from signet_client import _rotation
from signet_client.errors import SignetError

_START = datetime.datetime(2030, 1, 1, tzinfo=datetime.timezone.utc)
_HOUR = datetime.timedelta(hours=1)


class _Clock:
    def __init__(self):
        self.now = _START

    def __call__(self):
        return self.now


class _Cert:
    def __init__(self, name, expires):
        self.name = name
        self.not_valid_after_utc = expires


class _Svid:
    def __init__(self, *chain):
        self.cert_chain = list(chain)


class _Source:
    """The shape of spiffe.X509Source that the channel reads. It is its own
    context, bundle set, and bundle.
    """

    def __init__(self, svid):
        self.default_svid = svid
        self.x509_authorities = {"root-1"}
        self.has_bundle = True
        self.error = None

    def get_x509_context(self):
        if self.error is not None:
            raise self.error
        return self

    @property
    def x509_bundle_set(self):
        return self

    def get_bundle_for_trust_domain(self, trust_domain):
        return self if self.has_bundle else None


class _Method:
    def __init__(self, channel, path):
        self._channel = channel
        self._path = path

    def __call__(self, request, **kwargs):
        return self._record("__call__", request, kwargs)

    def with_call(self, request, **kwargs):
        return self._record("with_call", request, kwargs)

    def future(self, request, **kwargs):
        return self._record("future", request, kwargs)

    def _record(self, how, request, kwargs):
        if self._channel.closed:
            raise ValueError("Cannot invoke RPC on closed channel!")
        self._channel.calls.append((self._path, how, request, kwargs))
        return self._channel


class _Channel:
    def __init__(self, svid, authorities):
        self.svid = svid
        self.authorities = authorities
        self.closed = False
        self.calls = []
        self.registered = []
        self.subscribers = []

    def _method(self, path, **kwargs):
        self.registered.append(kwargs.get("_registered_method"))
        return _Method(self, path)

    unary_unary = unary_stream = stream_unary = stream_stream = _method

    def subscribe(self, callback, try_to_connect=False):
        self.subscribers.append(callback)

    def unsubscribe(self, callback):
        # As grpc does, ignore a callback that was never subscribed.
        if callback in self.subscribers:
            self.subscribers.remove(callback)

    def close(self):
        self.closed = True


class _Rig:
    def __init__(self, lifetime=_HOUR):
        self.clock = _Clock()
        self.svid = _Svid(_Cert("first", _START + lifetime))
        self.source = _Source(self.svid)
        self.opened = []

    def open_channel(self, target, svid, authorities):
        channel = _Channel(svid, authorities)
        self.opened.append(channel)
        return channel

    def channel(self):
        return _rotation.RotatingChannel(
            "signet.internal:8443",
            self.source,
            "example.org",
            open_channel=self.open_channel,
            now=self.clock,
        )

    def rotate(self, name, expires):
        self.source.default_svid = _Svid(_Cert(name, expires))
        return self.source.default_svid


@pytest.fixture(autouse=True)
def _quick_clock_checks(monkeypatch):
    monkeypatch.setattr(_rotation, "_CLOCK_CHECK_SECONDS", 0.01)


def _eventually(condition, timeout=2.0):
    deadline = time.monotonic() + timeout
    while not condition():
        assert time.monotonic() < deadline, "condition not met in time"
        time.sleep(0.005)


def _expiry_threads():
    return [t for t in threading.enumerate() if t.name == "signet-svid-expiry"]


def _assert_unavailable(call):
    with pytest.raises(grpc.RpcError) as raised:
        call()
    assert raised.value.code() == grpc.StatusCode.UNAVAILABLE
    return raised.value.details()


def test_stub_made_before_a_rotation_calls_on_the_new_svid():
    rig = _Rig()
    with rig.channel() as channel:
        stub = secrets_pb2_grpc.SecretsServiceStub(channel)
        stub.GetSecret(pb.GetSecretRequest(), timeout=1)
        new_svid = rig.rotate("second", _START + 2 * _HOUR)
        stub.GetSecret(pb.GetSecretRequest(), timeout=2)

        first, second = rig.opened
        assert second.svid is new_svid
        assert [c[3] for c in first.calls] == [{"timeout": 1}]
        assert [c[3] for c in second.calls] == [{"timeout": 2}]
        assert second.registered == [True]


def test_same_svid_keeps_one_connection_for_every_kind_of_call():
    rig = _Rig()
    with rig.channel() as channel:
        channel.unary_unary("/s/a").with_call("r")
        channel.unary_unary("/s/a").future("r")
        channel.unary_stream("/s/b")("r")
        channel.stream_unary("/s/c")("r")
        channel.stream_stream("/s/d")("r")

        (only,) = rig.opened
        assert [c[1] for c in only.calls] == [
            "with_call",
            "future",
            "__call__",
            "__call__",
            "__call__",
        ]


def test_changed_trust_bundle_opens_a_new_connection():
    rig = _Rig()
    with rig.channel() as channel:
        rig.source.x509_authorities = {"root-1", "root-2"}
        channel.unary_unary("/s/a")("r")

        assert rig.opened[1].authorities == {"root-1", "root-2"}


def test_earlier_connection_stays_open_until_its_svid_expires():
    rig = _Rig()
    with rig.channel() as channel:
        call = channel.unary_stream("/s/watch")("r")
        rig.rotate("second", _START + 2 * _HOUR)
        channel.unary_unary("/s/a")("r")
        assert not call.closed

        rig.clock.now = _START + _HOUR - datetime.timedelta(seconds=2)
        time.sleep(0.05)
        assert not call.closed

        # One second before the certificate expires, and the clock jumped.
        rig.clock.now = _START + _HOUR - datetime.timedelta(seconds=1)
        _eventually(lambda: call.closed)
        assert not rig.opened[1].closed


def test_svid_expires_with_the_first_certificate_of_its_chain():
    rig = _Rig()
    rig.source.default_svid = _Svid(
        _Cert("leaf", _START + 2 * _HOUR), _Cert("intermediate", _START + _HOUR)
    )
    with rig.channel() as channel:
        rig.clock.now = _START + _HOUR

        _assert_unavailable(lambda: channel.unary_unary("/s/a")("r"))
        _eventually(lambda: rig.opened[0].closed)


@pytest.mark.parametrize("how", ["__call__", "with_call", "future"])
def test_expired_svid_fails_the_call_and_opens_no_connection(how):
    rig = _Rig()
    with rig.channel() as channel:
        method = channel.unary_unary("/s/a")
        rig.clock.now = _START + 2 * _HOUR
        rig.rotate("stale", _START + _HOUR)

        details = _assert_unavailable(lambda: getattr(method, how)("r"))

        assert "expired" in details
        assert len(rig.opened) == 1
        assert rig.opened[0].calls == []


def test_calls_resume_when_a_new_svid_arrives_after_an_expiry():
    rig = _Rig()
    with rig.channel() as channel:
        rig.clock.now = _START + 2 * _HOUR
        _eventually(lambda: rig.opened[0].closed)

        rig.rotate("second", _START + 3 * _HOUR)
        channel.unary_unary("/s/a")("r")

        assert len(rig.opened[1].calls) == 1


def test_source_failure_and_missing_bundle_fail_the_call_as_unavailable():
    rig = _Rig()
    with rig.channel() as channel:
        rig.source.has_bundle = False
        assert "no X.509 bundle" in _assert_unavailable(
            lambda: channel.unary_unary("/s/a")("r")
        )
        rig.source.error = RuntimeError("source is closed")
        assert "source is closed" in _assert_unavailable(
            lambda: channel.unary_unary("/s/a")("r")
        )


def test_channel_cannot_be_made_on_an_expired_svid():
    rig = _Rig(lifetime=datetime.timedelta(seconds=1))

    with pytest.raises(SignetError, match="expired"):
        rig.channel()

    assert rig.opened == []


def test_connection_closed_as_a_call_starts_fails_it_as_unavailable():
    rig = _Rig()
    with rig.channel() as channel:
        connection = channel._current()
        method = channel.unary_unary("/s/a")
        channel._current = lambda: connection
        connection.close()

        _assert_unavailable(lambda: method("r"))


def test_subscribers_follow_the_newest_connection():
    rig = _Rig()
    seen = lambda connectivity: None
    with rig.channel() as channel:
        channel.subscribe(seen, try_to_connect=True)
        rig.rotate("second", _START + 2 * _HOUR)
        channel.unary_unary("/s/a")("r")
        first, second = rig.opened
        assert (first.subscribers, second.subscribers) == ([], [seen])

        channel.unsubscribe(seen)
        assert second.subscribers == []


def test_subscribe_without_a_usable_svid_waits_for_one():
    rig = _Rig()
    seen = lambda connectivity: None
    with rig.channel() as channel:
        rig.clock.now = _START + 2 * _HOUR
        channel.subscribe(seen)
        rig.rotate("second", _START + 3 * _HOUR)
        channel.unary_unary("/s/a")("r")

        assert rig.opened[1].subscribers == [seen]


def test_close_closes_every_connection_and_leaves_no_thread():
    before = len(_expiry_threads())
    rig = _Rig()
    channel = rig.channel()
    rig.rotate("second", _START + 2 * _HOUR)
    method = channel.unary_unary("/s/a")
    method("r")
    assert len(_expiry_threads()) == before + 2
    assert all(t.daemon for t in _expiry_threads())

    channel.close()
    channel.close()

    assert [c.closed for c in rig.opened] == [True, True]
    assert len(_expiry_threads()) == before
    with pytest.raises(ValueError, match="closed channel"):
        method("r")
    assert len(rig.opened) == 2
