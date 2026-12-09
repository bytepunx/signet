---
id: T-0255
type: task
nature: remediation
title: Close I-0046 with what fixed it
status: backlog
parent: S-0072
owner: alex
created: 2026-12-09T00:40:51Z
updated: 2026-12-09T00:40:51Z
transitions: []
stream: S-0072
tags: [client-elixir]
touches: [design/issues/I-0046-the-elixir-client-fixes-the-svid-at-connect-so-its-channel-stops-working-when.md, design/issues/summary.md]
after: [T-0249]
---
# T-0255 Close I-0046 with what fixed it

## Work

Close the issue with `flai issue close I-0046 --reason`, naming the connection per SVID, the ADR that records it, the refusal of an expired identity, and the test that holds a channel across an expiry.

This task waits for T-0249, which makes the fix the reason names.

## Done when

- I-0046 is closed, its reason says what fixed both halves of it, and `design/issues/summary.md` agrees.

## Notes
