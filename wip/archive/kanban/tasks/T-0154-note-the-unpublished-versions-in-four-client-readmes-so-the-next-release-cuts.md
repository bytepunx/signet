---
id: T-0154
type: task
nature: remediation
title: Note the unpublished versions in four client READMEs, so the next release cuts new ones
status: cancelled
parent: S-0042
owner: alex
created: 2026-12-07T01:38:05Z
updated: 2026-12-07T01:47:39Z
transitions:
  - to: cancelled
    at: 2026-12-07T01:47:39Z
    by: agent-S-0042
stream: S-0042
tags: [release]
touches: [client-rust/README.md, client-python/README.md, client-elixir/README.md, client-typescript/README.md]
---
# T-0154 Note the unpublished versions in four client READMEs, so the next release cuts new ones

## Work

A tag's release run uses the workflow and scripts of the tagged commit, so `client-rust/v0.7.1`, `client-python/v0.6.1`, `client-elixir/v0.2.1`, and `client-typescript/v0.10.1` cannot publish with this story's fixes. `flai release` patches a component that an accepted story's commits changed. Say in each of the four READMEs that the version was never published and a later patch replaces it, so that the release after acceptance tags a new patch of each. Follow the operator's answer on the plan's thread first: it may choose another way.

Waits for no task.

## Done when

- Each of the four READMEs names its unpublished version, or the narrative records the other way the operator chose.
- `flai release --pending --dry-run`, or the narrative, shows how each of the four clients gets a new tag after acceptance.

## Notes
- 2026-12-07T01:47:39Z: moved to cancelled: duplicate of the story agent's tasks T-0156 to T-0160
