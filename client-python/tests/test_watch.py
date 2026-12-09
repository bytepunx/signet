"""Tests for signet_client.restart's WatchBundle reconnect/coalescing loop.

Ported from go/restart_test.go — drives `_watch_loop` directly against
hand-written fakes, exactly like the Go test drives `watchLoop`.
"""

from __future__ import annotations

import queue
import threading
import time

import pytest

from signet_client.restart import Watch, _StreamHolder, _watch_loop

from .fakes import FakeWatchStream


def test_watch_loop_coalesces_rapid_changes():
    # 3 changes are pushed but the response queue is never "closed" (no
    # sentinel), so after they're drained the 4th recv() call just blocks —
    # no error, no reconnect, so open_stream is only ever called once.
    stream = FakeWatchStream()
    stream.push_changed()
    stream.push_changed()
    stream.push_changed()

    changes: "queue.Queue[bool]" = queue.Queue(maxsize=1)
    stop_event = threading.Event()

    thread = threading.Thread(
        target=_watch_loop, args=(lambda: stream, changes, stop_event), daemon=True
    )
    thread.start()
    try:
        # Wait until the loop has actually drained all 3 pushed events (the
        # 4th recv() call is the one that blocks) before checking coalescing
        # — otherwise this is racy: consuming the first signal before all 3
        # are processed just frees the buffer for a legitimately new one.
        deadline = time.monotonic() + 2
        while stream.recv_calls() < 4 and time.monotonic() < deadline:
            time.sleep(0.005)
        assert stream.recv_calls() >= 4, (
            f"watch loop only issued {stream.recv_calls()} recv calls, want >= 4"
        )

        assert changes.qsize() == 1, "expected exactly 1 coalesced pending signal"

        changes.get_nowait()
        assert changes.empty(), "expected no further pending signal after draining the coalesced one"
    finally:
        stop_event.set()


def test_watch_loop_reconnects_after_stream_error():
    first = FakeWatchStream()
    first.push_error(RuntimeError("boom"))

    second = FakeWatchStream()
    second.push_changed()

    attempts = {"n": 0}
    lock = threading.Lock()

    def open_stream():
        with lock:
            attempts["n"] += 1
            n = attempts["n"]
        return first if n == 1 else second

    changes: "queue.Queue[bool]" = queue.Queue(maxsize=1)
    stop_event = threading.Event()

    thread = threading.Thread(
        target=_watch_loop, args=(open_stream, changes, stop_event), daemon=True
    )
    thread.start()
    try:
        got = changes.get(timeout=4)
        assert got is True
    finally:
        stop_event.set()


def _signals_across_streams(monkeypatch, *scripts, seed: str = "") -> int:
    """Runs _watch_loop over one stream per script, each dropped after its
    events but the last, and returns how many change signals it put. ``seed``
    is the revision the loop starts from.
    """
    import signet_client.restart as restart_mod

    monkeypatch.setattr(restart_mod, "_WATCH_BACKOFF_MIN", 0.01)

    streams = []
    for i, script in enumerate(scripts):
        stream = FakeWatchStream()
        for push, revision in script:
            getattr(stream, push)(revision)
        if i < len(scripts) - 1:
            stream.push_error(RuntimeError("dropped"))
        streams.append(stream)
    unopened = iter(streams)

    # Unbounded, so that no signal is coalesced away before it is counted.
    changes: "queue.Queue[bool]" = queue.Queue()
    stop_event = threading.Event()
    thread = threading.Thread(
        target=restart_mod._watch_loop,
        args=(lambda: next(unopened), changes, stop_event, seed),
        daemon=True,
    )
    thread.start()
    try:
        # The recv() after the last stream's last event is the one that blocks.
        last, want = streams[-1], len(scripts[-1]) + 1
        deadline = time.monotonic() + 5
        while last.recv_calls() < want and time.monotonic() < deadline:
            time.sleep(0.005)
        assert last.recv_calls() >= want, "the watch loop did not drain every stream"
        return changes.qsize()
    finally:
        stop_event.set()
        streams[-1].cancel()
        thread.join(timeout=2)


@pytest.mark.parametrize(
    "scripts, signals",
    [
        pytest.param(
            [[("push_current", "r1")], [("push_current", "r2")]],
            1,
            id="changed-while-closed",
        ),
        pytest.param([[("push_current", "r1")]], 0, id="first-open"),
        pytest.param(
            [[("push_current", "r1")], [("push_current", "r1")]],
            0,
            id="reopened-unchanged",
        ),
        pytest.param(
            [[("push_current", "r1"), ("push_changed", "r2")], [("push_current", "r2")]],
            1,
            id="change-already-signalled",
        ),
        pytest.param(
            [[("push_current", "r1"), ("push_changed", "")], [("push_current", "r2")]],
            2,
            id="change-without-revision-keeps-the-last-one",
        ),
        pytest.param(
            [[("push_current", "r1")], [], [("push_current", "r2")]],
            1,
            id="remembered-past-a-stream-with-no-event",
        ),
    ],
)
def test_watch_loop_signals_a_change_found_on_reopening(monkeypatch, scripts, signals):
    assert _signals_across_streams(monkeypatch, *scripts) == signals


