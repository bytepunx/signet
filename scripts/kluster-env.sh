#!/usr/bin/env sh
# The names the kluster scripts share. Sourced, never run, by
# scripts/kluster-build.sh, scripts/kluster-deploy.sh, and
# scripts/kluster-teardown.sh, which flai runs as the manifest's kluster build,
# deploy, and teardown commands, and by scripts/kluster-checks.sh, which it runs
# as the manifest's check:
#
#   . "$(dirname "$0")/kluster-env.sh"
#
# It runs nothing and changes no state. It reads the variables flai gives a
# kluster job and a checks run (design/system/kluster.md in system-flow):
#
#   FLAI_KLUSTER_NAMESPACE  the namespace being deployed: s-0035, or signet
#   FLAI_KLUSTER_TAG        the image tag: s-0035-<12 hex digits>, or main-<...>
#
# and defines:
#
#   signet_namespace           FLAI_KLUSTER_NAMESPACE; sourcing exits 2 when empty
#   signet_image_registry      the chart's image.registry
#   signet_image_repository    the chart's image.repository
#   signet_image_tag           the chart's image.tag, FLAI_KLUSTER_TAG
#   signet_image               registry/repository:tag
#   signet_release             the Helm release name
#   signet_chart               the chart's path from the repository root
#   signet_secret              the secret holding SIGNET_DB_CONN_STRING and
#                              SIGNET_AUDIT_CHAIN_KEY
#   signet_master_key_secret   the auto-unseal secret, field master.key
#   signet_trust_domain        SIGNET_KLUSTER_TRUST_DOMAIN, else kluster's default
#
# and the function require_tool <name>, which exits 127 when the tool is missing.

# The manifest's default namespace, which main deploys into.
signet_default_namespace="signet"

signet_namespace="${FLAI_KLUSTER_NAMESPACE:-}"
if [ -z "${signet_namespace}" ]; then
  echo "kluster-env.sh: FLAI_KLUSTER_NAMESPACE is required: flai sets it for a kluster job" >&2
  exit 2
fi

signet_image_registry="ghcr.io"
signet_image_repository="bytepunx/signetd"
signet_image_tag="${FLAI_KLUSTER_TAG:-}"
signet_image="${signet_image_registry}/${signet_image_repository}:${signet_image_tag}"

# The chart names its ClusterRole and ClusterRoleBinding after the release, and
# both are cluster-scoped, so two namespaces cannot share one release name: the
# default namespace keeps "signet" and every other namespace adds its own name.
if [ "${signet_namespace}" = "${signet_default_namespace}" ]; then
  signet_release="signet"
else
  signet_release="signet-${signet_namespace}"
fi

signet_chart="server/deploy/helm/signet"
signet_secret="signet-secrets"
signet_master_key_secret="signet-master-key"
signet_trust_domain="${SIGNET_KLUSTER_TRUST_DOMAIN:-dev.cluster.local}"

# require_tool <name>: exit 127 naming the tool when it is not on PATH.
require_tool() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "$1 is required on PATH" >&2
    exit 127
  fi
}
