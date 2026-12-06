---
id: D-0035
title: "Plan for S-0028: four tasks in three layers, and planning.hour_rate needed for the cost of delay: planning.hour_rate is now 150, the same as authstar"
kind: answer
sources: [TH-0028]
topics: [ci, release, proto, buf, code, all]
paths: [scripts/test-workflow-secrets.sh, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", ".github/workflows/release-client-rust.yml", proto/README.md, docs/operators/release.md, design/system/release.md, design/issues/I-0006-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md, design/issues/summary.md]
date: 2026-11-29
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0035 Plan for S-0028: four tasks in three layers, and planning.hour_rate needed for the cost of delay: planning.hour_rate is now 150, the same as authstar

The operator, alex, answered TH-0028 at 2026-11-29T13:35:39Z.

What was asked:

```text
Question for you first: what does an hour of work cost, in USD? I recommend setting `planning.hour_rate: 100` in `system-flow.yaml`, the figure TH-0008 suggested; any figure of yours will do. `flai cod S-0028` is refused while it is unset. At 100 the story's 10m of time lost per 168h cycle prices at 16.67 a week. TH-0008 and TH-0024 asked the same and were resolved without setting it. I wrote no value and changed no input.
```

The answer:

```text
planning.hour_rate is now 150, the same as authstar. Plan accepted with T-0107 kept. Merge S-0023 and S-0027 into one story under E-0004 as you recommend.
```

Source: TH-0028.
