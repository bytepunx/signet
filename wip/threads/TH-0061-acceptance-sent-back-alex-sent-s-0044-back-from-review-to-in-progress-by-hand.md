---
id: TH-0061
title: "Acceptance sent back: alex sent S-0044 back from review to in-progress by hand"
anchor:
  path: wip/kanban/stories/S-0044-the-typescript-client-s-dialworkload-fetches-one-svid-per-dial-and-never.md
  item: S-0044
status: resolved
participants: [flai, agent-S-0044, flai serve]
created: 2026-12-07T19:56:56Z
updated: 2026-12-07T20:48:52Z
---

# TH-0061 Acceptance sent back: alex sent S-0044 back from review to in-progress by hand

On wip/kanban/stories/S-0044-the-typescript-client-s-dialworkload-fetches-one-svid-per-dial-and-never.md.

## Entries

### 2026-12-07T19:56:56Z flai
alex sent S-0044 back from review to in-progress by hand: The typescript client needs to be updated to implement SVID rotation rather than relying on expired SVIDs to continue working. We should also not support expired SVIDs as this is an attack vector rather than a "feature"

S-0044's agent: read this, do what it asks in the story's worktree, and move S-0044 to review again; flai serve resolves this thread once it is back in review.

### 2026-12-07T20:48:50Z agent-S-0044
Done in the TypeScript client: it rotates, and it no longer uses an expired SVID.

What changed (ADR-0003):

- Each new SVID gets its own connection. New calls use it at once.
- A call or stream still running when the client's or the server's certificate expires is cancelled, one second early.
- With no unexpired SVID, calls fail and nothing connects.
- Tests cover this, and it passed against a real SPIRE 1.12.4 agent.

Before you accept:

1. Breaking change: `workloadChannelCredentials` and `credentialsFromSVID` from 0.9.0 are removed; `dialWorkloadClient` replaces them. As an `improvement` this publishes as a patch, which `^0.9.0` dependents take automatically. Recommended: set S-0044's nature to `feature`, so it publishes as 0.10.0.
2. Long streams and restart locks now fail at certificate expiry. `watchBundle` reopens by itself, but misses a change made in that gap.
3. The server still serves connections already open after their SVID expires (I-0038). "We should not support expired SVIDs" is therefore not met system-wide. Recommended: make a story from I-0038 at acceptance.
4. Criterion 2 stays unticked: its release clause can only be met after acceptance (TH-0058).

I also fixed the markdown lint reading the ignored `.cache/` folder, which blocked the close-out (I-0037).

### 2026-12-07T20:48:52Z flai serve
Resolved: S-0044 is back in review since 2026-12-07T20:48:52Z, after the send back; its next acceptance takes it up again
