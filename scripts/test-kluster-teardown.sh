#!/usr/bin/env sh
# Tests scripts/kluster-teardown.sh without a cluster: fake `helm` and `kubectl`
# first on PATH record every call. `helm status` succeeds for the releases named
# in FAKE_RELEASES, and `kubectl get` lists the objects in FAKE_OBJECTS. Asserts
# the uninstall of an existing release, the exit 0 of an absent one, the removal
# of a leftover ClusterRole, that the default namespace and a story namespace
# name different releases, and the refusals.
#
#   scripts/test-kluster-teardown.sh
set -eu
cd "$(dirname "$0")/.."

root="$(pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin"

cat >"${work}/bin/helm" <<'EOF'
#!/usr/bin/env sh
echo "helm $*" >>"${FAKE_LOG}"
case "$1" in
  status)
    for release in ${FAKE_RELEASES:-}; do
      [ "${release}" = "$2" ] && exit 0
    done
    exit 1
    ;;
  uninstall) ;;
  *) echo "fake helm: unexpected call: $*" >&2; exit 2 ;;
esac
EOF
cat >"${work}/bin/kubectl" <<'EOF'
#!/usr/bin/env sh
echo "kubectl $*" >>"${FAKE_LOG}"
case "$1" in
  get) printf '%s\n' ${FAKE_OBJECTS:-} ;;
  delete) ;;
  *) echo "fake kubectl: unexpected call: $*" >&2; exit 2 ;;
esac
EOF
chmod +x "${work}/bin/helm" "${work}/bin/kubectl"

failures=0

ok() { echo "ok   $1"; }
fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# run <namespace> [VAR=value ...] — runs the script with only the given
# variables set; leaves the exit code in $code, the log in ${work}/log and the
# output in ${work}/out.
run() {
  namespace="$1"
  shift
  : >"${work}/log"
  set +e
  env -i PATH="${work}/bin:${PATH}" FAKE_LOG="${work}/log" KUBECONFIG=/tmp/kubeconfig \
    FLAI_KLUSTER_NAMESPACE="${namespace}" "$@" \
    "${root}/scripts/kluster-teardown.sh" >"${work}/out" 2>&1
  code=$?
  set -e
}

# expect_log <name> <line>: the log holds the line exactly.
expect_log() {
  if grep -qx -- "$2" "${work}/log"; then ok "$1"; else
    fail "$1: log lacks '$2'"
    cat "${work}/log" >&2
  fi
}

# expect_no_log <name> <pattern>: no log line matches the pattern.
expect_no_log() {
  if grep -q -- "$2" "${work}/log"; then
    fail "$1: log has '$2'"
    cat "${work}/log" >&2
  else ok "$1"; fi
}

run s-0035 FAKE_RELEASES="signet signet-s-0035"
[ "${code}" -eq 0 ] && ok "existing release: exit 0" || fail "existing release: exit ${code}"
expect_log "story namespace uninstalls its own release" "helm uninstall signet-s-0035 --namespace s-0035 --wait"
expect_no_log "story namespace leaves the default release" "helm uninstall signet --namespace"

run signet FAKE_RELEASES="signet signet-s-0035"
[ "${code}" -eq 0 ] && ok "default namespace: exit 0" || fail "default namespace: exit ${code}"
expect_log "default namespace uninstalls release signet" "helm uninstall signet --namespace signet --wait"
expect_no_log "default namespace leaves the story release" "signet-s-0035"

run s-0035 FAKE_RELEASES=""
[ "${code}" -eq 0 ] && ok "absent release: exit 0" || fail "absent release: exit ${code}"
expect_no_log "absent release is not uninstalled" "helm uninstall"
grep -q "already gone" "${work}/out" && ok "absent release says so" || fail "absent release does not say it is gone"

run s-0035 FAKE_RELEASES="" \
  FAKE_OBJECTS="clusterrole.rbac.authorization.k8s.io/signet-s-0035-tokenreview clusterrolebinding.rbac.authorization.k8s.io/signet-s-0035-tokenreview clusterrole.rbac.authorization.k8s.io/signet-tokenreview clusterrole.rbac.authorization.k8s.io/other"
[ "${code}" -eq 0 ] && ok "leftover objects: exit 0" || fail "leftover objects: exit ${code}"
expect_log "leftover ClusterRole is deleted" "kubectl delete clusterrole.rbac.authorization.k8s.io/signet-s-0035-tokenreview --ignore-not-found"
expect_log "leftover ClusterRoleBinding is deleted" "kubectl delete clusterrolebinding.rbac.authorization.k8s.io/signet-s-0035-tokenreview --ignore-not-found"
expect_no_log "the default namespace's ClusterRole is kept" "delete clusterrole.rbac.authorization.k8s.io/signet-tokenreview"
expect_no_log "an unrelated ClusterRole is kept" "other"

run s-0035 FAKE_RELEASES="signet-s-0035" FAKE_OBJECTS=""
expect_no_log "no leftover: nothing is deleted" "kubectl delete"

# Refusals.
run ""
[ "${code}" -eq 2 ] && ok "empty namespace: exit 2" || fail "empty namespace: exit ${code}"
grep -q FLAI_KLUSTER_NAMESPACE "${work}/out" && ok "empty namespace names the variable" || fail "empty namespace does not name the variable"

: >"${work}/log"
set +e
env -i PATH="${work}/bin:${PATH}" FAKE_LOG="${work}/log" FLAI_KLUSTER_NAMESPACE=s-0035 \
  "${root}/scripts/kluster-teardown.sh" >"${work}/out" 2>&1
code=$?
set -e
[ "${code}" -eq 2 ] && ok "no KUBECONFIG: exit 2" || fail "no KUBECONFIG: exit ${code}"
grep -q KUBECONFIG "${work}/out" && ok "no KUBECONFIG names the variable" || fail "no KUBECONFIG does not name the variable"

# A missing tool exits 127: PATH holds only the fake kubectl and the shell tools.
mkdir "${work}/nohelm"
ln -s "${work}/bin/kubectl" "${work}/nohelm/kubectl"
for tool in sh env dirname cd cat grep; do
  src="$(command -v "${tool}" 2>/dev/null || true)"
  case "${src}" in /*) ln -sf "${src}" "${work}/nohelm/${tool}" ;; esac
done
set +e
env -i PATH="${work}/nohelm" FAKE_LOG="${work}/log" KUBECONFIG=/tmp/kubeconfig FLAI_KLUSTER_NAMESPACE=s-0035 \
  "${root}/scripts/kluster-teardown.sh" >"${work}/out" 2>&1
code=$?
set -e
[ "${code}" -eq 127 ] && ok "no helm: exit 127" || fail "no helm: exit ${code}"
grep -q "helm is required" "${work}/out" && ok "no helm names the tool" || fail "no helm does not name the tool"

if [ "${failures}" -gt 0 ]; then
  echo "test-kluster-teardown.sh: ${failures} failed" >&2
  exit 1
fi
echo "test-kluster-teardown.sh: all passed"
