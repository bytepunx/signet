---
id: I-0032
title: Every client release but Go failed to publish, because no check ran a client's publish path before its tag
class: defect
status: closed
count: 1
first_reported: 2026-12-07T01:48:29Z
last_reported: 2026-12-07T01:48:29Z
updated: 2026-12-07T01:48:37Z
---

# I-0032 Every client release but Go failed to publish, because no check ran a client's publish path before its tag

## Description
Every client release but Go failed to publish, because no check ran a client's publish path before its tag

## Instances

### 2026-12-07T01:48:29Z
Story: S-0042.
The release push of 2026-12-07T00:05Z failed for five clients, as the push of 2026-11-06 had. No version of any of them from this repository reached a registry.

- `client-rust` (run 47720037877): `scripts/test-client-rust.sh` mounted the target volume at `client-rust/target`, leaving it root-owned, so `cargo publish` got `Permission denied`.
- `client-python` (run 47720034733): hatchling left the gitignored stubs out of the sdist and wheel. The workflow's own check was wrong too: it grepped a listing for a leading space that is never there.
- `client-elixir` (run 47720034464): `scripts/publish-client-elixir.sh` mounted `client-elixir/` alone, so `../proto/proto` was missing (I-0028). Behind that, a published package would have reported `0.0.0-dev` to every project depending on it.
- `client-typescript` (run 47720038296): the workflow published with npm 10.9.9, which cannot use trusted publishing, so npm answered `E404`.
- `client-csharp` (run 47720030605): the secret `NUGET_USER` does not exist.

The release runbook also said to fix `main` and re-run the failed run, which uses the tagged commit's files and so never gets the fix.

## Remediation
Closed 2026-12-07T01:48:37Z: S-0042 fixed what the repository can fix. Rust: the test script builds into a volume outside the mounted folder. Python: pyproject.toml names the stubs as build artifacts, and check-client-python-dist.sh replaces the broken grep. Elixir: the publish script mounts the repository, and mix.exs reads a fetched package version from hex_metadata.config. TypeScript: the workflow installs npm 11.21.3. C#: the workflow names the missing NUGET_USER at its first step; setting it, and confirming the trusted publishers, are the operator on TH-0054. The test scripts now exercise each packaging path before a tag, and the runbook says a re-run never picks up a fix. No publish has been run since: the next release is the proof.
