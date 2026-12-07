---
id: I-0028
title: integration-client-elixir.sh and publish-client-elixir.sh fail at stub generation, because they mount only client-elixir and buf.gen.yaml reads ../proto/proto
class: defect
status: closed
count: 1
cost: 10m
first_reported: 2026-12-06T22:58:27Z
last_reported: 2026-12-06T22:58:27Z
updated: 2026-12-07T01:48:37Z
---

# I-0028 integration-client-elixir.sh and publish-client-elixir.sh fail at stub generation, because they mount only client-elixir and buf.gen.yaml reads ../proto/proto

## Description
integration-client-elixir.sh and publish-client-elixir.sh fail at stub generation, because they mount only client-elixir and buf.gen.yaml reads ../proto/proto

## Instances

### 2026-12-06T22:58:27Z
Story: S-0034.
Seen on 2026-12-06 while checking the Elixir run lock. Both `scripts/integration-client-elixir.sh` and `scripts/publish-client-elixir.sh --dry-run client-elixir/v0.0.0` exit 1 at "generating stubs" with `Failure: stat ../proto/proto: no such file or directory`. Both mount `client-elixir/` at `/app`. S-0020 (commit "Elixir client generates lib/gen from ../proto/proto; test script mounts the repository") moved the input out of that folder and changed the mount only in `test-client-elixir.sh`. The next `client-elixir/v*` tag would fail in `release-client-elixir.yml` at the publish step, and `make integration` fails. Likely fix: mount the repository root at `/repo` and work in `/repo/client-elixir`, as the test script does.

## Remediation
Closed 2026-12-07T01:48:37Z: Fixed by S-0042: publish-client-elixir.sh and integration-client-elixir.sh mount the repository root, as test-client-elixir.sh does. scripts/test-client-elixir-mounts.sh holds it, and both scripts ran to success here.
