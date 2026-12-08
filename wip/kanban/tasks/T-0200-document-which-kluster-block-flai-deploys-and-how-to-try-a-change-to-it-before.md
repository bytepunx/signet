---
id: T-0200
type: task
nature: improvement
title: "Document which kluster: block flai deploys, and how to try a change to it before acceptance"
status: backlog
parent: S-0052
owner: alex
created: 2026-12-07T23:55:00Z
updated: 2026-12-07T23:55:00Z
transitions: []
stream: S-0052
tags: [kluster, docs]
touches: [docs/operators/kluster.md]
after: [T-0195]
---
# T-0200 Document which kluster: block flai deploys, and how to try a change to it before acceptance

## Work

Waits for T-0195, whose finding this writes down.

Add a section to `docs/operators/kluster.md`, written for main's block being the one read:

- flai takes the command list from main's `system-flow.yaml`, and runs each command in the story's worktree. A change to a script is deployed from the branch. A change to the block takes effect only once its story is accepted.
- So the block keeps naming the three scripts, and a change in what is built or deployed goes inside them.
- To try a block change before acceptance, the operator runs the branch's commands by hand in the story's worktree, as S-0035 was proved: set `FLAI_KLUSTER_NAMESPACE`, `FLAI_KLUSTER_TAG`, `FLAI_KLUSTER_IMAGES`, and `KUBECONFIG` (`.flai-cache/kluster/kubeconfig` of the main checkout), run the build, import each listed image into every node with `docker save` and `ctr images import`, run the deploy, then the teardown, and delete the namespace.

Bump the page's `updated` date.

## Done when

- The page says which block is read, what a story can change on its branch, and gives the hand procedure with its commands in fenced blocks.
- `flai test docs/operators/kluster.md` passes.

## Notes
