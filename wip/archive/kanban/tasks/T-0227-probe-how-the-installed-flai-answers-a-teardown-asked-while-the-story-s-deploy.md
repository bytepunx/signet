---
id: T-0227
type: task
nature: research
title: Probe how the installed flai answers a teardown asked while the story's deploy job runs
status: done
parent: S-0065
owner: alex
created: 2026-12-08T05:30:44Z
updated: 2026-12-08T05:40:17Z
transitions:
  - to: ready
    at: 2026-12-08T05:36:00Z
    by: agent-S-0065
  - to: in-progress
    at: 2026-12-08T05:36:00Z
    by: agent-S-0065
  - to: done
    at: 2026-12-08T05:40:17Z
    by: agent-S-0065
stream: S-0065
tags: [kluster]
usage:
  source: log
  seconds: 257
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 24
      output: 4098
      cache_read: 1285081
      cache_write: 49512
      cost: 0.3676
---
# T-0227 Probe how the installed flai answers a teardown asked while the story's deploy job runs

## Work

This task waits for none. It settles whether I-0049 still occurs, which decides what the next task writes. It is also the reproduction criterion 1 asks for: the behaviour is flai's, and no test tier here covers flai.

The branch changes nothing the deploy builds. Ask for the deploy anyway, since the defect shows only against a running job.

1. Note the installed version with `flai version`.
2. In the story's worktree, with nothing uncommitted, ask for a deploy with the MCP tool `kluster_deploy`, or `flai kluster deploy S-0065 --job`.
3. At once, while that job waits or runs, ask for a teardown with `kluster_teardown`. Record the answer's `job`, `job_kind`, and `started`.
4. Hold `wait_for_events` until the deploy's `kluster` event comes. Ask for the teardown again, record the answer, and hold until the teardown's event comes.
5. Write the version, both answers, and the job ids in this task's `## Notes`.

If the first teardown request queues a teardown job of its own, flai has fixed the defect. Cancel the task that writes the rule, and close I-0049 naming the release, as D-0045 does.

If the deploy is refused because the agent namespaces are all held, ask again later. If no deploy can run at all, record why and say that criterion 1 rests on reading flai's source.

## Done when

- This task's `## Notes` hold the flai version and what each teardown request answered, or why no deploy could run.
- `flai kluster deployments` shows no namespace left for S-0065.

## Notes

Probed on 2026-12-08 with flai 1.115.17, commit 5ce0bdda2. I-0049 still occurs.

| Asked | `job` answered | `job_kind` | `started` |
|-------|----------------|------------|-----------|
| Deploy | `S-0065-deploy-20261208T053602Z` | `deploy` | true |
| Teardown, while that job ran | `S-0065-deploy-20261208T053602Z` | `deploy` | false |
| Teardown, after the deploy's `kluster` event | `S-0065-teardown-20261208T053845Z` | `teardown` | true |

In both teardown answers `kind` was `teardown`. Only `job_kind` and `started` tell that the first queued nothing.

The deploy passed at a87f64503674 at 05:38:44Z, and the teardown at 05:40:10Z. `flai kluster deployments` then listed no namespace for S-0065.
