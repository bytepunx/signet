---
id: D-0049
title: "`gh secret set --body -` stores a literal hyphen: pass the value on standard input with no `--body`"
kind: cause
sources: [S-0040, TH-0046]
topics: [release, github, scripts]
paths: [scripts/set-release-secrets.sh, scripts/test-set-release-secrets.sh]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: []
---

# D-0049 `gh secret set --body -` stores a literal hyphen: pass the value on standard input with no `--body`

`scripts/set-release-secrets.sh set` passed `--body -` to `gh secret set`. gh 2.86.0 takes that literally, so each secret would have held the one character `-`. gh reads standard input only when `--body` is not given.

The planner of S-0040 found it and confirmed it with `--no-store` on a dummy value (TH-0046). The operator agreed to fix it in S-0040. A repository secret overrides the organization secret of the same name, so a faulty run would have broken the shared ones.

S-0040 dropped the flag and tested `set` only against a fake `gh`:

> `set` is never run against a real repository in this story; only against a fake gh (TH-0046).

Sources: S-0040 (`wip/archive/agents/S-0040.md`, Decisions), TH-0046.
