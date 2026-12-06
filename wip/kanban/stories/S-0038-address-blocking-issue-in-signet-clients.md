---
id: S-0038
type: story
nature: remediation
title: Address blocking issue in signet clients
status: backlog
owner: alex
created: 2026-12-06T08:53:51Z
updated: 2026-12-06T08:53:51Z
transitions: []
tags: []
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
---
# S-0038 Address blocking issue in signet clients

## Goal

signet_client::acquire_lock (0.6.0, and the same on signet's main in client-rust/src/restart.rs) awaits the AcquireRestartLock call, which waits for the response headers, before it sends its first request on the stream. Signet's handler (server/internal/api/locks.go) begins with stream.Recv() and sends nothing before that request arrives. So each side waits for the other, forever. The Node services use a different client and are not affected. Portcullis never restarted under the lock; its earlier restarts were deploy rollouts.

## Acceptance criteria
- [ ] The blocking/deadlock issue no longer exists in any of the client implementations

## Tasks

## Notes
