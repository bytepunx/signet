#!/usr/bin/env sh
# Tests scripts/kluster-checks.sh without a cluster, Docker, or network: fake
# `helm`, `kubectl`, and `docker` first on PATH record every call, and the fake
# `docker cp` hands the script a fake `signet` CLI. Asserts a passing run in a
# story's namespace and the default one, a failure at each of the five steps
# with the step and the cause named and no later step run, that the token never
# reaches the output, that the port-forward is stopped, and the refusals.
#
#   scripts/test-kluster-checks.sh
set -eu
cd "$(dirname "$0")/.."

root="$(pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin"
token="fake-token-6f1c2b"

cat >"${work}/bin/helm" <<'EOF'
#!/usr/bin/env sh
echo "helm $*" >>"${FAKE_LOG}"
phase=Succeeded
[ -z "${FAKE_HELM_FAILS:-}" ] || phase=Failed
# helm prints the release's state, then the chart's install notes.
printf 'TEST SUITE: %s-test-connection\nPhase: %s\nNOTES:\nfake install notes\n' "$2" "${phase}"
if [ -n "${FAKE_HELM_FAILS:-}" ]; then
  echo "Error: 1 error occurred: * pod $2-test-connection failed" >&2
  exit 1
fi
EOF
cat >"${work}/bin/kubectl" <<'EOF'
#!/usr/bin/env sh
echo "kubectl $*" >>"${FAKE_LOG}"
case "$1" in
  logs) echo "fake pod log: Checking signet gRPC port" ;;
  create)
    if [ -n "${FAKE_TOKEN_FAILS:-}" ]; then
      echo 'error: serviceaccounts "signet-admin" not found' >&2
      exit 1
    fi
    echo "${FAKE_TOKEN}"
    ;;
  port-forward)
    echo "$$" >"${FAKE_FORWARD_PID}"
    case "${FAKE_FORWARD:-ok}" in
      exits) echo "error: unable to forward port because pod is not running" >&2; exit 1 ;;
      silent) exec sleep 30 ;;
      *)
        echo "Forwarding from 127.0.0.1:54321 -> 8444"
        echo "Forwarding from [::1]:54321 -> 8444"
        exec sleep 30
        ;;
    esac
    ;;
  *) echo "fake kubectl: unexpected call: $*" >&2; exit 2 ;;
esac
EOF
cat >"${work}/bin/docker" <<'EOF'
#!/usr/bin/env sh
echo "docker $*" >>"${FAKE_LOG}"
case "$1" in
  build)
    if [ -n "${FAKE_BUILD_FAILS:-}" ]; then
      echo "ERROR: failed to solve: go build ./cmd/signet exit code: 1" >&2
      exit 1
    fi
    echo "sha256:fakeimage"
    ;;
  create) echo "fakecontainer" ;;
  cp)
    if [ -n "${FAKE_CP_FAILS:-}" ]; then
      echo "Error: Could not find the file /signet in container fakecontainer" >&2
      exit 1
    fi
    cp "${FAKE_SIGNET}" "$3"
    ;;
  rm) ;;
  *) echo "fake docker: unexpected call: $*" >&2; exit 2 ;;
esac
EOF
cat >"${work}/signet" <<'EOF'
#!/usr/bin/env sh
echo "signet $*" >>"${FAKE_LOG}"
while [ $# -gt 0 ]; do
  if [ "$1" = --token-file ]; then
    cat "$2" >"${FAKE_TOKEN_SEEN}"
    ls -l "$2" | cut -c1-10 >"${FAKE_TOKEN_MODE}"
  fi
  shift
done
case "${FAKE_SIGNET_MODE:-ok}" in
  refused) echo "Error: rpc error: code = PermissionDenied desc = not an admin" >&2; exit 1 ;;
  unreachable) echo "Error: rpc error: code = Unavailable desc = connection refused" >&2; exit 1 ;;
  hangs) exec sleep 30 ;;
  *) echo "No repositories registered." ;;
esac
EOF
chmod +x "${work}/bin/helm" "${work}/bin/kubectl" "${work}/bin/docker" "${work}/signet"

failures=0

