#!/usr/bin/env sh
# Install the signet chart from this checkout into the kluster namespace: the
# manifest's kluster `deploy` command. flai runs it in the checkout being
# deployed (a story's worktree, or .flai-cache/kluster/main), after `build` made
# the image and flai loaded it into every node, with FLAI_KLUSTER_NAMESPACE,
# FLAI_KLUSTER_TAG, and KUBECONFIG in the environment.
#
#   scripts/kluster-deploy.sh [--dry-run]
#
# It is idempotent: a second run at a new commit upgrades the release in place
# and keeps both secrets, so the master key never changes under existing data.
#
# Before step 1 it asks the API server for its version, and stops with kubectl's
# error when that fails, having applied nothing. When kubectl does not trust the
# server's certificate (I-0020) it also names the cause, a kubeconfig that does
# not match the cluster, and the remedy, `flai kluster up` on the host: the
# runbook is in docs/operators/kluster.md. It never reads, fetches, or replaces a
# kubeconfig itself.
#
# What it does, in order:
#
#   1. makes the namespace
#   2. makes the master key secret and the database/audit secret, each only
#      when absent
#   3. runs `helm upgrade --install` with the values kluster's own signet addon
#      uses (kluster-lib/addon/signet.go), so the working tree comes up as a
#      released chart would: SPIRE socket, auto-unseal, in-chart CockroachDB,
#      admin cluster access, and the image flai loaded (pullPolicy Never).
#      To those it adds one value of this project's own: the admin allowlist
#      (signet.adminSubjects) naming this namespace's own signet-admin
#      ServiceAccount, so an admin command can be tried against the deploy.
#      An allowlist, not a ClusterRoleBinding, which would let that account
#      administer every namespace's signet and outlive the namespace
#   4. waits for the CockroachDB StatefulSet and the Deployment, then for
#      signetd's "unsealed via Kubernetes Secret" log line
#   5. prints the release, namespace, image, chart version, and the DNS names
#      of the workload (8443) and admin (8444) ports
#
# --dry-run renders the chart with `helm template` and prints the namespace
# manifest; it writes nothing to the cluster, reads no secret, and skips the
# version check.
#
# The unseal wait is SIGNET_KLUSTER_UNSEAL_ATTEMPTS polls (default 24) of
# SIGNET_KLUSTER_POLL_SECONDS (default 5), two minutes in all.
#
# Names come from scripts/kluster-env.sh.
set -eu
script_dir="$(cd "$(dirname "$0")" && pwd)"
cd "${script_dir}/.."
. "${script_dir}/kluster-env.sh"

dry_run=0
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) dry_run=1; shift ;;
    *) echo "kluster-deploy.sh: unknown option $1" >&2; exit 2 ;;
  esac
done

require_tool helm
require_tool kubectl
if [ -z "${KUBECONFIG:-}" ]; then
  echo "kluster-deploy.sh: KUBECONFIG is required: flai sets it for a kluster job" >&2
  exit 2
fi
if [ -z "${FLAI_KLUSTER_TAG:-}" ]; then
  echo "kluster-deploy.sh: FLAI_KLUSTER_TAG is required: flai sets it for a kluster job" >&2
  exit 2
fi

unseal_attempts="${SIGNET_KLUSTER_UNSEAL_ATTEMPTS:-24}"
poll_seconds="${SIGNET_KLUSTER_POLL_SECONDS:-5}"
unseal_line="unsealed via Kubernetes Secret"

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

# The chart's fullname is the release name, because the release name contains
# the chart's name, so the CockroachDB service is <release>-cockroachdb.
db_host="${signet_release}-cockroachdb.${signet_namespace}.svc.cluster.local"

# Ask the API server something every identity may ask, so a cluster that cannot
# be reached is reported as that, not as a failure to make the namespace.
if [ "${dry_run}" -eq 0 ] && ! api_error="$(kubectl get --raw /version 2>&1 >/dev/null)"; then
  echo "kluster-deploy.sh: the cluster's API server did not answer, so nothing was applied. kubectl said:" >&2
  printf '%s\n' "${api_error}" >&2
  case "${api_error}" in
    *"x509: certificate signed by unknown authority"*)
      cat >&2 <<'EOF'
kluster-deploy.sh: cause: the kubeconfig flai gave this job does not match the cluster, so kubectl does not trust the API server's certificate. The change being deployed is not the cause.
kluster-deploy.sh: remedy: the operator runs `flai kluster up` on the host, which writes the kubeconfig again for a running cluster, then deploys again. See docs/operators/kluster.md.
EOF
      ;;
  esac
  exit 1
fi

echo "kluster-deploy.sh: [1/5] namespace ${signet_namespace}"
echo "+ kubectl create namespace ${signet_namespace} --dry-run=client -o yaml"
kubectl create namespace "${signet_namespace}" --dry-run=client -o yaml >"${tmp}/namespace.yaml"
if [ "${dry_run}" -eq 1 ]; then
  cat "${tmp}/namespace.yaml"
