---
id: S-0035
type: story
nature: feature
title: "Write the project's kluster build, deploy, and teardown scripts and name them in the kluster: block"
status: done
parent: E-0003
owner: alex
created: 2026-11-08T00:03:14Z
updated: 2026-11-09T05:49:46Z
transitions:
  - to: ready
    at: 2026-11-08T00:09:25Z
    by: alex
  - to: in-progress
    at: 2026-11-08T00:09:49Z
    by: agent-S-0035
  - to: review
    at: 2026-11-08T01:10:21Z
    by: agent-S-0035
  - to: in-progress
    at: 2026-11-09T04:32:04Z
    by: alex
  - to: review
    at: 2026-11-09T04:49:46Z
    by: alex
  - to: done
    at: 2026-11-09T05:49:46Z
    by: alex
blocked:
  - from: 2026-11-08T00:44:28Z
    until: 2026-11-08T00:58:40Z
    reason: awaiting the operator on TH-0025
tags: []
touches: [system-flow.yaml, scripts/kluster-env.sh, scripts/kluster-build.sh, scripts/kluster-deploy.sh, scripts/kluster-teardown.sh, scripts/test-kluster-env.sh, scripts/test-kluster-build.sh, scripts/test-kluster-deploy.sh, scripts/test-kluster-teardown.sh, scripts/test.sh, scripts/README.md, docs/operators/kluster.md, docs/operators/index.md, design/issues/I-0012-concurrent-flai-test-runs-in-one-worktree-corrupt-client-elixir-deps-so-later.md, design/issues/summary.md, design/issues/I-0007-the-bsr-rate-limit-resource-exhausted-too-many-requests-fails-the-buf-generate.md, design/issues/I-0015-a-timing-dependent-test-in-client-elixir-lock-test-exs-fails-the-close-out-s.md, design/issues/I-0014-flai-check-finds-roles-definition-outside-the-story-at-close-out.md, design/issues/I-0016-flai-kluster-deploy-reads-the-kluster-block-from-main-so-the-story-that-first.md]
agent:
  harness: claude-code
  model: claude-sonnet-5-5
  config:
    effort: high
usage:
  source: log
  seconds: 2776
  priced_by: harness
  turns:
    - day: 2026-11-08
      ceremony: 2
      test_runs: 2
      hand_edits: 2
      work: 58
  models:
    - model: claude-sonnet-5-5
      input: 172
      output: 52994
      cache_read: 11391854
      cache_write: 233823
      cost: 2.5161
  strategic:
    - kind: planner
      seconds: 371
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 60
          output: 26784
          cache_read: 2702003
          cache_write: 130673
          cost: 1.0609
    - kind: orchestrator
      seconds: 113
      estimated: true
      models:
        - model: claude-sonnet-5-5
          input: 54
          output: 392
          cache_read: 1255256
          cache_write: 250235
          cost: 1.3222
forecast:
  duration: 2h
  delivery: 2026-11-08T02:14:00Z
  basis: "flai forecast gave 4m from a 39 s per unit of size median over 11 done stories; raised to 2h because six tasks write four shell scripts and four fake-tool tests, and the median reflects far smaller stories"
  by: planner-S-0035
  at: 2026-11-08T00:09:19Z
---
# S-0035 Write the project's kluster build, deploy, and teardown scripts and name them in the kluster: block

## Goal

Give this project's kluster: block the commands that build its images, deploy a build into a namespace, and tear a namespace down, as design/system/kluster.md describes, so that flai deploys each story in review into its own namespace.

## Acceptance criteria

- [x] Scripts under scripts/ build the images, deploy into FLAI_KLUSTER_NAMESPACE, and tear it down
- [x] The kluster: block names them as build, or one build per component in components, and deploy and teardown
- [x] A story in review deploys into its namespace and its teardown removes it

## Tasks
- T-0100 Write scripts/kluster-env.sh, the names the kluster scripts share
- T-0101 Write scripts/kluster-build.sh to build the signetd image from the working tree
- T-0102 Write scripts/kluster-deploy.sh to install the chart from the working tree into the namespace
- T-0103 Write scripts/kluster-teardown.sh to remove what the deploy made outside the namespace
- T-0104 Name the build, deploy, and teardown scripts in the kluster: block and run their tests
- T-0105 Document the kluster scripts for operators and in scripts/README.md

## Notes

### Planning

Touches, by source:

