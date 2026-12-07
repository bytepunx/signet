---
id: D-0057
title: "Plan of S-0044: rotating SVID source in three layers, one cost of delay input, and criterion 2: Recommended: change criterion 2 of S-0044 to \"The TypeScript client's README says how SVID rotation…"
kind: answer
sources: [TH-0058]
topics: [client-typescript, node, code, all]
paths: [client-typescript/README.md, client-typescript/src/workload.ts, client-typescript/src/workload.test.ts, client-typescript/src/index.ts, client-typescript/src/x509source.ts, client-typescript/src/x509source.test.ts, client-typescript/src/fake-workload-api.ts, client-typescript/src/rotation.test.ts, client-typescript/package.json, client-typescript/package-lock.json, client-typescript/examples/gitops-workload/main.ts, design/tech/grpc-typescript.md, design/tech/README.md, design/adrs/0002-the-typescript-client-follows-the-spiffe-workload-api-stream-over-node-http2-so.md, design/adrs/README.md, client-typescript/src/identity-retry.ts, client-typescript/src/pem.ts, client-typescript/src/workload-api.ts, design/issues/I-0025-flai-test-runs-the-whole-suite-for-a-markdown-only-change-because-the-manifest.md, design/issues/summary.md, design/issues/I-0035-the-typescript-client-s-npm-package-ships-its-compiled-tests-and-test-fixtures.md, client-typescript/src/client.ts, client-typescript/src/rotating-channel.ts, design/adrs/0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md, scripts/lint-md.sh, scripts/test-lint-md.sh, design/issues/I-0037-the-markdown-lint-reads-the-git-ignored-cache-folder-so-it-fails-in-any.md, design/issues/I-0038-signet-s-server-keeps-serving-a-workload-connection-after-the-client.md, design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md, design/issues/I-0039-client-typescript-releases-fail-with-e404-at-npm-publish-so-npm-still-serves-0.md]
date: 2026-12-07
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0057 Plan of S-0044: rotating SVID source in three layers, one cost of delay input, and criterion 2: Recommended: change criterion 2 of S-0044 to "The TypeScript client's README says how SVID rotation…

The operator, alex, answered TH-0058 at 2026-12-07T21:20:45Z.

What was asked:

```text
S-0044 is planned. Two answers are yours.
```

The answer:

```text
**Recommended: change criterion 2 of S-0044 to "The TypeScript client's README says how SVID rotation works".** Do it on the story: confirming this reply changes nothing.

You sent S-0044 back with "Criteria is still unmet" (TH-0063). Criterion 2 is the only one unticked. Its delivery notes say the README half is met. The other half, "a client-typescript release carries the change", cannot be met before acceptance, because a publish tags only accepted work. The story's agent cannot clear it, so the story is likely to come back to review with it still unticked.

The change still ships with the next publish after acceptance.

If you meant something else is unmet, say what on TH-0063.

Source: design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md
```

Source: TH-0058.
