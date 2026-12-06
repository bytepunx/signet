---
id: T-0143
type: task
nature: remediation
title: Confirm check against bytepunx/signet and close I-0019
status: done
parent: S-0040
owner: alex
created: 2026-12-06T21:38:59Z
updated: 2026-12-06T23:22:50Z
transitions:
  - to: ready
    at: 2026-12-06T23:22:34Z
    by: agent-S-0040
  - to: in-progress
    at: 2026-12-06T23:22:34Z
    by: agent-S-0040
  - to: done
    at: 2026-12-06T23:22:50Z
    by: agent-S-0040
stream: S-0040
tags: [release]
touches: [design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md, design/issues/summary.md]
after: [T-0142, T-0146]
usage:
  source: log
  seconds: 16
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 7
      output: 1967
      cache_read: 464651
      cache_write: 10674
      cost: 0.1072
---
# T-0143 Confirm check against bytepunx/signet and close I-0019

## Work

Third layer: waits for T-0142 and T-0146, because it runs the script both change and closes the issue on what that run shows.

- Run `scripts/set-release-secrets.sh check` from the story's worktree against `bytepunx/signet`. It only reads secret names. Record its lines in this task's Notes. Never run `set`.
- Compare them with `gh api repos/bytepunx/signet/actions/organization-secrets`. A name in neither list, as `NUGET_USER` was on 2026-12-06, is a true `missing`: leave it to the operator and set nothing.
- Close the issue with `flai issue close I-0019 --reason`, saying what fixed it.

## Done when

- [x] The Notes hold the output of `check`, and no name shared from the organization is reported `missing`
- [x] I-0019 is closed, with a reason naming the fix

## Notes

`scripts/set-release-secrets.sh check` at 80d245d, against `bytepunx/signet` on 2026-12-06, exit 1:

```text
checking secrets of bytepunx/signet
present  BSR_AUTH_TOKEN (organization)
present  DOCKERHUB_USERNAME (organization)
present  DOCKERHUB_TOKEN (organization)
present  CARGO_REGISTRY_TOKEN (organization)
missing  NUGET_USER
present  HEX_API_KEY (organization)
```

The organization endpoint lists those five names, with `BUF_TOKEN` and `RELEASE_PLEASE_TOKEN`. The repository lists none of its own. `NUGET_USER` is truly missing: setting it is the operator's. `set` was not run.
