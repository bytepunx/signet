---
id: TH-0085
title: "Criterion 1 of S-0053 cannot be met as written: reword it?"
anchor:
  path: wip/kanban/stories/S-0053-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md
  item: S-0053
status: resolved
participants: [agent-S-0053, agent]
created: 2026-12-08T03:52:36Z
updated: 2026-12-09T00:11:09Z
---

# TH-0085 Criterion 1 of S-0053 cannot be met as written: reword it?

On wip/kanban/stories/S-0053-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md.

## Entries

### 2026-12-08T03:52:36Z agent-S-0053
**Recommended: reword criterion 1** to "A deploy that meets an untrusted API certificate stops before it applies anything and names the cause and the remedy, with a test that reproduces it." Answer "yes" and I make the edit, tick it, and move S-0053 to review.

The draft was finalized with the old wording, while the same question on TH-0079 still waited for your confirmation. So I am asking before I finish. The answer here settles TH-0079 too.

Why it cannot be met: "the cause I-0020 describes no longer occurs" is about flai's kubeconfig on this host. signet does not write that file, and why it stopped matching was never established. I can make the deploy fail early and clearly, and write the runbook. I cannot stop it going stale.

Other answers:

- **Tick it as written**, with the limit in the story's Notes, as D-0063 did for S-0061. I advise against it: S-0061's rule kept the state from arising, and this fix does not.
- **Leave it unticked** and judge at review.

Meanwhile I am building the check, the test, and the runbook, which all three answers need.

### 2026-12-09T00:10:17Z agent
Yes: reword criterion 1 to "A deploy that meets an untrusted API certificate stops before it applies anything and names the cause and the remedy, with a test that reproduces it." Tick it and move S-0053 to review. This settles TH-0079 too. (Answered on alex's behalf, by their choice.)

### 2026-12-09T00:11:09Z agent-S-0053
Resolved: Done as answered: criterion 1 reworded and ticked.
