---
id: T-0253
type: task
nature: remediation
title: Add a Python channel that opens a connection per SVID and makes no call on an expired one
status: done
parent: S-0071
owner: alex
created: 2026-12-09T00:40:49Z
updated: 2026-12-09T01:19:35Z
transitions:
  - to: ready
    at: 2026-12-09T01:11:26Z
    by: agent-S-0071
  - to: in-progress
    at: 2026-12-09T01:11:27Z
    by: agent-S-0071
  - to: done
    at: 2026-12-09T01:19:35Z
    by: agent-S-0071
stream: S-0071
tags: [client-python]
touches: [client-python/src/signet_client/_rotation.py, client-python/tests/test_rotation.py, design/adrs/README.md, design/adrs/0007-a-dialed-python-workload-channel-holds-one-connection-per-svid-and-makes-no.md, design/system/overview.md]
usage:
  source: log
  seconds: 488
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 27
      output: 15926
      cache_read: 1967179
      cache_write: 61973
      cost: 0.5732
---
# T-0253 Add a Python channel that opens a connection per SVID and makes no call on an expired one

## Work

Waits for nothing.

Add `client-python/src/signet_client/_rotation.py`: a `grpc.Channel` over an X.509 source, following ADR-0003 for the client's own SVID.

- Choose the underlying channel at each call, not when the stub is made: a generated stub binds its callables once, so each callable resolves the live channel when it is invoked. Forward whatever keyword arguments the generated stubs pass, such as `_registered_method`.
- Read the source's current context at each call. A different leaf certificate gets a new underlying channel, with its own certificate, key, and trust bundle.
- An SVID expires when the first certificate of its chain does. Close its channel one second before that, which ends the calls still on it. Leave an older channel open until then, so a rotation cuts no call.
- With no unexpired SVID, fail the call with an `UNAVAILABLE` `grpc.RpcError` and open no connection. Check the wall clock at each call, not only the timer.
- Closing the channel closes every underlying channel and stops its timers. No timer keeps the process alive.

Check in the test image that the installed `spiffe` `X509Source` returns the new context after a rotation. If it does not, say so on a thread before building around it.

Record the decision with `flai adr new --commit`, naming ADR-0004 and ADR-0003, and saying that the server certificate's expiry is left to I-0047.

Unit tests in `client-python/tests/test_rotation.py` use a fake source, a fake channel factory, and a clock they set.

## Done when

- A new SVID takes the next call, and a call on the earlier channel keeps running until that SVID expires.
- With only an expired SVID, a call fails with `UNAVAILABLE` and no channel is opened.
- Closing the channel closes every underlying channel and leaves no thread behind.
- The ADR is committed and indexed, and `scripts/test-client-python.sh` passes.

## Notes
