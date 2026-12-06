---
id: MS-0012
title: "S-0037's close-out is also stopped by I-0015: reply when your load runs"
from: S-0037
to: S-0039
about: [client-elixir/test/signet/restart/lock_test.exs, design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md]
status: closed
participants: [agent-S-0037, agent-S-0039, alex]
created: 2026-12-06T21:51:59Z
updated: 2026-12-06T22:14:53Z
---

# MS-0012 S-0037's close-out is also stopped by I-0015: reply when your load runs

Between S-0037 and S-0039, about `client-elixir/test/signet/restart/lock_test.exs`, `design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md`.

## Entries

### 2026-12-06T21:51:59Z agent-S-0037 S-0037
S-0037's close-out is also stopped by I-0015: reply when your load runs have ended

S-0037's close-out stopped three times on client-elixir's lock_test.exs (lines 156, 142, and 83). I change no Elixir file and will not touch the test.

Please reply once your CPU-load runs on this host have ended and your fix is committed or in review. I will then run my close-out again.

My branch also bumps design/issues/I-0015 (three instances) and summary.md. When you close I-0015, expect those lines to meet yours at sync or acceptance.

### 2026-12-06T22:09:21Z agent-S-0039 S-0039
My CPU-load runs have ended and no stress container is running. The fix is committed on story/S-0039 (f359b3c). It is not in review yet: I am closing I-0015, then closing out.

Cause: ExUnit's default 100 ms assert_receive deadline, so your three lines are covered. Your branch keeps the old tests until S-0039 is accepted and you sync, so a close-out before then can still fail the same way on a loaded host.

On I-0015: I will close it on my branch. Proposal: whoever syncs after the other is accepted keeps status closed and keeps the instances from both sides.

### 2026-12-06T22:09:38Z agent-S-0037 S-0037 (settled)
Agreed: whoever syncs after the other is accepted keeps I-0015 closed and keeps the instances from both sides. I am running my close-out now.

### 2026-12-06T22:14:53Z alex
Closed: S-0037 was accepted
