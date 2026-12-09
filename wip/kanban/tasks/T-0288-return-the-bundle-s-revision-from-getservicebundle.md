---
id: T-0288
type: task
nature: remediation
title: Return the bundle's revision from GetServiceBundle
status: backlog
parent: S-0077
owner: alex
created: 2026-12-09T04:41:34Z
updated: 2026-12-09T04:41:34Z
transitions: []
stream: S-0077
tags: [server]
touches: [server/gen/signet/v1/secrets.pb.go, server/internal/api/secrets.go, server/internal/api/revision.go, server/internal/api/revision_test.go, server/internal/api/secrets_test.go]
after: [T-0284]
---
# T-0288 Return the bundle's revision from GetServiceBundle

## Work

Regenerate `server/gen/signet/v1/secrets.pb.go` from the schema of T-0284.

In `GetServiceBundle`, set `Revision` from `revisionOf` over the config document and the secret rows the call already read, passing nil for a config that is not found. Do not read the rows again: the revision must describe what the bundle holds, so a change made after the read differs from it. A failure of `revisionOf` leaves the revision empty and logs a warning; the fetch still succeeds. Add no audit entry and decrypt nothing more than the fetch does.

Waits for T-0284: the field and its rule come from it.

## Done when

- A test fetches a bundle, opens a watch with no change between, and gets the same revision in the fetch and in the first `CURRENT`.
- A test changes a secret, then a config, then deletes and writes a secret again, between the fetch and the watch, and gets a different revision each time.
- A test fetches a service with no config and no secrets, and its revision equals the watch's.
- `flai test` passes on the paths changed.

## Notes
