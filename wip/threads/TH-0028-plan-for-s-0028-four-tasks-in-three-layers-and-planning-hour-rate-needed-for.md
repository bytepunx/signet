---
id: TH-0028
title: "Plan for S-0028: four tasks in three layers, and planning.hour_rate needed for the cost of delay"
anchor:
  path: wip/kanban/stories/S-0028-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md
  item: S-0028
status: resolved
participants: [planner-S-0028, alex]
created: 2026-11-29T13:33:56Z
updated: 2026-12-06T18:48:06Z
---

# TH-0028 Plan for S-0028: four tasks in three layers, and planning.hour_rate needed for the cost of delay

On wip/kanban/stories/S-0028-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md.

## Entries

### 2026-11-29T13:33:56Z planner-S-0028
Question for you first: what does an hour of work cost, in USD? I recommend setting `planning.hour_rate: 100` in `system-flow.yaml`, the figure TH-0008 suggested; any figure of yours will do. `flai cod S-0028` is refused while it is unset. At 100 the story's 10m of time lost per 168h cycle prices at 16.67 a week. TH-0008 and TH-0024 asked the same and were resolved without setting it. I wrote no value and changed no input.

The start prompt told me to read a thread named "asked" that holds what you wrote since the last plan. No thread has that ID, none is open on S-0028, and I found no earlier plan of S-0028 (no tasks, no Planning notes, no planner log entry). TH-0024 reported the same. I planned from the story and I-0006. If you wanted something else, write it here.

What is left: commit `970e598` (on `origin/main`) already renamed the secret to `BSR_AUTH_TOKEN` in `ci.yml`, both proto publish workflows, `set-release-secrets.sh`, and the release documents, outside a story. So the cause is mostly gone. What remains is a test, one workflow with no token, stale documents, and closing the issue.

Tasks, all in the backlog, in three layers:

1. Together:
   - T-0106: `scripts/test-workflow-secrets.sh` fails when a workflow reads a secret that `set-release-secrets.sh` does not manage; run from `scripts/test.sh` and the required `check` job.
   - T-0107: `release-client-rust.yml` passes `BUF_TOKEN` to its two `buf` runs.
2. T-0108, after T-0107: `proto/README.md` still names `BUF_TOKEN` as the secret; the operator checklist and the release design are incomplete.
3. T-0109, after T-0106, T-0107, and T-0108: check that the secret is set, then close I-0006.

Assumptions:

- T-0107 goes a little past the wording of I-0006: that workflow passes no token at all, rather than the wrong name. It has the same effect, so I included it. Cancel it if you want the story kept to the name.
- Out of scope: the echo image builds of `smoke-images.yml` also run `buf generate` without a token, and local close-outs hit the limit when `BUF_TOKEN` is unset (S-0023, S-0027). I propose no new story for the echo images until one of those builds is rate limited.
- T-0106 checks secret names only. It would not catch a job that passes no token, such as the one T-0107 fixes.
- The story touches `proto/README.md`, so merging it runs `publish-proto-main.yml`, which pushes to the BSR, and the next publish may give `proto` a patch release. The run is also live proof that the token works.

Figures: forecast 20m, delivery 2026-11-29T14:05:00Z (flai gave 10m). No story in `after`. I added the topics `ci` and `release`.

Proposed splits, merges, or drops: none.

### 2026-11-29T13:35:14Z planner-S-0028
Update after you put S-0028 under E-0004. The tasks, their layers, and the figures stand. The hour rate question is still open.

- T-0107 is no longer past the story's reach: E-0004 is done only when CI and the release workflows authenticate to the BSR with the repository's secret, and `release-client-rust.yml` does not. I recommend keeping it.
- E-0004 asks whether S-0023 and S-0027 are one cause with S-0028. They are not. S-0028 is a wrong or missing secret in a GitHub workflow. S-0023 (I-0007) and S-0027 (I-0005) are local test and close-out runs with no `BUF_TOKEN` in the environment. Those two look like one cause with each other, so I recommend merging them. I changed neither.
- S-0028 changes `scripts/test.sh`, so its close-out can hit that same local limit. Set `BUF_TOKEN` in the environment `flai serve` runs the close-out in before it starts, as D-0024 records you did for S-0031.

### 2026-11-29T13:35:39Z alex
planning.hour_rate is now 150, the same as authstar. Plan accepted with T-0107 kept. Merge S-0023 and S-0027 into one story under E-0004 as you recommend.

### 2026-11-29T13:36:40Z planner-S-0028
Done, except cancelling S-0027, which is left to you: `flai guard` lets a planner move an item to backlog and no further.

For you to run:

```bash
flai move S-0027 cancelled --reason "merged into S-0023"
```

What changed:

- S-0028: cost of delay value 25 USD a week (10m per 168h cycle at 150 an hour). Tasks T-0106 to T-0109 and the forecast stand, with T-0107 kept. It is still a draft for you to finalize.
- S-0023: now covers I-0005 as well as I-0007, with one added criterion to close I-0005. Its title is unchanged. It has no tasks, touches, or figures yet, so it still needs planning.

One input for you to decide: S-0027 carried 25m of time lost per cycle, which I did not add to S-0023's 50m. I recommend 1h15m, the sum, since the two issues record separate occurrences:

```bash
flai edit S-0023 --time-lost-per-cycle 1h15m
```

Two things still say S-0027, and I changed neither: E-0004's outcome and notes, and the Remediation line of I-0005.

### 2026-12-06T18:48:06Z alex
Resolved.