- Declared: `system-flow.yaml`, kept. The declared folder `scripts` is replaced by the files the tasks name, so the story holds no folder touch.
- Design: the `kluster:` block takes `build`, `deploy`, and `teardown` as argument lists run from the checkout with `FLAI_KLUSTER_*` variables (system-flow's `design/system/kluster.md`, "The `kluster:` block" and "The steps and their variables").
- Layout: `scripts/` holds purpose-named `sh` scripts with a `test-*.sh` beside each, run from `scripts/test.sh` and listed in `scripts/README.md`; `docs/operators/` holds the operator guides and its `index.md` lists them.
- Co-change (`flai touches suggest`): it listed only unrelated files from past commits (`client-elixir/*`, conventions), none of them relevant, so none is taken.

Tasks and layers:

1. T-0100 (`scripts/kluster-env.sh`, the shared names).
2. T-0101 build, T-0102 deploy, T-0103 teardown, together.
3. T-0104 the `kluster:` block and test wiring, T-0105 docs, together.

Assumptions:

- One image is loaded: `signetd`. The chart runs only it, so the block uses `build`, not `components`. The echo images and the smoke harness are other stories of E-0003.
- The cluster keeps kluster's `spire` profile (`kluster.yaml`), which installs no signet, so main's promotion owns the default namespace `signet`. Every namespace brings its own CockroachDB, master key, and audit chain key, so no shared service holds per-story state and the teardown needs no database cleanup.
- The release is `signet` in the default namespace and `signet-<namespace>` elsewhere, because the chart's ClusterRole and ClusterRoleBinding are cluster-scoped and named after the release.
- The Helm values copy kluster's dev values for its signet addon (`kluster-lib/addon/signet.go`, SPIRE socket, auto-unseal, in-chart CockroachDB, admin cluster access with `acknowledgeInsecure`), and the trust domain is kluster's default `dev.cluster.local`.
- `helm`, `kubectl`, and `docker` run on the host, since flai runs the commands on the host.
- Criterion 3 cannot be ticked by the story's agent: `flai guard` refuses agents `flai kluster up`, `deploy`, and `teardown`. The tasks prove the scripts against fake tools and a real `helm template` render; the operator, or `flai serve` with the `kluster` host action on, proves the live deploy and teardown at review.
- No `after` on another story: this story reads no output of another one.

Figures:

- Forecast: 2h, delivery 2026-11-08T02:14:00Z. flai forecast gave 4m, from a 39 s per unit median over 11 stories; I raised it for six tasks of shell with tests.
- Cost of delay: no value written. `flai cod` refuses because E-0003's 2h time lost per cycle needs `planning.hour_rate`, which `system-flow.yaml` leaves unset. The operator owns it; asked on the plan's thread.

### Criterion 3, left unticked

An agent cannot run `flai kluster up`, `deploy`, or `teardown` (`flai guard` refuses them), so the live run is unverified here. What is verified: the scripts run against fake `docker`, `helm`, and `kubectl` (four tests, all passing, wired into `scripts/test.sh`), and the chart renders against `values.schema.json` with the deploy's values, for the default namespace and for a story's. The operator, or `flai serve` with the `kluster` host action on, proves the deploy and teardown when this story enters review.
- 2026-11-09T04:32:04Z: moved to in-progress: The last criteria was not checked against the live cluster

### Criterion 3, verified live by the operator on 2026-11-09

`flai kluster deploy S-0035` refuses with "the kluster: block of system-flow.yaml names no deploy command": flai reads the block from the main checkout, where it is `config: kluster.yaml` alone until this story merges. The story that first writes `deploy` can therefore never be deployed by flai before acceptance; recorded as an issue. The scripts were run by hand from this worktree against `signet-local` with the variables flai sets (`FLAI_KLUSTER_NAMESPACE=s-0035`, `FLAI_KLUSTER_TAG=s-0035-12e24ada6cf3`, `KUBECONFIG=.flai-cache/kluster/kubeconfig`), with flai's load step (`docker save` into `ctr -n k8s.io images import` on `k3d-signet-local-server-0`) between build and deploy:

- Deploy: release `signet-s-0035` in `s-0035`, `signetd` and `signet-s-0035-cockroachdb-0` Running, image `ghcr.io/bytepunx/signetd:s-0035-12e24ada6cf3`, log line `server unsealed via Kubernetes Secret`.
- Teardown, then `kubectl delete namespace s-0035 --wait` as flai does: release, namespace, and `signet-s-0035-tokenreview` ClusterRole and ClusterRoleBinding all gone; the cluster is back to its six namespaces.
