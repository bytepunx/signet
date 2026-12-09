---
id: T-0285
type: task
nature: remediation
title: Record the upgraded versions and the settled advisories in design/tech and the Elixir README
status: done
parent: S-0076
owner: alex
created: 2026-12-09T04:41:26Z
updated: 2026-12-09T05:29:33Z
transitions:
  - to: ready
    at: 2026-12-09T05:28:08Z
    by: agent-S-0076
  - to: in-progress
    at: 2026-12-09T05:28:08Z
    by: agent-S-0076
  - to: done
    at: 2026-12-09T05:29:33Z
    by: agent-S-0076
stream: S-0076
tags: [client-elixir, docs]
touches: [design/tech/grpc-elixir.md, client-elixir/README.md, design/tech/README.md]
after: [T-0279, T-0282]
usage:
  source: log
  seconds: 85
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 15
      output: 3199
      cache_read: 1129781
      cache_write: 20250
      cost: 0.226
---
# T-0285 Record the upgraded versions and the settled advisories in design/tech and the Elixir README

## Work

Waits for T-0279, which fixes the resolved versions, and for T-0282, whose Notes hold the verdict on each row of the reliance table in `design/tech/grpc-elixir.md`. Run `scripts/test-client-elixir.sh mix hex.audit` and write what it reports. In `design/tech/grpc-elixir.md` set the version table to the locked `grpc`, `grpc_core`, `gun`, and `cowlib`, bump `updated`, and change any reliance row T-0282 found changed. Rewrite `## Known advisory` to say which of EEF-CVE-2026-43966, EEF-CVE-2026-121808, and EEF-CVE-2026-113431 the new `cowlib` and `grpc_core` fix and which remain, and keep the reachability argument for any that remain. Record that `mix.exs` floors `cowlib` at 2.22 and why. Update the text that names `gun ~> 2.4.0`. In `client-elixir/README.md` update the Dependencies table and the advisory paragraph after it, which names `gun ~> 2.4.0`, to the same facts.

## Done when

- `design/tech/grpc-elixir.md` and `client-elixir/README.md` name the locked versions and make no claim `mix hex.audit` contradicts.
- Neither document still names `gun ~> 2.4.0` or `grpc 1.0.5` unless it says what changed.
- `flai check --strict` and the markdown lint pass.

## Notes

Ran `mix hex.audit` after T-0282: `No retired or security advisory packages found`. Verdicts from T-0282 copied into the reliance table (rows 7 and 9 changed). Added a short section on what the move changed.
