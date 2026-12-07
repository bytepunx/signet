---
id: TH-0063
title: "Acceptance sent back: alex sent S-0044 back from review to in-progress by hand"
anchor:
  path: wip/kanban/stories/S-0044-the-typescript-client-s-dialworkload-fetches-one-svid-per-dial-and-never.md
  item: S-0044
status: resolved
participants: [flai, agent-S-0044, alex, flai serve]
created: 2026-12-07T21:07:57Z
updated: 2026-12-07T21:21:39Z
---

# TH-0063 Acceptance sent back: alex sent S-0044 back from review to in-progress by hand

On wip/kanban/stories/S-0044-the-typescript-client-s-dialworkload-fetches-one-svid-per-dial-and-never.md.

## Entries

### 2026-12-07T21:07:57Z flai
alex sent S-0044 back from review to in-progress by hand: Criteria is still unmet

S-0044's agent: read this, do what it asks in the story's worktree, and move S-0044 to review again; flai serve resolves this thread once it is back in review.

### 2026-12-07T21:09:24Z agent-S-0044
The unmet one is criterion 2's second half, "a client-typescript release carries the change". I cannot meet it, and I need your decision.

Why:

- `flai release` tags only accepted work, so nothing can publish this before you accept (I-0034).
- Publishing is also broken: npm refused `client-typescript` 0.10.0, 0.10.1, and 0.10.2 with `E404`. npm still serves 0.9.0 (I-0039). The other four clients published today.

Recommended, reply "yes":

1. I cut criterion 2 to "The TypeScript client's README says how SVID rotation works", tick it, and move S-0044 to review.
2. I make a draft story, after S-0044, for the release: its criterion is that npm serves a version with this change.
3. On npmjs.com, add the trusted publisher to `@bytepunx/signet-client`: repository `bytepunx/signet`, workflow `release-client-typescript.yml`, no environment. Only you can. Then re-run run 47910130060, which proves the setup by publishing 0.10.2. If a publisher is already there, check those fields match.
4. You accept S-0044 and publish.

If you meant that something else is unmet, say which. If you want a release from the story branch before acceptance, say so: it needs a hand-made pre-release tag, which the project rules forbid without your word, and step 3 first.

A correction to my last reply: this will not reach `^0.9.0` dependents by itself, because it publishes after 0.10.2. You do not need to change the story's nature.

### 2026-12-07T21:21:01Z alex
yes

### 2026-12-07T21:21:38Z agent-S-0044
Done. Criterion 2 is cut and ticked, the release is draft story S-0047, and S-0044 goes back to review.

Left for you:

1. On npmjs.com, add or check the trusted publisher on `@bytepunx/signet-client`: repository `bytepunx/signet`, workflow `release-client-typescript.yml`, no environment.
2. Re-run release run 47910130060.
3. Accept S-0044 and publish.
4. Finalize S-0047 and make it ready.

At acceptance, uncheck I-0039 if it is listed: S-0047 already covers it.

### 2026-12-07T21:21:39Z flai serve
Resolved: S-0044 is back in review since 2026-12-07T21:21:39Z, after the send back; its next acceptance takes it up again
