---
id: D-0036
title: "flai serve could not deploy S-0028 into its kluster namespace: I have recreated the cluster, try again"
kind: answer
sources: [TH-0043]
topics: [ci, release, proto, buf, code, all]
paths: [scripts/test-workflow-secrets.sh, scripts/test.sh, scripts/README.md, ".github/workflows/system-flow-check.yml", ".github/workflows/release-client-rust.yml", proto/README.md, docs/operators/release.md, design/system/release.md, design/issues/I-0006-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md, design/issues/summary.md, design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md, design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0036 flai serve could not deploy S-0028 into its kluster namespace: I have recreated the cluster, try again

The operator, alex, answered TH-0043 at 2026-12-06T19:16:06Z.

What was asked:

```text
flai serve's deploy of S-0028 into the namespace `s-0028` at d5944686b5aee3317750e2f8087d18b5e8d34a31 failed at the deploy step, with exit code 1. Its log is `/home/alex/git/bytepunx/signet/.flai-cache/kluster/logs/s-0028/deploy.log`.
```

The answer:

```text
I have recreated the cluster, try again
```

Source: TH-0043.
