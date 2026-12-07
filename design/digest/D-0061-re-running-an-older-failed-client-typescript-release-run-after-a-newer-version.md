---
id: D-0061
title: Re-running an older, failed client-typescript release run after a newer version is published moves npm's latest tag back to the older version
kind: cause
sources: [TH-0065, S-0047]
topics: [release, ci, client-typescript, node]
paths: [".github/workflows/release-client-typescript.yml", docs/operators/release.md, design/system/release.md]
date: 2026-12-07
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0061 Re-running an older, failed client-typescript release run after a newer version is published moves npm's latest tag back to the older version

`release-client-typescript.yml` publishes every version that has no pre-release suffix with `--tag latest`, whatever npm already serves. A re-run uses the workflow of its tagged commit.

S-0047's agent warned the operator of this on TH-0065, when the 0.10.0 and 0.10.1 runs had failed and a newer version was published:

> Do not re-run the 0.10.0 or 0.10.1 release runs. They publish under `latest` and would point it back at an older version.

No such run was re-run, so this is read from the workflow, not observed. `docs/operators/release.md` says to re-run a failed run once a registry setting is corrected, and does not give this exception.

Sources: TH-0065; S-0047 (`wip/archive/agents/S-0047.md`).