@pytest.mark.parametrize(
    "revision, scripts, signals",
    [
        pytest.param("r1", [[("push_current", "r2")]], 1, id="seeded-first-current-differs"),
        pytest.param("r1", [[("push_current", "r1")]], 0, id="seeded-first-current-same"),
        pytest.param("", [[("push_current", "r2")]], 0, id="not-seeded-first-current"),
        pytest.param(
            "r1",
            [[("push_current", "r1")], [("push_current", "r2")]],
            1,
            id="seeded-then-changed-while-closed",
        ),
        pytest.param("r1", [[("push_current", "")]], 0, id="seeded-server-sends-none"),
    ],
)
def test_watch_loop_starts_from_the_revision_it_is_given(monkeypatch, revision, scripts, signals):
    assert _signals_across_streams(monkeypatch, *scripts, seed=revision) == signals


def test_watch_bundle_hands_the_revision_to_its_loop():
    """watch_bundle(revision=...) reaches the loop: a first CURRENT of another
    revision is signalled through the public Watch.
    """

    class _Client:
        def __init__(self) -> None:
            self.stream = FakeWatchStream()
            self.stream.push_current("r2")

        def WatchServiceBundle(self, request):
            return _Call(self.stream)

    class _Call:
        def __init__(self, stream) -> None:
            self._stream = stream

        def __next__(self):
            return self._stream.recv()

        def cancel(self) -> None:
            self._stream.cancel()

    from signet_client.restart import watch_bundle

    seeded = _Client()
    with watch_bundle(seeded, "ns", "svc", revision="r1") as watch:
        assert watch.wait_for_change(timeout=2) is True

    plain = _Client()
    with watch_bundle(plain, "ns", "svc") as watch:
        assert watch.wait_for_change(timeout=0.3) is False


def test_watch_loop_backoff_on_repeated_open_failure(monkeypatch):
    """Addition beyond the Go suite: verify open_stream failures also go
    through the backoff sleep (not a hot retry loop) by monkeypatching the
    backoff floor down so the test stays fast while still asserting the
    sleep actually happened between attempts.
    """
    import signet_client.restart as restart_mod

    monkeypatch.setattr(restart_mod, "_WATCH_BACKOFF_MIN", 0.05)
    monkeypatch.setattr(restart_mod, "_WATCH_BACKOFF_MAX", 0.2)

    attempts = {"n": 0, "times": []}

    def open_stream():
        attempts["n"] += 1
        attempts["times"].append(time.monotonic())
        if attempts["n"] < 3:
            raise RuntimeError("still down")
        stream = FakeWatchStream()
        stream.push_changed()
        return stream

    changes: "queue.Queue[bool]" = queue.Queue(maxsize=1)
    stop_event = threading.Event()

    thread = threading.Thread(
        target=restart_mod._watch_loop, args=(open_stream, changes, stop_event), daemon=True
    )
    thread.start()
    try:
        assert changes.get(timeout=4) is True
        assert attempts["n"] >= 3
        gaps = [b - a for a, b in zip(attempts["times"], attempts["times"][1:])]
        assert all(g >= 0.04 for g in gaps), f"expected backoff between retries, got gaps={gaps}"
    finally:
        stop_event.set()


def test_watch_public_wrapper_wait_for_change_and_close():
    """Exercises the public Watch wrapper (not just the internal
    _watch_loop) end to end against a fake stream factory. Wires up a
    _StreamHolder (as watch_bundle() does for real streams) so close() can
    unblock the background thread's in-flight, otherwise-blocking recv()
    call — proving Watch.close() actually terminates the thread promptly
    rather than leaking it.
    """
    stream = FakeWatchStream()
    stream.push_changed()
    holder = _StreamHolder()

    def open_stream():
        holder.set(stream)
        return stream

    watch = Watch(open_stream, holder=holder)
    try:
        assert watch.wait_for_change(timeout=2) is True
        assert watch.wait_for_change(timeout=0.2) is False
    finally:
        watch.close(timeout=2)

    assert not watch._thread.is_alive()


def test_watch_context_manager_closes():
    stream = FakeWatchStream()
    stream.push_changed()
    holder = _StreamHolder()

    def open_stream():
        holder.set(stream)
        return stream

    with Watch(open_stream, holder=holder) as watch:
        assert watch.wait_for_change(timeout=2) is True

    assert not watch._thread.is_alive()
