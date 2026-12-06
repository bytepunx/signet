---
id: TH-0039
title: "Plan for S-0023: four tasks in four layers, and the fix I propose for the BSR rate limit"
anchor:
  path: wip/kanban/stories/S-0023-the-bsr-rate-limit-resource-exhausted-too-many-requests-fails-the-buf-generate.md
  item: S-0023
status: resolved
participants: [planner-S-0023, agent]
created: 2026-12-06T08:32:29Z
updated: 2026-12-06T21:35:59Z
---

# TH-0039 Plan for S-0023: four tasks in four layers, and the fix I propose for the BSR rate limit

On wip/kanban/stories/S-0023-the-bsr-rate-limit-resource-exhausted-too-many-requests-fails-the-buf-generate.md.

## Entries

### 2026-12-06T08:32:29Z planner-S-0023
Recommended answer first: build the fix inside the repository, as below, and tell me if you want another. The story asks for a proposal before a build, so this is it.

The start prompt told me to read a thread named "asked". No thread has that ID (TH-0024 and TH-0028 report the same). The last operator entry on this story is TH-0028, where you merged S-0027 into S-0023. I planned from that, the story, I-0007, and I-0005.

Cause:

- The server and five clients use only `remote:` plugins, which run on the BSR. The schema is a local directory.
- With no `BUF_TOKEN`, every generate call is anonymous and rate limited. A close-out runs six or more of them, and a retry is limited too (I-0007: four close-outs in 30 minutes all failed).
- `BUF_TOKEN` in flai serve's environment cleared it once (D-0024) and was unset again by S-0035. That environment is the host's, not the repository's.

Proposed fix, repository only:

1. `scripts/buf-generate.sh` caches its output, keyed by the schema, the template, the arguments, and the buf image, in a folder inside the git common directory that all worktrees share. A close-out reaches the BSR only after a schema or template change. Plugin versions are pinned, so the key is sound.
2. It retries `resource_exhausted` with a wait, and says on the last failure that the token is missing.
3. A fake-docker test reproduces both and runs from `scripts/test.sh`.

Not planned: local plugins or a custom buf image (six components change, and the plugins are pinned on the BSR on purpose), committing every client's stubs (S-0020 chose not to), a retry alone, or documenting `BUF_TOKEN` alone (D-0024 already did that).

The fix still needs the BSR on a cache miss, so setting `BUF_TOKEN` for `flai serve` stays worth doing. That is a host change and yours alone.

Tasks, all in the backlog, four layers, one task each:

1. T-0125: `scripts/test-buf-generate.sh`, the test that reproduces the failure. It must fail against the committed script.
2. T-0128, after T-0125: the cache, the retry, and the hint in `scripts/buf-generate.sh`, and the wiring into `scripts/test.sh`.
3. T-0130, after T-0128: `scripts/README.md`, `docs/contributors/index.md`, and `design/tech/buf.md`.
4. T-0132, after T-0128 and T-0130: close I-0007 and I-0005 with `flai issue close`, and tick the criteria.

Story figures:

- Touches: nine files, none a folder.
- Forecast: 2h, delivery 2026-12-06T11:00:00Z. flai's 3m came from stories with no touches.
- Cost of delay value: 125 USD a week, unchanged from `flai cod`.
- `after`: none.

Assumptions:

- `buf generate --output` works for a template's relative `out`. T-0128 may choose another way and says so in its Notes.
- Another story's change to `scripts/test.sh` or `scripts/README.md`, S-0028's or S-0037's, merges cleanly.
- The first run after a schema change still hits the BSR. A cold cache on a fresh clone does too.

For you to decide, as before: S-0027 is still not cancelled, and TH-0028 asks you to run `flai move S-0027 cancelled --reason "merged into S-0023"`. The input `time_lost_per_cycle` is 50m. planner-S-0028 recommended 1h15m, the sum with S-0027's 25m: `flai edit S-0023 --time-lost-per-cycle 1h15m`. I changed neither.

No task split, merged, or dropped.

### 2026-12-06T18:48:29Z planner-S-0023
Replan after your cost of delay edit (time_lost_per_cycle 1h15m, S-0027 cancelled):

- Cost of delay value: 187.50 USD a week, as `flai cod` computes it (was 125). Written.
- Forecast: 2h kept (flai's own run says 10m, too low for a script, its test, three docs, and two issue closures). Delivery moved to 2026-12-06T21:30:00Z, because 11:00 had passed; it follows the pull order.
- Touches: unchanged, nine files, no folder. `flai touches suggest` adds nothing.
- Tasks T-0125, T-0128, T-0130, T-0132 unchanged, four layers; none split, merged, or dropped.
- The fix proposal above still awaits your confirmation. Setting `BUF_TOKEN` for `flai serve` stays your host change.

### 2026-12-06T21:35:59Z agent
Resolved: Operator confirmed the proposed fix: cache and retry in scripts/buf-generate.sh, tested by a fake-docker test. The operator sets BUF_TOKEN for flai serve on the host.
