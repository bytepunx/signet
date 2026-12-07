---
id: T-0168
type: task
nature: improvement
title: Document how SVID rotation works in the TypeScript client, and record the grpc-js API it rests on
status: backlog
parent: S-0044
owner: alex
created: 2026-12-07T04:44:16Z
updated: 2026-12-07T04:44:16Z
transitions: []
stream: S-0044
tags: [client-typescript]
touches: [client-typescript/README.md, client-typescript/examples/gitops-workload/main.ts, design/tech/grpc-typescript.md, design/tech/README.md]
after: [T-0167]
---
# T-0168 Document how SVID rotation works in the TypeScript client, and record the grpc-js API it rests on

## Work

It waits for T-0167, which settles the names and behaviour to describe.

- In `client-typescript/README.md`, replace the status paragraph's gap, and in "The SPIFFE gap" the claims that nothing rotates, with how rotation works: the stream, when a new SVID takes effect (the next handshake), what happens while the Workload API is unreachable, and that `close()` stops the source.
- Say that `workloadChannelCredentials` still fetches once, and what to call instead for a long-lived client.
- Update the README's testing section for the new tests.
- Correct the comment in `examples/gitops-workload/main.ts` on how `dialWorkloadGitOps` builds its credentials.
- Add `design/tech/grpc-typescript.md` for `@grpc/grpc-js` and its experimental certificate provider API, and list it in `design/tech/README.md`.

## Done when

- No text in `client-typescript/` outside `CHANGELOG.md` says the client does not rotate the SVID of a dialed channel.
- `scripts/test-client-typescript.sh` and the markdown lint pass.

## Notes
