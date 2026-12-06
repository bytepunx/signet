---
id: T-0143
type: task
nature: remediation
title: Confirm check against bytepunx/signet and close I-0019
status: backlog
parent: S-0040
owner: alex
created: 2026-12-06T21:38:59Z
updated: 2026-12-06T22:39:38Z
transitions: []
stream: S-0040
tags: [release]
touches: [design/issues/I-0019-scripts-set-release-secrets-sh-check-reports-organization-secrets-as-missing.md, design/issues/summary.md]
after: [T-0142, T-0146]
---
# T-0143 Confirm check against bytepunx/signet and close I-0019

## Work

Third layer: waits for T-0142 and T-0146, because it runs the script both change and closes the issue on what that run shows.

- Run `scripts/set-release-secrets.sh check` from the story's worktree against `bytepunx/signet`. It only reads secret names. Record its lines in this task's Notes. Never run `set`.
- Compare them with `gh api repos/bytepunx/signet/actions/organization-secrets`. A name in neither list, as `NUGET_USER` was on 2026-12-06, is a true `missing`: leave it to the operator and set nothing.
- Close the issue with `flai issue close I-0019 --reason`, saying what fixed it.

## Done when

- [ ] The Notes hold the output of `check`, and no name shared from the organization is reported `missing`
- [ ] I-0019 is closed, with a reason naming the fix

## Notes
