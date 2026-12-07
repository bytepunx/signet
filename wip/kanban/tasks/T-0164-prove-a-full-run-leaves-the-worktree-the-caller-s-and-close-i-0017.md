---
id: T-0164
type: task
nature: remediation
title: Prove a full run leaves the worktree the caller's, and close I-0017
status: backlog
parent: S-0043
owner: alex
created: 2026-12-07T02:11:42Z
updated: 2026-12-07T02:11:42Z
transitions: []
stream: S-0043
tags: [scripts, docker]
touches: [design/issues/I-0017-test-scripts-that-run-docker-leave-root-owned-files-in-the-story-worktree-so.md, design/issues/summary.md]
after: [T-0163]
---
# T-0164 Prove a full run leaves the worktree the caller's, and close I-0017

## Work

This waits for T-0163, so that the run covers the tests and scripts as they will be accepted.

- In the story's worktree, run `scripts/test.sh`, `scripts/integration.sh`, and the Elixir publish dry run with a real Docker.
- Then run `find . ! -user "$(id -u)"`. It covers the Rust and Go tiers too, which S-0042 and this story did not change here. Fix in this story anything it still lists.
- Close the issue with `flai issue close I-0017 --reason`, saying what fixed each path its instances name, and which part S-0042 fixed.

## Done when

- After the runs, `find . ! -user "$(id -u)"` prints nothing in the worktree.
- I-0017 is closed with its reason, and `design/issues/summary.md` no longer lists it.

## Notes