ok() { echo "ok   $1"; }
fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# run <namespace> [VAR=value ...] — runs the script with only the given
# variables set; leaves the exit code in $code, the calls in ${work}/log and the
# output in ${work}/out.
run() {
  namespace="$1"
  shift
  : >"${work}/log"
  rm -f "${work}/forward.pid" "${work}/token.seen" "${work}/token.mode"
  set +e
  env -i PATH="${work}/bin:${PATH}" FAKE_LOG="${work}/log" FAKE_SIGNET="${work}/signet" \
    FAKE_TOKEN="${token}" FAKE_TOKEN_SEEN="${work}/token.seen" FAKE_TOKEN_MODE="${work}/token.mode" \
    FAKE_FORWARD_PID="${work}/forward.pid" SIGNET_KLUSTER_POLL_SECONDS=0.1 \
    KUBECONFIG=/tmp/kubeconfig FLAI_KLUSTER_NAMESPACE="${namespace}" "$@" \
    "${root}/scripts/kluster-checks.sh" >"${work}/out" 2>&1
  code=$?
  set -e
}

# expect_code <name> <code>
expect_code() {
  if [ "${code}" -eq "$2" ]; then ok "$1: exit $2"; else
    fail "$1: exit ${code}, want $2"
    cat "${work}/out" >&2
  fi
}

# expect_log <name> <pattern>: a call matches the pattern.
expect_log() {
  if grep -q -- "$2" "${work}/log"; then ok "$1"; else
    fail "$1: no call matches '$2'"
    cat "${work}/log" >&2
  fi
}

# expect_no_log <name> <pattern>: no call matches the pattern.
expect_no_log() {
  if grep -q -- "$2" "${work}/log"; then
    fail "$1: a call matches '$2'"
    cat "${work}/log" >&2
  else ok "$1"; fi
}

# expect_out <name> <pattern>: the output holds the pattern.
expect_out() {
  if grep -q -- "$2" "${work}/out"; then ok "$1"; else
    fail "$1: output lacks '$2'"
    cat "${work}/out" >&2
  fi
}

# expect_forward_stopped <name>: the port-forward the script started is gone.
expect_forward_stopped() {
  if [ ! -s "${work}/forward.pid" ]; then
    fail "$1: no port-forward was started"
  elif kill -0 "$(cat "${work}/forward.pid")" 2>/dev/null; then
    fail "$1: the port-forward still runs"
    kill "$(cat "${work}/forward.pid")" 2>/dev/null || true
  else ok "$1"; fi
}

# Passing runs.
run s-0035
expect_code "passing run" 0
expect_log "story namespace tests its own release" "^helm test signet-s-0035 --namespace s-0035 --timeout 5m$"
expect_log "the CLI is the checkout's signet target" "^docker build --quiet --target signet server$"
expect_log "the token is the namespace's signet-admin's" "^kubectl create token signet-admin --namespace s-0035 --audience signet "
expect_log "the forward is to the release's admin port" "^kubectl port-forward --namespace s-0035 deployment/signet-s-0035 :8444$"
expect_log "the admin call uses the forwarded port" "^signet repo list --server localhost:54321 --token-file "
expect_log "the container is removed" "^docker rm fakecontainer$"
expect_out "a passing run says so" "kluster-checks.sh: passed"
expect_out "the Helm test's result is shown" "Phase: Succeeded"
if grep -q "fake install notes" "${work}/out"; then fail "the chart's install notes are in the log"; else ok "the chart's install notes are left out"; fi
[ "$(cat "${work}/token.seen" 2>/dev/null)" = "${token}" ] && ok "the CLI reads the token from the file" || fail "the CLI did not get the token"
[ "$(cat "${work}/token.mode" 2>/dev/null)" = "-rw-------" ] && ok "the token file is its owner's alone" || fail "token file mode $(cat "${work}/token.mode" 2>/dev/null)"
if grep -q "${token}" "${work}/out" "${work}/log"; then fail "the token appears in the output or a command line"; else ok "the token is in no output or command line"; fi
expect_forward_stopped "a passing run stops the port-forward"

run signet
expect_code "default namespace" 0
expect_log "default namespace tests release signet" "^helm test signet --namespace signet --timeout 5m$"
expect_log "default namespace forwards to release signet" "^kubectl port-forward --namespace signet deployment/signet :8444$"

# A failure at each step names the step and the cause, and runs no later step.
run s-0035 FAKE_HELM_FAILS=1
expect_code "failing helm test" 1
expect_out "helm test: names step and cause" "FAILED at \[1/5\] helm test: Error: 1 error occurred: \* pod signet-s-0035-test-connection failed"
expect_out "helm test: shows the test pod's log" "fake pod log"
expect_out "helm test: shows the test's phase" "Phase: Failed"
expect_log "helm test: reads the test pod" "^kubectl logs signet-s-0035-test-connection --namespace s-0035$"
expect_no_log "helm test: builds nothing after it" "^docker "

