---
id: T-0146
type: task
nature: remediation
title: Make set-release-secrets.sh set store each secret's value, not a hyphen, with a test
status: done
parent: S-0040
owner: alex
created: 2026-12-06T22:39:30Z
updated: 2026-12-06T23:22:31Z
transitions:
  - to: ready
    at: 2026-12-06T23:21:23Z
    by: agent-S-0040
  - to: in-progress
    at: 2026-12-06T23:21:23Z
    by: agent-S-0040
  - to: done
    at: 2026-12-06T23:22:31Z
    by: agent-S-0040
stream: S-0040
tags: [release, scripts]
touches: [scripts/set-release-secrets.sh, scripts/test-set-release-secrets.sh, scripts/README.md]
after: [T-0142]
usage:
  source: log
  seconds: 68
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 17
      output: 5000
      cache_read: 1180951
      cache_write: 27129
      cost: 0.2724
---
# T-0146 Make set-release-secrets.sh set store each secret's value, not a hyphen, with a test

## Work

Second layer: waits for T-0142, which writes `scripts/test-set-release-secrets.sh` and its fake `gh`, and changes the same script.

- In `scripts/set-release-secrets.sh`, drop `--body -` from the `gh secret set` call and keep piping the value in. gh reads standard input only when `--body` is not given, so `--body -` stores the one character `-`.
- Keep the value out of arguments and output, as the script's header says.
- Add `set` cases to `scripts/test-set-release-secrets.sh`. The fake `gh` takes the value as gh does: the `--body` argument when given, else standard input. Cases: each variable set to a distinct dummy value is stored as that value; an empty variable is skipped and nothing is stored for it; no value appears in the fake's recorded arguments or in the script's output.
- The test sets or unsets every managed name itself, so that a real value in the caller's environment is never read.
- Say in the test's row of `scripts/README.md` that it covers `set` too.
- Never run `set` against `bytepunx/signet` or any real repository: a repository secret overrides the organization secret of the same name, and setting them is the operator's.

## Done when

- [ ] The test shows `set` storing each variable's value, and that case fails against the script as it was before the change
- [ ] The test shows an empty variable skipped, and no value in any argument or in the output
- [ ] `scripts/test-set-release-secrets.sh` and `scripts/test-workflow-secrets.sh` pass
- [ ] The test's row of `scripts/README.md` names `set`

## Notes

Added after the operator agreed on TH-0046.
