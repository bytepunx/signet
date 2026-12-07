---
id: D-0050
title: "A restart-lock path that ends on a failed `Recv` returns `stream.Context().Err()`, never a bare nil, because a cancel readies it and `ctx.Done` together"
kind: cause
sources: [I-0030, S-0041]
topics: [restart-lock, server, go, testing]
paths: [server/internal/api/locks.go, server/internal/api/locks_test.go]
date: 2026-12-07
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0050 A restart-lock path that ends on a failed `Recv` returns `stream.Context().Err()`, never a bare nil, because a cancel readies it and `ctx.Done` together

In signetd's `AcquireRestartLock`, the goroutine that reads the client closes `eofCh` whenever `Recv` fails: after a half-close, and also when the stream is cancelled. On a cancel `eofCh` and `ctx.Done` are ready together and Go's `select` picks either. A path that returned nil on `eofCh` therefore reported a cancelled queued waiter as a clean end.

S-0041 made the four `eofCh` paths, `holdLock`'s among them, return the stream context's error: nil after a half-close, `context.Canceled` after a cancel.

The failure showed only on a loaded host: 3000 runs on an idle one did not fail it. Test such a race by forcing both cases ready, as `TestAcquireRestartLock_CancelSeenWithFailedRecvReturnsCanceled` does.

Sources: I-0030, S-0041 (`wip/archive/agents/S-0041.md`, Decisions).
