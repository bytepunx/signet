---
id: T-0108
type: task
nature: remediation
title: Name BSR_AUTH_TOKEN wherever the docs say how BSR calls authenticate
status: done
parent: S-0028
owner: alex
created: 2026-11-29T13:33:28Z
updated: 2026-12-06T08:51:23Z
transitions:
  - to: ready
    at: 2026-12-06T08:47:13Z
    by: agent-S-0028
  - to: in-progress
    at: 2026-12-06T08:47:14Z
    by: agent-S-0028
  - to: done
    at: 2026-12-06T08:51:23Z
    by: agent-S-0028
stream: S-0028
tags: [docs]
touches: [proto/README.md, docs/operators/release.md, design/system/release.md]
after: [T-0107]
usage:
  source: log
  seconds: 249
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 5
      output: 646
      cache_read: 403776
      cache_write: 9210
      cost: 0.0837
---
# T-0108 Name BSR_AUTH_TOKEN wherever the docs say how BSR calls authenticate

## Work

Commit `970e598` renamed the secret in some documents and left others behind. This waits for T-0107 because it names the workflows that pass the token.

- `proto/README.md`, "Publishing and versions": both workflows authenticate with the repository secret `BSR_AUTH_TOKEN`, not `BUF_TOKEN`.
- `docs/operators/release.md`, the setup checklist: the row for `BSR_AUTH_TOKEN` lists only three of the workflows that read it. List all that do.
- `design/system/release.md`, "Components": say once that every job that generates stubs from the remote plugins passes the secret `BSR_AUTH_TOKEN` as the environment variable `BUF_TOKEN`, which `scripts/buf-generate.sh` reads. Bump `updated`.
- Keep `BUF_TOKEN` where it names the environment variable: only the secret's name is `BSR_AUTH_TOKEN`.

## Done when

- No document outside `wip/` and `design/digest/` calls the repository secret `BUF_TOKEN`.
- The checklist row and the design name the workflows and jobs that read the secret as the workflows do.

## Notes
