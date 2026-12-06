---
id: T-0128
type: task
nature: remediation
title: Make scripts/buf-generate.sh serve unchanged inputs from a cache and retry the BSR rate limit
status: done
parent: S-0023
owner: alex
created: 2026-12-06T08:31:17Z
updated: 2026-12-06T22:19:52Z
transitions:
  - to: ready
    at: 2026-12-06T22:17:24Z
    by: agent-S-0023
  - to: in-progress
    at: 2026-12-06T22:17:24Z
    by: agent-S-0023
  - to: done
    at: 2026-12-06T22:19:51Z
    by: agent-S-0023
stream: S-0023
tags: [ci]
touches: [scripts/buf-generate.sh, scripts/test.sh, scripts/test-buf-generate.sh]
after: [T-0125]
usage:
  source: log
  seconds: 147
  estimated: true
  priced_by: estimate
  models:
    - model: claude-sonnet-5-5
      input: 24
      output: 144
      cache_read: 1819142
      cache_write: 37217
      cost: 0.6803
---
# T-0128 Make scripts/buf-generate.sh serve unchanged inputs from a cache and retry the BSR rate limit

## Work

This is the fix. It waits for T-0125, whose test it must make pass.

- Cache. Key each run by a SHA-256 over the buf image tag, the arguments after the component, the component's template (`buf.gen.yaml`, or the file `--template` names), and the name and content of every file under `proto/proto/`. The cache lives in `signet-buf-generate/` inside `git rev-parse --git-common-dir`, so every worktree of the repository shares it, nothing is tracked, and nothing is written outside the repository. On a hit, copy the cached output into the component and run no `docker`. On a miss, generate, and store the output only when `buf generate` exits 0. Generate into a scratch folder under `.cache/buf` with buf's `--output` and copy the result into the component, so that the cache holds exactly what one run wrote; choose another way if `--output` does not hold for a template's relative `out`, and say so in the task's Notes.
- Retry. When `buf generate` fails and its output holds `resource_exhausted`, run it again, up to `BUF_GENERATE_ATTEMPTS` times (default 3), waiting `BUF_GENERATE_RETRY_WAIT` seconds before the next (default 20, doubling). Any other failure ends the script at once with buf's exit code. Pass buf's output through as it is today.
- Hint. After the last attempt fails on the rate limit, say that BSR calls were anonymous when `BUF_TOKEN` is unset, and that the token is the repository secret `BSR_AUTH_TOKEN`, set as `BUF_TOKEN` in the environment of the process that runs the script; do not print a value.
- `BUF_GENERATE_NO_CACHE=1` skips the cache, read and write.
- Keep the header comment true, with the new variables. Keep passing `BUF_TOKEN` through when set.
- Make `scripts/test.sh` run `scripts/test-buf-generate.sh` first in its list, in the style of the other script tests there, so that its failure is named.

## Done when

- `scripts/test-buf-generate.sh` passes, every case.
- `scripts/test.sh` runs it and names it when it fails.
- Run twice in a row on a clean worktree with `BUF_TOKEN` unset, `scripts/buf-generate.sh server` reaches the BSR at most once: the second run says it used the cache. Record both runs in the task's Notes. If the BSR rate limits the first, say so, and show the second after a run that passed.

## Notes

`--output` holds for the templates' relative `out`, so the plan's way stands.

Runs of `env -u BUF_TOKEN scripts/buf-generate.sh server` on 2026-12-06, both exit 0, with no change under `server/gen`:

- First: `buf-generate.sh: buf generate in server (bufbuild/buf:1.71.0)`. The BSR did not rate limit it.
- Second: `buf-generate.sh: server: inputs unchanged, used the cached output (no BSR call)`.

For `client-python` and `client-rust`, a cache miss, a cache hit, and a `BUF_GENERATE_NO_CACHE=1` run gave identical files.

The cache is narrower than the Work above says, as the narrative's Decisions record. A template with an `out` outside the component is not cached either, because its output would be lost with the scratch folder.
