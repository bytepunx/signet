#!/usr/bin/env sh
# Tests scripts/kluster-env.sh: sources it under different environments in a
# subshell and asserts each name it defines, the release name for the default
# namespace and for a story's, the trust domain override, the refusal of an
# empty namespace, and require_tool.
#
#   scripts/test-kluster-env.sh
set -eu
cd "$(dirname "$0")/.."

root="$(pwd)"
failures=0

# expect <name> <want> <got>
expect() {
  if [ "$2" = "$3" ]; then
    echo "ok   $1"
  else
    echo "FAIL $1: want '$2', got '$3'" >&2
    failures=$((failures + 1))
  fi
}

# value <variable> [VAR=value ...] — the variable's value after sourcing the
# file with only the given variables set.
value() {
  var="$1"
  shift
  env -i PATH="${PATH}" "$@" sh -c ". '${root}/scripts/kluster-env.sh' && printf '%s' \"\${${var}}\""
}

ns_default="FLAI_KLUSTER_NAMESPACE=signet"
ns_story="FLAI_KLUSTER_NAMESPACE=s-0035"
tag="FLAI_KLUSTER_TAG=s-0035-0123456789ab"

expect "namespace" "s-0035" "$(value signet_namespace "${ns_story}" "${tag}")"
expect "image registry" "ghcr.io" "$(value signet_image_registry "${ns_story}" "${tag}")"
expect "image repository" "bytepunx/signetd" "$(value signet_image_repository "${ns_story}" "${tag}")"
expect "image tag" "s-0035-0123456789ab" "$(value signet_image_tag "${ns_story}" "${tag}")"
expect "image" "ghcr.io/bytepunx/signetd:s-0035-0123456789ab" "$(value signet_image "${ns_story}" "${tag}")"
expect "release, default namespace" "signet" "$(value signet_release "${ns_default}" "${tag}")"
expect "release, story namespace" "signet-s-0035" "$(value signet_release "${ns_story}" "${tag}")"
expect "chart" "server/deploy/helm/signet" "$(value signet_chart "${ns_story}" "${tag}")"
expect "secret" "signet-secrets" "$(value signet_secret "${ns_story}" "${tag}")"
expect "master key secret" "signet-master-key" "$(value signet_master_key_secret "${ns_story}" "${tag}")"
expect "trust domain, default" "dev.cluster.local" "$(value signet_trust_domain "${ns_story}" "${tag}")"
expect "trust domain, override" "example.org" "$(value signet_trust_domain "${ns_story}" "${tag}" SIGNET_KLUSTER_TRUST_DOMAIN=example.org)"

# An empty or unset namespace is refused with exit 2.
for env_arg in "FLAI_KLUSTER_NAMESPACE=" "UNRELATED=1"; do
  set +e
  env -i PATH="${PATH}" "${env_arg}" sh -c ". '${root}/scripts/kluster-env.sh'" >/dev/null 2>"${TMPDIR:-/tmp}/kluster-env-test.err"
  code=$?
  set -e
  expect "empty namespace (${env_arg}) exits 2" "2" "${code}"
  if grep -q FLAI_KLUSTER_NAMESPACE "${TMPDIR:-/tmp}/kluster-env-test.err"; then
    echo "ok   empty namespace (${env_arg}) names the variable"
  else
    echo "FAIL empty namespace (${env_arg}) does not name FLAI_KLUSTER_NAMESPACE" >&2
    failures=$((failures + 1))
  fi
done
rm -f "${TMPDIR:-/tmp}/kluster-env-test.err"

# require_tool exits 127 for a missing tool and 0 for a present one.
set +e
env -i PATH="${PATH}" "${ns_story}" sh -c ". '${root}/scripts/kluster-env.sh'; require_tool no-such-tool-xyz" >/dev/null 2>&1
code=$?
set -e
expect "require_tool missing exits 127" "127" "${code}"
set +e
env -i PATH="${PATH}" "${ns_story}" sh -c ". '${root}/scripts/kluster-env.sh'; require_tool sh" >/dev/null 2>&1
code=$?
set -e
expect "require_tool present exits 0" "0" "${code}"

if [ "${failures}" -gt 0 ]; then
  echo "test-kluster-env.sh: ${failures} failed" >&2
  exit 1
fi
echo "test-kluster-env.sh: all passed"
