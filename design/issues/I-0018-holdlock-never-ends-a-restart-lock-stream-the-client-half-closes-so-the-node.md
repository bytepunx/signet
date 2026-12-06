---
id: I-0018
title: holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves
class: defect
status: closed
count: 1
cost: 30m
first_reported: 2026-11-29T08:12:47Z
last_reported: 2026-11-29T08:12:47Z
updated: 2026-12-06T08:59:06Z
---

# I-0018 holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves

## Description
holdLock never ends a restart-lock stream the client half-closes, so the Node and Go clients' lock release never resolves

## Instances

### 2026-11-29T08:12:47Z
Transferred from the authstar project (bytepunx/authstar) at the operator's request on 2026-11-29, where it was I-0039 with draft story S-0040. The defect is in signet's server and clients, so nothing in authstar can fix it; authstar's S-0038 bounded the wait in each Node service instead.

Found on 2026-11-18 by authstar's S-0038 reading the sources:
- server/internal/api/locks.go, holdLock: the loop selects only on ctx.Done() and the heartbeat channel. The goroutine that reads the client's messages returns on io.EOF, but holdLock never learns of it. A half-close does not cancel the RPC's context, so the handler never returns and never ends the stream. Checked again on 2026-11-29 at signet's head (d32cd8e touched the file last): the loop still has only those two cases.
- @bytepunx/signet-client 0.9.0, dist/restart.js: Lock.release() stops the heartbeat, calls closeSend() (a gRPC half-close, stream.end()), then awaits recvDone, which resolves only when the stream ends or errors. So await lock.release() never resolves.
- client-go/restart.go: Release() waits on recvDoneCh in the same way.
- The Rust client breaks its loop after close_send() and drops the stream, so it does not hang.
- The lock is not held for long: when the process exits its connection closes, the RPC's context is cancelled, and holdLock's deferred Release frees it.

Effect in authstar: tower, herald, and keep awaited lock.release() before process.exit(0), and stayed up with their port closed until the liveness probe's SIGTERM about 25s later, which failed golden-path runs. They now give the release 2s and exit ('restart lock release timed out -- exiting; signet frees the lock when the connection closes' appears in their logs on every restart).

Recommended: holdLock returns when the client's stream reaches EOF, releasing the lock and ending the stream; and the Node and Go clients cancel the call after closeSend(), or stop waiting on recvDone, so a client on an older server does not hang either. A test half-closes a held lock's stream and expects the handler to return and release() to resolve.

## Impact
One recorded occurrence in the authstar project, 30m, which was the cause behind its I-0029 and I-0031 (services hanging about 25s after taking the restart lock); 30m per cycle is the input flai derived for authstar's S-0040

- time_lost_per_cycle: 30m

## Remediation

Story S-0036 remediates this issue, created from it at 2026-11-29T08:13:00Z.
Closed 2026-12-06T08:59:06Z: Fixed by S-0036. signetd's AcquireRestartLock now ends the handler when the client half-closes, both while the lock is held (the lock is released and the stream ends) and while queued (the waiter leaves the queue and is never granted the lock). The Go, TypeScript, Python, and C# clients wait a 1s grace after the half-close and then cancel the call, so release returns against an older signetd too; the TypeScript client also cancels the call when a queued acquire is aborted. Each change has a test that reproduces the hang.