run s-0035 FAKE_BUILD_FAILS=1
expect_code "failing build" 1
expect_out "build: names step and cause" "FAILED at \[2/5\] build of the signet CLI: ERROR: failed to solve"
expect_no_log "build: makes no token after it" "^kubectl create token"

run s-0035 FAKE_CP_FAILS=1
expect_code "failing copy" 1
expect_out "copy: names step and cause" "FAILED at \[2/5\] build of the signet CLI: Error: Could not find the file"
expect_log "copy: the container is still removed" "^docker rm fakecontainer$"

run s-0035 FAKE_TOKEN_FAILS=1
expect_code "failing token" 1
expect_out "token: names step and cause" 'FAILED at \[3/5\] token for signet-admin: error: serviceaccounts "signet-admin" not found'
expect_no_log "token: forwards nothing after it" "^kubectl port-forward"

run s-0035 FAKE_FORWARD=exits
expect_code "port-forward that exits" 1
expect_out "port-forward exit: names step and cause" "FAILED at \[4/5\] port-forward to the admin port: .*pod is not running"
expect_no_log "port-forward exit: makes no admin call" "^signet "

run s-0035 FAKE_FORWARD=silent SIGNET_KLUSTER_FORWARD_ATTEMPTS=3
expect_code "port-forward that never forwards" 1
expect_out "port-forward wait: names step and cause" "FAILED at \[4/5\] port-forward to the admin port: no 'Forwarding from' line after 3 checks"
expect_no_log "port-forward wait: makes no admin call" "^signet "
expect_forward_stopped "port-forward wait: the port-forward is stopped"

run s-0035 FAKE_SIGNET_MODE=refused
expect_code "refused admin call" 1
expect_out "refused: names step and cause" "FAILED at \[5/5\] signet-admin call: .*PermissionDenied"
expect_forward_stopped "refused: the port-forward is stopped"
if grep -q "kluster-checks.sh: passed" "${work}/out"; then fail "refused: says it passed"; else ok "refused: does not say it passed"; fi

run s-0035 FAKE_SIGNET_MODE=unreachable
expect_code "unreachable admin port" 1
expect_out "unreachable: names step and cause" "FAILED at \[5/5\] signet-admin call: .*Unavailable"

run s-0035 FAKE_SIGNET_MODE=hangs SIGNET_KLUSTER_CALL_TIMEOUT=1
expect_code "admin call that hangs" 1
expect_out "hang: names step and cause" "FAILED at \[5/5\] signet-admin call: no answer after 1 seconds"
expect_forward_stopped "hang: the port-forward is stopped"

# Refusals.
run ""
expect_code "no namespace" 2
expect_out "no namespace names the variable" "FLAI_KLUSTER_NAMESPACE"
expect_out "no namespace says how to get one" "flai kluster deploy"
expect_no_log "no namespace runs nothing" "."

run s-0035 KUBECONFIG=
expect_code "no KUBECONFIG" 2
expect_out "no KUBECONFIG names the variable" "KUBECONFIG"
expect_no_log "no KUBECONFIG runs nothing" "."

set +e
env -i PATH="${work}/bin:${PATH}" FAKE_LOG="${work}/log" KUBECONFIG=/tmp/kubeconfig FLAI_KLUSTER_NAMESPACE=s-0035 \
  "${root}/scripts/kluster-checks.sh" --nope >"${work}/out" 2>&1
code=$?
set -e
expect_code "unknown option" 2

# A missing tool exits 127: PATH holds the other fakes and the shell tools.
for missing in helm kubectl docker; do
  rm -rf "${work}/partial"
  mkdir "${work}/partial"
  for tool in helm kubectl docker; do
    [ "${tool}" = "${missing}" ] || ln -s "${work}/bin/${tool}" "${work}/partial/${tool}"
  done
  for tool in sh env dirname cat grep timeout; do
    src="$(command -v "${tool}" 2>/dev/null || true)"
    case "${src}" in /*) ln -sf "${src}" "${work}/partial/${tool}" ;; esac
  done
  set +e
  env -i PATH="${work}/partial" FAKE_LOG="${work}/log" KUBECONFIG=/tmp/kubeconfig FLAI_KLUSTER_NAMESPACE=s-0035 \
    "${root}/scripts/kluster-checks.sh" >"${work}/out" 2>&1
  code=$?
  set -e
  expect_code "no ${missing}" 127
  expect_out "no ${missing} names the tool" "${missing} is required"
done

if [ "${failures}" -gt 0 ]; then
  echo "test-kluster-checks.sh: ${failures} failed" >&2
  exit 1
fi
echo "test-kluster-checks.sh: all passed"
