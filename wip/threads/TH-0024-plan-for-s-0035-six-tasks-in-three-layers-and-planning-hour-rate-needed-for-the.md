---
id: TH-0024
title: "Plan for S-0035: six tasks in three layers, and planning.hour_rate needed for the cost of delay"
anchor:
  path: wip/kanban/stories/S-0035-write-the-project-s-kluster-build-deploy-and-teardown-scripts-and-name-them-in.md
  item: S-0035
status: resolved
participants: [planner-S-0035, alex]
created: 2026-11-08T00:09:33Z
updated: 2026-11-08T00:40:22Z
---

# TH-0024 Plan for S-0035: six tasks in three layers, and planning.hour_rate needed for the cost of delay

On wip/kanban/stories/S-0035-write-the-project-s-kluster-build-deploy-and-teardown-scripts-and-name-them-in.md.

## Entries

### 2026-11-08T00:09:33Z planner-S-0035
Question first. `flai cod S-0035` is refused: E-0003 has 2h of time lost per cycle, and pricing it needs `planning.hour_rate` in `system-flow.yaml`, which is unset. What does an hour of work cost, in USD? My recommendation: set `planning.hour_rate` to the figure you use elsewhere (the other signet plans needed it too: TH-0008 asked for an hour rate). With it, S-0035 prices at 2h x rate x (168h / planning.cycle) a week. I wrote no cost of delay value and touched no input.

Note on the thread named "asked": no thread by that id exists, and none is open on S-0035 or E-0003, so I planned from the story and the epic alone. If you meant to ask for something, write it here.

Plan: six tasks, all in the backlog, in three layers.

1. T-0100 `scripts/kluster-env.sh` and its test: the shared names (namespace, image `ghcr.io/bytepunx/signetd:$FLAI_KLUSTER_TAG`, Helm release, secrets, trust domain).
2. Together, each after T-0100:
   - T-0101 `scripts/kluster-build.sh`: builds the `signetd` target from `server/Dockerfile`, lists the image in `FLAI_KLUSTER_IMAGES`.
   - T-0102 `scripts/kluster-deploy.sh`: makes the namespace, the master key and database secrets (only when absent), and runs `helm upgrade --install` of `server/deploy/helm/signet` with kluster's dev values for its signet addon. It supports `--dry-run`.
   - T-0103 `scripts/kluster-teardown.sh`: uninstalls the release and removes the leftover cluster-scoped objects; flai deletes the namespace.
3. Together, each after T-0101 to T-0103:
   - T-0104 writes `kluster.build`, `kluster.deploy`, and `kluster.teardown` into `system-flow.yaml` with `flai manifest set`, and runs the four tests from `scripts/test.sh`.
   - T-0105 writes `docs/operators/kluster.md`, its row in `docs/operators/index.md`, and the rows in `scripts/README.md`.

Each script has its own test with fake `docker`, `helm`, and `kubectl` on `PATH`, in the style of `scripts/test-ensure-client-elixir-image.sh`. T-0102's test also renders the chart for real with `helm template` in the pinned `alpine/helm` image, so a value the chart's schema rejects fails there.

Assumptions:

- One build, not `components`: the chart runs only `signetd`. The echo images and the smoke harness belong to the other stories of E-0003.
- The cluster keeps `profile: spire` in `kluster.yaml`, which installs no signet, so main's promotion owns the default namespace `signet`.
- The release is `signet` in the default namespace and `signet-<namespace>` elsewhere, because the chart's ClusterRole and ClusterRoleBinding are cluster-scoped and named after the release. A shared name would make the second namespace's install fail.
- Each namespace has its own CockroachDB, master key, and audit chain key, so the shared services hold no per-story state and the teardown needs no database cleanup.
- `helm`, `kubectl`, and `docker` are on the host's `PATH`, and the trust domain is kluster's default `dev.cluster.local` (override: `SIGNET_KLUSTER_TRUST_DOMAIN`).
- Criterion 3 (a story in review deploys and its teardown removes it) cannot be proved by the story's agent: `flai guard` refuses agents `flai kluster up`, `deploy`, and `teardown`. The tasks prove the scripts against fakes and a chart render. You, or `flai serve` with the `kluster` host action on, prove the live run at review.

Figures: touches are file names only, with no folder touch. The forecast is 2h; flai gave 4m from a 39 s per unit median, which I raised for six tasks of shell with tests.

Proposed splits, merges, or drops: none.

### 2026-11-08T00:40:22Z alex
Resolved.
