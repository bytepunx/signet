---
id: T-0289
type: task
nature: remediation
title: Let the Go client's watch start from the revision of a fetch
status: backlog
parent: S-0077
owner: alex
created: 2026-12-09T04:41:40Z
updated: 2026-12-09T04:41:40Z
transitions: []
stream: S-0077
tags: [client-go]
touches: [client-go/restart.go, client-go/restart_test.go, client-go/gen/signet/v1/secrets.pb.go, client-go/README.md, client-go/examples/restart-on-change/main.go, client-go/examples/echo/main.go]
after: [T-0284]
---
# T-0289 Let the Go client's watch start from the revision of a fetch

## Work

Regenerate `client-go/gen/signet/v1/secrets.pb.go` from the schema of T-0284.

Let a caller give `WatchBundle` and `WaitForRestart` the revision of its fetch, without changing a signature a caller already uses: a variadic option, `WithRevision(string)`, after the existing arguments. `watchLoop` starts its remembered revision from it, so the first `CURRENT` signals when it differs; an empty revision behaves as today. Update both examples to pass `bundle.GetRevision()`. In the README, replace the "between your `GetServiceBundle` and the first open of the watch" case with how to hand the revision over, and say that an older signetd returns none, which leaves that change unreported.

Waits for T-0284: the stubs and the rule come from it.

## Done when

- A test seeds the watch with revision A, gets a first `CURRENT` of B, and gets one change signal.
- A test seeds A, gets `CURRENT` of A, and gets none. A watch with no option signals nothing on its first `CURRENT`, as before.
- The existing callers of `WatchBundle` and `WaitForRestart` compile unchanged.
- `flai test` passes on the paths changed.

## Notes
