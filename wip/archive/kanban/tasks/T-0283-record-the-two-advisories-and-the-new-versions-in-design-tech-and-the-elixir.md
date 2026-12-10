---
id: T-0283
type: task
nature: improvement
title: Record the two advisories and the new versions in design/tech and the Elixir client's README
status: cancelled
parent: S-0078
owner: alex
created: 2026-12-09T04:41:23Z
updated: 2026-12-09T09:27:50Z
transitions:
  - to: cancelled
    at: 2026-12-09T09:27:50Z
    by: alex
stream: S-0078
tags: [client-elixir]
touches: [design/tech/grpc-elixir.md, design/tech/README.md, client-elixir/README.md]
after: [T-0280]
---
# T-0283 Record the two advisories and the new versions in design/tech and the Elixir client's README

## Work

State in the documents what T-0280 found. It waits for T-0280 because the versions and the reachability verdicts are its output.

- `design/tech/grpc-elixir.md`: set the Version row to the locked releases, bump `updated`, and recheck each row of "What the workload channel relies on" against the lock T-0280 left, noting the date. Rewrite "Known advisory" as a table of advisories: CVE-2026-43966, CVE-2026-113431, and CVE-2026-121808, each with its package, what it is, the release that fixes it or "no fix as of <date>", and, for one with none, why its path is not reachable from this client.
- `design/tech/README.md`: update the version column of the grpc and gun row.
- `client-elixir/README.md`: update the Dependencies table's versions if T-0280 changed a constraint, and the paragraph that names only CVE-2026-43966, so that it points at the table in `design/tech/grpc-elixir.md` instead of repeating it.

Write plainly, and do not copy the table into the README.

## Done when

- `design/tech/grpc-elixir.md` names all three advisories with their status, and its versions match `client-elixir/mix.lock`.
- The README's advisory paragraph links to it and states nothing the design document contradicts.
- `flai test` on the three paths and `flai check --strict` pass.

## Notes
- 2026-12-09T09:27:50Z: moved to cancelled: S-0078 cancelled: duplicate work of S-0076
