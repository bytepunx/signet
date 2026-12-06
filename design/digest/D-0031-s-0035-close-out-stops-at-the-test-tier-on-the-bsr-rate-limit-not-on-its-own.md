---
id: D-0031
title: "S-0035 close-out stops at the test tier on the BSR rate limit, not on its own files: how do I proceed: I've set the environment variables. lets try this again"
kind: answer
sources: [TH-0025]
topics: [release, ci, github, testing, all]
paths: [system-flow.yaml, scripts/kluster-env.sh, scripts/kluster-build.sh, scripts/kluster-deploy.sh, scripts/kluster-teardown.sh, scripts/test-kluster-env.sh, scripts/test-kluster-build.sh, scripts/test-kluster-deploy.sh, scripts/test-kluster-teardown.sh, scripts/test.sh, scripts/README.md, docs/operators/kluster.md, docs/operators/index.md, design/issues/I-0012-concurrent-flai-test-runs-in-one-worktree-corrupt-client-elixir-deps-so-later.md, design/issues/summary.md, design/issues/I-0007-the-bsr-rate-limit-resource-exhausted-too-many-requests-fails-the-buf-generate.md]
date: 2026-11-08
status: absorbed
absorbed_by: "docs/contributors/index.md#stub-generation-and-the-buf-schema-registry"
asked_again: []
cited: []
---

# D-0031 S-0035 close-out stops at the test tier on the BSR rate limit, not on its own files: how do I proceed: I've set the environment variables. lets try this again

The operator, alex, answered TH-0025 at 2026-11-08T00:58:39Z. S-0035's close-out had stopped at the test tier on the BSR rate limit.

The answer:

```text
I've set the environment variables. lets try this again
```

This states the same fact as D-0024, which now holds it: rely on that entry.

Source: TH-0025.
