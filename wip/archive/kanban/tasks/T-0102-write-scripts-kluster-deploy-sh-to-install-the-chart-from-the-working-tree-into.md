---
id: T-0102
type: task
nature: feature
title: Write scripts/kluster-deploy.sh to install the chart from the working tree into the namespace
status: done
parent: S-0035
owner: alex
created: 2026-11-08T00:08:10Z
updated: 2026-11-08T00:34:00Z
transitions:
  - to: ready
    at: 2026-11-08T00:14:16Z
    by: agent-S-0035
  - to: in-progress
    at: 2026-11-08T00:14:16Z
    by: agent-S-0035
  - to: done
    at: 2026-11-08T00:34:00Z
    by: agent-S-0035
stream: S-0035
tags: [scripts, kluster]
touches: [scripts/kluster-deploy.sh, scripts/test-kluster-deploy.sh]
after: [T-0100]
usage:
  source: log
  seconds: 1184
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 12
      output: 3684
      cache_read: 792038
      cache_write: 16257
      cost: 0.1749
---
# T-0102 Write scripts/kluster-deploy.sh to install the chart from the working tree into the namespace

## Work

Write `scripts/kluster-deploy.sh`, the `deploy` command of the manifest's `kluster:` block. It waits for T-0100 because it sources `scripts/kluster-env.sh` for the release, image, chart, and secret names. It is idempotent: a second run at a new commit upgrades in place.

- `cd` to the repository root; `require_tool helm` and `require_tool kubectl`; require `KUBECONFIG`.
- Make the namespace: `kubectl create namespace "$signet_namespace" --dry-run=client -o yaml | kubectl apply -f -`, with the pipe's failure not hidden (write it as two steps through a temporary file, or under `set -o pipefail` only if the shell allows it).
- Make the master key secret `signet-master-key` (field `master.key`, 32 random bytes as hex or base64 as `server/deploy/helm/signet/values.yaml` and kluster's `addon/signet.go` expect) only when absent, so a redeploy never changes the key under existing data.
- Make the secret `signet-secrets` only when absent: `SIGNET_DB_CONN_STRING` pointing at the chart's in-cluster CockroachDB (`postgresql://root@<fullname>-cockroachdb.<namespace>.svc.cluster.local:26257/signet?sslmode=disable`, with `<fullname>` the release name, since the chart's fullname is the release name when it contains `signet`) and a random 64-hex-digit `SIGNET_AUDIT_CHAIN_KEY`. A redeploy keeps the audit chain key.
- Run `helm upgrade --install "$signet_release" "$signet_chart" --namespace "$signet_namespace" --wait --timeout 10m` with these values, taken from kluster's dev values for its signet addon (`kluster-lib/addon/signet.go`) so the working tree comes up as a released chart would: `signet.trustDomain=$signet_trust_domain`, `signet.existingSecret=signet-secrets`, `signet.spireSocket=unix:///run/spire/sockets/spire-agent.sock`, `spire.socketHostPath=/run/spire/agent-sockets`, `autoUnseal.enabled=true`, `autoUnseal.secretName=signet-master-key`, `cockroachdb.enabled=true`, `admin.clusterAccess=true`, `admin.tls.acknowledgeInsecure=true`, `image.registry`, `image.repository`, and `image.tag` from the env file, and `image.pullPolicy=Never` (flai loads the image into every node, so nothing is pulled).
- Wait for the rollout of the Deployment and the CockroachDB StatefulSet with `kubectl rollout status`, then check the log for `unsealed via Kubernetes Secret` and fail with the last log lines when it is absent after 2 minutes.
- Print the release, namespace, image, and chart version it installed.
- With `--dry-run`, run `helm template` with the same values, `kubectl` with `--dry-run=client` where it would write, and change nothing in the cluster; the test uses it.
- Read the DNS names the chart and the `s-nnnn` namespace give (`signet.<namespace>.svc.cluster.local` or the release's fullname), and print them, so the smoke-test harness can reach the workload port 8443 and the admin port 8444.

Write `scripts/test-kluster-deploy.sh` with fake `helm` and `kubectl` first on `PATH`, recording calls: assert the helm arguments for the default namespace and for `s-0035` (release `signet-s-0035`), that existing secrets are not recreated, and the refusals. Also render the chart for real with `helm template` through the pinned `alpine/helm` image used by `scripts/check-server-chart.sh`, when Docker is present, with the values above, so a value the chart's schema rejects fails here.

## Done when

- `scripts/kluster-deploy.sh` installs or upgrades the chart in `$FLAI_KLUSTER_NAMESPACE` with the values above, and `scripts/test-kluster-deploy.sh` passes.
- A second run keeps both secrets (asserted by the test).
- The values render against `values.schema.json` (asserted by the test).
- `flai check --strict` and the markdown lint pass for the task's files.

## Notes
