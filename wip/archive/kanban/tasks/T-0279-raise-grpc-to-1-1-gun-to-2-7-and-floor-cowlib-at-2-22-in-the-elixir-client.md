---
id: T-0279
type: task
nature: remediation
title: Raise grpc to 1.1, gun to 2.7, and floor cowlib at 2.22 in the Elixir client
status: done
parent: S-0076
owner: alex
created: 2026-12-09T04:41:16Z
updated: 2026-12-09T05:18:10Z
transitions:
  - to: ready
    at: 2026-12-09T05:16:39Z
    by: agent-S-0076
  - to: in-progress
    at: 2026-12-09T05:16:39Z
    by: agent-S-0076
  - to: done
    at: 2026-12-09T05:18:10Z
    by: agent-S-0076
stream: S-0076
tags: [client-elixir]
touches: [client-elixir/mix.exs, client-elixir/mix.lock]
usage:
  source: log
  seconds: 91
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 4
      output: 899
      cache_read: 317379
      cache_write: 5689
      cost: 0.0635
---
# T-0279 Raise grpc to 1.1, gun to 2.7, and floor cowlib at 2.22 in the Elixir client

## Work

EEF-CVE-2026-121808 is fixed in `grpc_core` 1.1.0, and `grpc` 1.1.0 is the release that requires it (`grpc_core ~> 1.1.0`, with `gun ~> 2.7.0` optional). EEF-CVE-2026-113431 is fixed in `cowlib` 2.22.0, and `gun` 2.7.0 accepts `cowlib >= 2.21.0 and < 3.0.0`. In `client-elixir/mix.exs` change `{:grpc, "~> 1.0.5"}` to `~> 1.1.0` and `{:gun, "~> 2.4.0"}` to `~> 2.7.0`, and fix the comments on both. Add `{:cowlib, ">= 2.22.0"}` with a comment saying the floor is there for the advisories, so a later `mix deps.update` can never resolve below it. This floor is the regression guard: the advisory data changes daily and needs the network, so no ExUnit test of it would be stable. Run `scripts/test-client-elixir.sh mix deps.update grpc grpc_core gun cowlib` to rewrite `client-elixir/mix.lock`, then `scripts/test-client-elixir.sh mix do compile --warnings-as-errors`, and `scripts/test-client-elixir.sh mix hex.audit`. If `mix deps.update` resolves cowlib below 2.22, or grpc 1.1 and gun 2.7 cannot resolve together, stop and say so in the task's Notes.

## Done when

- `mix.exs` requires `grpc ~> 1.1.0`, `gun ~> 2.7.0`, and `cowlib >= 2.22.0`.
- `mix.lock` holds `grpc_core` 1.1.0 or later and `cowlib` 2.22.0 or later.
- The project compiles with warnings as errors.
- `mix hex.audit` reports neither EEF-CVE-2026-121808 nor EEF-CVE-2026-113431, and its output is pasted in the task's Notes.

## Notes

Resolved: grpc 1.1.0, grpc_core 1.1.0, gun 2.7.0, cowlib 2.23.0 (telemetry 1.4.3). `mix compile --warnings-as-errors` exit 0.
`mix hex.audit` output: `No retired or security advisory packages found`.
