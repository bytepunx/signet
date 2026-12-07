---
id: D-0060
title: "npm cannot serve S-0044 yet: add the trusted publisher, then publish: ok, 0.10.2 is published to npm"
kind: answer
sources: [TH-0065, I-0039, S-0047]
topics: [release, client-typescript, node, code, all]
paths: [design/issues/I-0039-client-typescript-releases-fail-with-e404-at-npm-publish-so-npm-still-serves-0.md, design/issues/summary.md, docs/operators/release.md, design/issues/I-0034-a-story-whose-criteria-need-a-publish-can-never-be-accepted-because-publishing.md, ".github/workflows/release-client-typescript.yml"]
date: 2026-12-07
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0060 npm cannot serve S-0044 yet: add the trusted publisher, then publish: ok, 0.10.2 is published to npm

An `E404` at the upload of `@bytepunx/signet-client` was fixed by the operator on npmjs.com, with no change in the repository: the workflow holds no npm token, so only the trusted publisher authenticates the upload.

S-0047's agent asked on TH-0065 for the trusted publisher to be added or checked: owner `bytepunx`, repository `signet`, workflow `release-client-typescript.yml`, no environment. alex answered at 2026-12-07T22:51:02Z:

```text
ok, 0.10.2 is published to npm
```

Run 47910130060 had failed with `E404` on its first attempt and succeeded on its second, on the same tag and workflow. So the publisher was missing or did not match. The operator did not say which. This confirms npm's publisher, which D-0052 left open.

Just after the next publish, of 0.10.3, the version's tarball URL on the registry still answered `404` for a few minutes while `latest` already named it. It downloaded when S-0047's agent checked again.

Sources: TH-0065; I-0039, Remediation; S-0047 narrative, Decisions (`wip/archive/agents/S-0047.md`).
