---
id: I-0039
title: client-typescript releases fail with E404 at npm publish, so npm still serves 0.9.0
class: blocker
status: closed
count: 1
first_reported: 2026-12-07T21:09:12Z
last_reported: 2026-12-07T21:09:12Z
updated: 2026-12-07T22:51:49Z
---

# I-0039 client-typescript releases fail with E404 at npm publish, so npm still serves 0.9.0

## Description
client-typescript releases fail with E404 at npm publish, so npm still serves 0.9.0

## Instances

### 2026-12-07T21:09:12Z
Story: S-0044.
The release runs for `client-typescript` 0.10.0, 0.10.1, and 0.10.2 all failed. In run 47910130060 (0.10.2, 2026-12-07) every step passed up to the publish: npm 11.21.3 signed the provenance, then the upload was answered `E404`. The npm registry lists 0.9.0 as latest. The Python, Rust, C#, and Elixir releases of the same publish succeeded. `docs/operators/release.md` says a missing trusted publisher fails this way, and TH-0054 left npm's unconfirmed. The fix is the operator's, on npmjs.com: register repository `bytepunx/signet`, workflow `release-client-typescript.yml`, no environment, on `@bytepunx/signet-client`. Then re-run run 47910130060. Until then no `client-typescript` change reaches users.

## Remediation
Closed 2026-12-07T22:51:49Z: Fixed by the operator on npmjs.com, not in the repository (TH-0065). The workflow holds no npm token, so the upload authenticates only by trusted publishing. Run 47910130060 failed with `E404` on its first attempt and succeeded on its second, on the same tag and workflow, and npm then served 0.10.2, published by `GitHub Actions <npm-oidc-no-reply@github.com>`. So the trusted publisher on `@bytepunx/signet-client` for `bytepunx/signet` and `release-client-typescript.yml` was missing or did not match; the operator did not say which. `docs/operators/release.md` already gives this cause.
