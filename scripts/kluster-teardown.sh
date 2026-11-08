#!/usr/bin/env sh
# The `teardown` command of the manifest's kluster: block. flai runs it before
# it deletes the namespace, so this removes what the deploy made outside the
# namespace: the Helm release, and the chart's cluster-scoped ClusterRole and
# ClusterRoleBinding `<release>-tokenreview`, which would outlive the namespace.
#
#   scripts/kluster-teardown.sh
#
# Reads FLAI_KLUSTER_NAMESPACE and KUBECONFIG (see scripts/kluster-env.sh). The
# release name carries the namespace, so a story's namespace removes only its
# own release and never the default namespace's. A release already gone is not
# an error. FLAI_KLUSTER_STATE is left alone: flai deletes it.
set -eu
script_dir="$(cd "$(dirname "$0")" && pwd)"
cd "${script_dir}/.."
. "${script_dir}/kluster-env.sh"

require_tool helm
require_tool kubectl
if [ -z "${KUBECONFIG:-}" ]; then
  echo "kluster-teardown.sh: KUBECONFIG is required: flai sets it for a kluster job" >&2
  exit 2
fi

if helm status "${signet_release}" --namespace "${signet_namespace}" >/dev/null 2>&1; then
  echo "+ helm uninstall ${signet_release} --namespace ${signet_namespace} --wait"
  helm uninstall "${signet_release}" --namespace "${signet_namespace}" --wait
else
  echo "kluster-teardown.sh: release ${signet_release} is already gone from ${signet_namespace}"
fi

# Helm removes the cluster-scoped objects with the release. An interrupted
# deploy can leave them without one, so check and delete what remains.
leftover="$(kubectl get clusterrole,clusterrolebinding -o name)"
for object in $(printf '%s\n' "${leftover}"); do
  case "${object}" in
    */"${signet_release}-tokenreview")
      echo "+ kubectl delete ${object} --ignore-not-found"
      kubectl delete "${object}" --ignore-not-found
      ;;
  esac
done

echo "kluster-teardown.sh: ${signet_release} removed from ${signet_namespace}"
