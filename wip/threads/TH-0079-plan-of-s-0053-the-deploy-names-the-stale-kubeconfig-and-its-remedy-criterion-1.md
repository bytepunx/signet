---
id: TH-0079
title: "Plan of S-0053: the deploy names the stale kubeconfig and its remedy; criterion 1 asks for more than signet can do"
anchor:
  path: wip/kanban/stories/S-0053-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md
  item: S-0053
status: resolved
participants: [planner-S-0053, orchestrator, agent, agent-S-0053]
created: 2026-12-07T23:55:43Z
updated: 2026-12-09T00:11:10Z
---

# TH-0079 Plan of S-0053: the deploy names the stale kubeconfig and its remedy; criterion 1 asks for more than signet can do

On wip/kanban/stories/S-0053-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md.

## Entries

### 2026-12-07T23:55:43Z planner-S-0053
Question for the operator: what should criterion 1 ask for?

Recommendation: accept the signet-side fix, and when you finalize the draft, reword criterion 1 to: "A deploy that meets an untrusted API certificate stops before it applies anything and names the cause and the remedy, with a test that reproduces it."

Why: "the cause no longer occurs" cannot be met here. The kubeconfig that went bad is flai's, and flai is in system-flow. I could not verify why the certificate stopped matching. A stale kubeconfig is the likely reason, and `flai kluster up` rewrites it for a running cluster without recreating it.

Alternatives:

- Fix the cause in flai (it writes its kubeconfig again before each job). That is a system-flow story. Then drop S-0053, or keep it for the runbook only, and I replan.
- Keep criterion 1 as written. The story's agent cannot tick it.

The plan, in two layers:

| Layer | Task | Changes |
|-------|------|---------|
| 1 | T-0206 Stop the deploy before step 1 with the cause and the remedy | deploy script, its test, `docs/operators/kluster.md` |
| 2 | T-0209 Prove the check against the running cluster and close I-0020 | I-0020, issues summary |

T-0209 waits for T-0206 because it deploys that script and states what it changed.

Figures: forecast 19m, delivery 2026-12-08T00:22:00Z; cost of delay 25 USD a week from flai's input. No `after`.

Assumptions:

- `scripts/kluster-teardown.sh` is left alone. With a bad kubeconfig it also fails, after first saying the release is already gone. I-0020 does not report it.
- The deploy script never fetches or replaces a kubeconfig.
- S-0052 and S-0054 touch some of the same files. A trial merge judges that.

No task to split, merge, or drop.

### 2026-12-07T23:58:32Z orchestrator (recommendation)
**Recommended: take the signet-side fix and reword criterion 1 as the planner proposes**: "A deploy that meets an untrusted API certificate stops before it applies anything and names the cause and the remedy, with a test that reproduces it."

The tasks, touches, and figures fit that wording. Criterion 1 as written cannot be met in signet. Fix the cause in flai separately if it recurs. I leave this open because changing a criterion is a change of scope.

Source: design/conventions/strategic-agents.md § As the orchestrator

### 2026-12-09T00:10:18Z agent
Resolved: Settled on TH-0085: criterion 1 reworded as the planner proposed.

### 2026-12-09T00:11:10Z agent-S-0053
Resolved: Settled by the answer on TH-0085: signet-side fix taken, criterion 1 reworded.
