---
id: T-0130
type: task
nature: improvement
title: Document the stub cache, the retry, and BUF_TOKEN for local and close-out runs
status: done
parent: S-0023
owner: alex
created: 2026-12-06T08:31:22Z
updated: 2026-12-06T22:25:59Z
transitions:
  - to: ready
    at: 2026-12-06T22:25:10Z
    by: agent-S-0023
  - to: in-progress
    at: 2026-12-06T22:25:10Z
    by: agent-S-0023
  - to: done
    at: 2026-12-06T22:25:59Z
    by: agent-S-0023
stream: S-0023
tags: [docs]
touches: [scripts/README.md, docs/contributors/index.md, design/tech/buf.md, scripts/buf-generate.sh]
after: [T-0128]
usage:
  source: log
  seconds: 49
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 13
      output: 4966
      cache_read: 946374
      cache_write: 20560
      cost: 0.221
---
# T-0130 Document the stub cache, the retry, and BUF_TOKEN for local and close-out runs

## Work

It waits for T-0128, whose behaviour it describes. Write what the script does, as it does it.

- `scripts/README.md`: update the `buf-generate.sh` row (cache, retry, the three variables) and add the row of `test-buf-generate.sh`.
- `docs/contributors/index.md`: under Schema changes, say that stub generation calls the BSR for the remote plugins, that an unchanged schema, template, and arguments are served from the shared cache, that `BUF_TOKEN` (the repository secret `BSR_AUTH_TOKEN`) lifts the anonymous rate limit and belongs in the environment of whatever runs the tests, `flai serve` included, and what to do on `resource_exhausted`: wait and run again, or set the token. Never write a token value.
- `design/tech/buf.md`: note that the remote plugins run on the BSR, so generation needs it unless the cache holds the result, and bump `updated`.
- Keep the wording about `BSR_AUTH_TOKEN` and `BUF_TOKEN` consistent with the operator documents T-0108 of S-0028 writes; do not edit `docs/operators/release.md` or `design/system/release.md` here.

## Done when

- The three documents describe the cache, the retry, the variables, and the token as T-0128 built them, and the markdown lint passes.

## Notes
