---
id: T-0117
type: task
nature: remediation
title: Bound the Python client's lock release against a server that never ends the stream
status: done
parent: S-0036
owner: alex
created: 2026-11-29T13:35:48Z
updated: 2026-12-06T08:50:29Z
transitions:
  - to: ready
    at: 2026-12-06T08:31:29Z
    by: agent-S-0036
  - to: in-progress
    at: 2026-12-06T08:31:29Z
    by: agent-S-0036
  - to: done
    at: 2026-12-06T08:50:29Z
    by: agent-S-0036
stream: S-0036
tags: [client-python]
touches: [client-python/src/signet_client/restart.py, client-python/tests/fakes.py, client-python/tests/test_lock.py, client-python/tests/test_grpc_adapters.py, client-python/README.md]
usage:
  source: log
  seconds: 1140
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 7
      output: 1384
      cache_read: 369248
      cache_write: 15768
      cost: 0.0973
---
# T-0117 Bound the Python client's lock release against a server that never ends the stream

## Work

I-0018 names Node and Go, but `Lock.release()` in `client-python/src/signet_client/restart.py` has the same unbounded wait: it calls `close_send()` and then `self._recv_done.wait()`. Add a cancel to the `LockStream` protocol, implemented with the gRPC call's `cancel()` in `_GrpcLockStream`; tolerate a caller's stream that lacks it. `release()` closes the send side, waits a short grace on `_recv_done` (1s proposed), then cancels. A cancel after release is not reported as a lost lock.

Let the fakes in `tests/fakes.py` and `tests/test_grpc_adapters.py` stay open after the half-close until cancelled, where a test asks for an old server.

Say in `client-python/README.md` that `release()` returns even against such a server.

Waits for no task: it is tested against the fakes.

## Done when

- A test releases a lock on a fake that never ends the stream; `release()` returns within a bound and the call was cancelled. The test hangs or fails on the code before the change.
- `lost_event` stays unset on an intentional release, and the receive thread ends.
- The existing `client-python` tests pass.
- The README states the behaviour.

## Notes
