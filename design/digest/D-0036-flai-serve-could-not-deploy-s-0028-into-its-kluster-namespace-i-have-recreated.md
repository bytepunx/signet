---
id: D-0036
title: "flai serve could not deploy S-0028 into its kluster namespace: I have recreated the cluster, try again"
kind: answer
sources: [TH-0043, TH-0041, TH-0042, TH-0044, S-0053, I-0020]
topics: [kluster, testing, deployment]
paths: [scripts/kluster-deploy.sh, docs/operators/kluster.md, scripts/test-kluster-deploy.sh]
date: 2026-12-06
status: active
absorbed_by: ""
asked_again: []
cited: [S-0033, S-0053, T-0206, TH-0041, TH-0042, TH-0044, TH-0045]
---

# D-0036 flai serve could not deploy S-0028 into its kluster namespace: I have recreated the cluster, try again

On 2026-12-06 flai serve's deploys of S-0028, S-0033, S-0036, and S-0037 all failed at the first `kubectl` command of the deploy step, before anything was applied:

```text
tls: failed to verify certificate: x509: certificate signed by unknown authority
```

The cause was the host's local cluster, not any story's change. The agents changed nothing on their branches for it and said so on TH-0041 to TH-0044. The operator, alex, answered TH-0043 at 2026-12-06T19:16:06Z:

```text
I have recreated the cluster, try again
```

S-0028's deploy then passed at the same commit. A story that sees this error reports it on its thread as outside the story, and the fix, the cluster, is the operator's.

S-0053 (I-0020) then had `scripts/kluster-deploy.sh` ask the API server for its version before it changes anything, and stop there when that fails. The script fetches and replaces no kubeconfig, since flai writes it. Recreating the cluster is now the last resort: `flai kluster up` rewrites the kubeconfig of a running cluster. The [runbook](../../docs/operators/kluster.md#when-kubectl-does-not-trust-the-api-certificate) has the steps.

Sources: TH-0043, TH-0041, TH-0042, TH-0044, S-0053 (`wip/archive/agents/S-0053.md`, Decisions), I-0020.
