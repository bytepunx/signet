---
id: I-0030
title: AcquireRestartLock returns nil instead of context.Canceled for a cancelled queued waiter, because its eofCh case races ctx.Done
class: defect
status: closed
count: 1
cost: 15m
first_reported: 2026-12-06T23:46:27Z
last_reported: 2026-12-06T23:46:27Z
updated: 2026-12-06T23:56:44Z
---

# I-0030 AcquireRestartLock returns nil instead of context.Canceled for a cancelled queued waiter, because its eofCh case races ctx.Done

## Description
AcquireRestartLock returns nil instead of context.Canceled for a cancelled queued waiter, because its eofCh case races ctx.Done

## Instances

### 2026-12-06T23:46:27Z
S-0022 close-out (job S-0022-20261206T230447Z), 2026-12-06: the server tier failed TestAcquireRestartLock_ContextCancelWhileWaiting ('want context.Canceled, got <nil>'); S-0022 changes only design/issues. Cause, by reading: S-0036 added eofCh, which the Recv goroutine closes when Recv fails, including when the stream's context is cancelled. AcquireRestartLock's wait loop selects on both <-ctx.Done() (returns ctx.Err()) and <-eofCh (returns nil), so when both are ready Go picks at random, and a cancelled waiter's handler returns nil instead of Canceled. The closed(eofCh) early returns and holdLock's eofCh case have the same shape. 3000 runs on an idle host did not fail it; it shows under a loaded host. Fix: return ctx.Err() on the eofCh paths (nil on a half-close, Canceled on a cancel).

## Remediation

Story S-0041 remediates this issue, created from it at 2026-12-06T23:46:28Z.
Closed 2026-12-06T23:56:44Z: Fixed by S-0041: AcquireRestartLock's four eofCh paths return the stream context's error, nil after a half-close and context.Canceled after a cancel, so it no longer matters which case select picks. TestAcquireRestartLock_CancelSeenWithFailedRecvReturnsCanceled forces both ready and fails without the fix.
