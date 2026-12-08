---
id: I-0013
title: "smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository"
class: blocker
status: closed
count: 1
cost: 30m
first_reported: 2026-11-06T17:38:24Z
last_reported: 2026-11-06T17:38:24Z
updated: 2026-12-08T01:19:38Z
---

# I-0013 smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository

## Description
smoke-images.yml cannot push the signet-echo-* images: the ghcr.io packages belong to the retired signet-clients repository

## Instances

### 2026-11-06T17:38:24Z
Run 42190668838 on main (2026-11-06T08:51Z, after S-0019 was accepted) built all five echo images and every push failed with 'denied: permission_denied: write_package'. The packages ghcr.io/bytepunx/signet-echo-{go,python,typescript,rust,csharp} were created by signet-clients' workflows, so bytepunx/signet's GITHUB_TOKEN has no write access. Fix: in each package's settings on ghcr.io, under Manage Actions access, add the repository bytepunx/signet with the Write role, then re-run the workflow. There is no REST endpoint for this setting, so it is done in the browser once per package.

## Impact
Every push to main that changes a client fails the smoke-images workflow until the five packages grant this repository write access; the harness keeps pulling stale images meanwhile.

- time_lost_per_cycle: 30m

## Remediation

Story S-0051 remediates this issue, created from it at 2026-12-07T23:52:33Z.
Closed 2026-12-08T01:19:38Z: Fixed outside the repository: run 42190668838 failed on its first attempt with `denied: permission_denied: write_package` for all five images, and its third attempt on 2026-11-09 pushed all five at the same commit. Every image has pushed from `main` since: Go in run 47709500828, Python, Rust, and C# in run 47910130416, TypeScript in run 47939190391. S-0051 added the push access step to `docs/operators/smoke-tests.md`.
