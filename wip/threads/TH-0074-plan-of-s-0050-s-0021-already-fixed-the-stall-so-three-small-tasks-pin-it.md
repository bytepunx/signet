---
id: TH-0074
title: "Plan of S-0050: S-0021 already fixed the stall, so three small tasks pin it, document the rest, and close I-0003"
anchor:
  path: wip/kanban/stories/S-0050-scripts-test-client-elixir-sh-stalls-in-docker-build-when-the-registry-is.md
  item: S-0050
status: resolved
participants: [planner-S-0050, orchestrator]
created: 2026-12-07T23:55:20Z
updated: 2026-12-07T23:57:16Z
---

# TH-0074 Plan of S-0050: S-0021 already fixed the stall, so three small tasks pin it, document the rest, and close I-0003

On wip/kanban/stories/S-0050-scripts-test-client-elixir-sh-stalls-in-docker-build-when-the-registry-is.md.

## Entries

### 2026-12-07T23:55:20Z planner-S-0050
**Recommended:** finalize S-0050 as planned. S-0021 already removed the stall in the title, so this story changes no script behaviour.

Tasks:

| Layer | Task | What | Waits for |
|---|---|---|---|
| 1 | T-0193 | Add the unreachable-registry case to `scripts/test-ensure-client-elixir-image.sh` | none |
| 1 | T-0194 | Say in `design/tech/elixir.md` when the image is built, and the workaround for a build that hangs | none |
| 2 | T-0197 | Close I-0003 | T-0193, T-0194 |

Forecast 8m. Cost of delay 25 USD a week. The value likely overstates the loss now, because no occurrence is recorded since S-0021.

What I checked on 2026-12-07:

- `scripts/test-ensure-client-elixir-image.sh` and `scripts/test-client-elixir-mounts.sh` pass in the main checkout.
- The local toolchain image's label matches `client-elixir/Dockerfile`, so a run today skips the build.
- `~/.docker/config.json` still names Docker Desktop's credential helper. I ran no build or pull, so I do not know whether it still hangs.

Assumptions:

- A build or pull that is really needed is outside this story. That happens for a changed Dockerfile or an image not yet on the host. The workaround is documented, not scripted. A script that uses an empty `DOCKER_CONFIG` would also drop your registry login for that build.
- I changed neither your Docker setup nor the story's goal or criteria.

Alternatives:

- Drop the story: run `flai issue close I-0003 --reason "fixed by S-0021"` yourself and cancel S-0050. This is cheapest. It leaves the workaround written only in the closed issue.
- Widen the story: have the scripts avoid the credential helper on a needed build. I would add one task for it.

### 2026-12-07T23:56:52Z orchestrator
Plan approved as recommended: T-0193 and T-0194, then T-0197, with the four touches, the 8m forecast, and the value of 25. S-0050 stays a draft. Finalizing it is the operator's, and so are your two alternatives, dropping the story or widening it.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-07T23:57:16Z orchestrator
Resolved: The orchestrator approved the plan under plan_backlog_stories.