else
  kubectl apply -f "${tmp}/namespace.yaml"
fi

echo "kluster-deploy.sh: [2/5] secrets ${signet_master_key_secret} and ${signet_secret}"
if [ "${dry_run}" -eq 1 ]; then
  echo "dry run: would create ${signet_master_key_secret} and ${signet_secret} when absent"
else
  master_found="$(kubectl get secret "${signet_master_key_secret}" --namespace "${signet_namespace}" --ignore-not-found -o name)"
  if [ -z "${master_found}" ]; then
    # The master key is 32 raw bytes in the field master.key.
    head -c 32 /dev/urandom >"${tmp}/master.key"
    kubectl create secret generic "${signet_master_key_secret}" --namespace "${signet_namespace}" \
      --from-file="master.key=${tmp}/master.key"
  else
    echo "${signet_master_key_secret} exists: kept"
  fi

  secret_found="$(kubectl get secret "${signet_secret}" --namespace "${signet_namespace}" --ignore-not-found -o name)"
  if [ -z "${secret_found}" ]; then
    printf '%s' "postgresql://root@${db_host}:26257/signet?sslmode=disable" >"${tmp}/SIGNET_DB_CONN_STRING"
    # 64 hex digits: 32 random bytes.
    od -An -v -tx1 -N32 /dev/urandom | tr -d ' \n' >"${tmp}/SIGNET_AUDIT_CHAIN_KEY"
    kubectl create secret generic "${signet_secret}" --namespace "${signet_namespace}" \
      --from-file="SIGNET_DB_CONN_STRING=${tmp}/SIGNET_DB_CONN_STRING" \
      --from-file="SIGNET_AUDIT_CHAIN_KEY=${tmp}/SIGNET_AUDIT_CHAIN_KEY"
  else
    echo "${signet_secret} exists: kept"
  fi
fi

# Kluster's dev values for its signet addon, plus this namespace's admin
# account and the image flai loaded.
set -- \
  --set "signet.trustDomain=${signet_trust_domain}" \
  --set "signet.existingSecret=${signet_secret}" \
  --set "signet.spireSocket=unix:///run/spire/sockets/spire-agent.sock" \
  --set "spire.socketHostPath=/run/spire/agent-sockets" \
  --set "autoUnseal.enabled=true" \
  --set "autoUnseal.secretName=${signet_master_key_secret}" \
  --set "cockroachdb.enabled=true" \
  --set "admin.clusterAccess=true" \
  --set "admin.tls.acknowledgeInsecure=true" \
  --set "signet.adminSubjects=serviceaccount:${signet_namespace}:signet-admin" \
  --set "image.registry=${signet_image_registry}" \
  --set "image.repository=${signet_image_repository}" \
  --set "image.tag=${signet_image_tag}" \
  --set "image.pullPolicy=Never"

if [ "${dry_run}" -eq 1 ]; then
  echo "kluster-deploy.sh: [3/5] helm template ${signet_release}"
  helm template "${signet_release}" "${signet_chart}" --namespace "${signet_namespace}" "$@"
else
  echo "kluster-deploy.sh: [3/5] helm upgrade --install ${signet_release}"
  helm upgrade --install "${signet_release}" "${signet_chart}" --namespace "${signet_namespace}" \
    --wait --timeout 10m "$@"

  echo "kluster-deploy.sh: [4/5] rollout and unseal"
  kubectl rollout status "statefulset/${signet_release}-cockroachdb" --namespace "${signet_namespace}" --timeout 5m
  kubectl rollout status "deployment/${signet_release}" --namespace "${signet_namespace}" --timeout 5m
  attempt=0
  while :; do
    # A restarting pod has no log yet: keep polling and report what it said last.
    logs="$(kubectl logs "deployment/${signet_release}" --namespace "${signet_namespace}" --container signetd --tail=500 2>&1 || true)"
    case "${logs}" in
      *"${unseal_line}"*) break ;;
    esac
    attempt=$((attempt + 1))
    if [ "${attempt}" -ge "${unseal_attempts}" ]; then
      echo "kluster-deploy.sh: signetd did not log '${unseal_line}' after ${attempt} checks; its last log lines:" >&2
      printf '%s\n' "${logs}" | tail -n 20 >&2
      exit 1
    fi
    sleep "${poll_seconds}"
  done
fi

chart_version="$(sed -n "/^version:/{s/^version:[[:space:]]*//;s/[\"']//g;p;q;}" "${signet_chart}/Chart.yaml")"
echo "kluster-deploy.sh: [5/5] done"
echo "release:   ${signet_release}"
echo "namespace: ${signet_namespace}"
echo "image:     ${signet_image}"
echo "chart:     ${signet_chart} ${chart_version}"
echo "workload:  ${signet_release}.${signet_namespace}.svc.cluster.local:8443"
echo "admin:     ${signet_release}.${signet_namespace}.svc.cluster.local:8444"
