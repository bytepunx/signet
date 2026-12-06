---
id: T-0109
type: task
nature: remediation
title: Check the BSR secret is set and close I-0006
status: done
parent: S-0028
owner: alex
created: 2026-11-29T13:33:32Z
updated: 2026-12-06T08:51:51Z
transitions:
  - to: ready
    at: 2026-12-06T08:51:25Z
    by: agent-S-0028
  - to: in-progress
    at: 2026-12-06T08:51:25Z
    by: agent-S-0028
  - to: done
    at: 2026-12-06T08:51:51Z
    by: agent-S-0028
stream: S-0028
tags: [ci]
touches: [design/issues/I-0006-ci-yml-passes-secrets-buf-token-but-the-secret-set-on-signet-is-bsr-auth-token.md, design/issues/summary.md]
after: [T-0106, T-0107, T-0108]
usage:
  source: log
  seconds: 26
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 12
      output: 1377
      cache_read: 860096
      cache_write: 19618
      cost: 0.1783
---
# T-0109 Check the BSR secret is set and close I-0006

## Work

Criterion 2, once the fix and its test are in. It waits for T-0106, T-0107, and T-0108 because the closing reason names what they did.

- Run `scripts/set-release-secrets.sh check` and record in this task's Notes whether `BSR_AUTH_TOKEN` is present. It reads secret names only, never values. Where `gh` is not logged in or the call is refused, say so in Notes and ask the operator on the story: do not report it as checked.
- Close the issue with `flai issue close I-0006 --reason`, naming commit `970e598`, which renamed the secret in the workflows, and the test and fixes of this story.

## Done when

- Notes say what the secret check printed for `BSR_AUTH_TOKEN`, or why it could not run and what the operator answered.
- I-0006 is closed with the reason, and `design/issues/summary.md` agrees.

## Notes

`scripts/set-release-secrets.sh check` printed `missing` for all six names, `BSR_AUTH_TOKEN` among them, because it lists only the repository's own secrets (`gh secret list --repo`). The secret is an organization secret shared with this repository. `gh api repos/bytepunx/signet/actions/organization-secrets` (names only) lists `BSR_AUTH_TOKEN`, so it is set and reaches `bytepunx/signet`. It also lists `BUF_TOKEN` (old, no workflow reads it), `CARGO_REGISTRY_TOKEN`, `DOCKERHUB_TOKEN`, `DOCKERHUB_USERNAME`, and `HEX_API_KEY`; `NUGET_USER` is in neither list. The script's check misreports that: recorded as an issue, not fixed here.
