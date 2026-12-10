---
id: T-0287
type: task
nature: improvement
title: Close I-0054 with what fixed it
status: cancelled
parent: S-0078
owner: alex
created: 2026-12-09T04:41:30Z
updated: 2026-12-09T09:27:50Z
transitions:
  - to: cancelled
    at: 2026-12-09T09:27:50Z
    by: alex
stream: S-0078
tags: [client-elixir]
touches: [design/issues/I-0054-the-elixir-client-s-pinned-cowlib-and-grpc-core-carry-two-high-advisories-that.md, design/issues/summary.md]
after: [T-0283]
---
# T-0287 Close I-0054 with what fixed it

## Work

Close the issue once the lock and the documents say what T-0280 and T-0283 settled. It waits for T-0283 so that the reason it gives is what the documents say.

- Run `flai issue close I-0054 --reason "<text>"`. The reason names the locked releases, the advisories each fixes, and, for an advisory with no fix, the design document's section that says why its path is unreachable.
- Tick criterion 1 of the story only after T-0280 shows `mix hex.audit` clean or each remaining advisory recorded; the story's agent does it with `flai criteria tick`.

## Done when

- I-0054 is closed with a reason that names the releases.
- `design/issues/summary.md` no longer lists I-0054 as open.
- `flai check --strict` passes.

## Notes
- 2026-12-09T09:27:50Z: moved to cancelled: S-0078 cancelled: duplicate work of S-0076
