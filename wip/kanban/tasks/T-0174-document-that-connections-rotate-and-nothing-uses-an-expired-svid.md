---
id: T-0174
type: task
nature: improvement
title: Document that connections rotate and nothing uses an expired SVID
status: backlog
parent: S-0044
owner: alex
created: 2026-12-07T20:00:04Z
updated: 2026-12-07T20:00:04Z
transitions: []
stream: S-0044
tags: [client-typescript]
touches: [client-typescript/README.md, client-typescript/examples/gitops-workload/main.ts, design/tech/grpc-typescript.md, design/tech/README.md]
after: [T-0173]
---
# T-0174 Document that connections rotate and nothing uses an expired SVID

## Work

It waits for the code task, which settles the behaviour to describe.

- Rewrite the rotation section of `client-typescript/README.md`: connections move to each new SVID, nothing uses an expired one, and what a long-lived stream or lock sees.
- Say which functions were removed and what replaces each.
- Correct `design/tech/grpc-typescript.md` and the technology index.

## Done when

- No text says an open connection keeps working on an expired SVID, or names a removed function as current.
- `scripts/test-client-typescript.sh` passes and the files pass the markdown lint.

## Notes
