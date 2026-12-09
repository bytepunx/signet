#!/usr/bin/env sh
# Check that signet in the kluster namespace answers: the manifest's `checks`
# command. flai runs it in the checkout being checked, after a deploy that
# passed at its head, with FLAI_KLUSTER_NAMESPACE and KUBECONFIG in the
# environment.
#
#   scripts/kluster-checks.sh
#
# What it does, in order:
#
#   1. runs `helm test` on the namespace's release: the chart's test pod
#      connects to the workload port
#   2. builds the signet CLI of this checkout (the `signet` target of
#      server/Dockerfile), so the host needs no Go
#   3. makes a token for the namespace's signet-admin ServiceAccount
#   4. forwards a free local port to the admin port of the release
#   5. runs `signet repo list` through it, which fails when the call is refused
#      or signet cannot be reached. It reads and changes nothing
#
# A failure prints the failing command's output, then a line
# "FAILED at [n/5] <step>: <cause>". The token is kept in a file that only the
# caller can read, is never printed, and is removed with the port-forward on
# every exit.
#
# Exit codes: 0 signet answered; 1 a step failed; 2 a variable is missing or an
# option is unknown; 127 a tool is missing.
#
# Settings, each from the environment:
#
#   SIGNET_KLUSTER_FORWARD_ATTEMPTS  polls for the port-forward (default 30)
#   SIGNET_KLUSTER_POLL_SECONDS      seconds between those polls (default 1)
#   SIGNET_KLUSTER_CALL_TIMEOUT      seconds the admin call may take (default 60)
#
# Names come from scripts/kluster-env.sh.
set -eu
script_dir="$(cd "$(dirname "$0")" && pwd)"
cd "${script_dir}/.."

if [ $# -gt 0 ]; then
  echo "kluster-checks.sh: unknown option $1; it takes none" >&2
  exit 2
fi
if [ -z "${FLAI_KLUSTER_NAMESPACE:-}" ]; then
  echo "kluster-checks.sh: FLAI_KLUSTER_NAMESPACE is not set: flai sets it only for a checks run of a namespace deployed at the checkout's head. Deploy it first (flai kluster deploy S-nnnn), then run the checks again" >&2
  exit 2
fi
. "${script_dir}/kluster-env.sh"

require_tool helm
require_tool kubectl
require_tool docker
require_tool timeout
if [ -z "${KUBECONFIG:-}" ]; then
  echo "kluster-checks.sh: KUBECONFIG is required: flai sets it for a checks run" >&2
  exit 2
fi

forward_attempts="${SIGNET_KLUSTER_FORWARD_ATTEMPTS:-30}"
poll_seconds="${SIGNET_KLUSTER_POLL_SECONDS:-1}"
call_timeout="${SIGNET_KLUSTER_CALL_TIMEOUT:-60}"

umask 077
tmp="$(mktemp -d)"
container=""
forward_pid=""
cleanup() {
  if [ -n "${forward_pid}" ]; then
    kill "${forward_pid}" 2>/dev/null || true
    wait "${forward_pid}" 2>/dev/null || true
  fi
  if [ -n "${container}" ]; then
    docker rm "${container}" >/dev/null 2>&1 || true
  fi
  rm -rf "${tmp}"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

step_number=0
step_name=""

# step <name> <detail>: start the next step.
step() {
  step_number=$((step_number + 1))
  step_name="$1"
  echo "kluster-checks.sh: [${step_number}/5] ${step_name}: $2"
}

# fail <cause>: report the step that failed and why, and stop.
fail() {
  echo "kluster-checks.sh: FAILED at [${step_number}/5] ${step_name}: $1" >&2
  exit 1
}

# show <file>: the end of a failing command's output.
show() {
  tail -n 40 "$1" >&2
}

# cause <file>: the last line of a command's output that is not blank.
cause() {
  grep -v '^[[:space:]]*$' "$1" | tail -n 1
}

step "helm test" "release ${signet_release} in namespace ${signet_namespace}"
# No --logs: the chart deletes a test pod that succeeded, and helm then fails
# reading its log. A failed pod is kept, so its log is read here.
status=0
helm test "${signet_release}" --namespace "${signet_namespace}" --timeout 5m \
  >"${tmp}/helm" 2>"${tmp}/helm.err" || status=$?
# helm ends its report with the chart's install notes, which would bury the
# cause in the log, so they are left out.
sed '/^NOTES:/,$d' "${tmp}/helm"
if [ "${status}" -ne 0 ]; then
  show "${tmp}/helm.err"
  echo "kluster-checks.sh: the test pod's log:" >&2
  kubectl logs "${signet_release}-test-connection" --namespace "${signet_namespace}" >&2 || true
  fail "$(cause "${tmp}/helm.err")"
fi

step "build of the signet CLI" "the signet target of server/Dockerfile"
if ! image="$(docker build --quiet --target signet server 2>"${tmp}/build")"; then
  show "${tmp}/build"
  fail "$(cause "${tmp}/build")"
fi
if ! container="$(docker create "${image}" 2>"${tmp}/build")"; then
  show "${tmp}/build"
  fail "$(cause "${tmp}/build")"
fi
if ! docker cp "${container}:/signet" "${tmp}/signet" >"${tmp}/build" 2>&1; then
  show "${tmp}/build"
  fail "$(cause "${tmp}/build")"
fi

step "token for signet-admin" "ServiceAccount signet-admin in ${signet_namespace}, audience signet"
if ! kubectl create token signet-admin --namespace "${signet_namespace}" --audience signet --duration 10m \
  >"${tmp}/token" 2>"${tmp}/token.err"; then
  show "${tmp}/token.err"
  fail "$(cause "${tmp}/token.err")"
fi

step "port-forward to the admin port" "deployment/${signet_release}, port 8444"
: >"${tmp}/forward" # made here, so the first poll finds it
kubectl port-forward --namespace "${signet_namespace}" "deployment/${signet_release}" :8444 \
  >"${tmp}/forward" 2>&1 &
forward_pid=$!
attempt=0
while :; do
  port="$(sed -n 's/^Forwarding from 127\.0\.0\.1:\([0-9][0-9]*\) .*/\1/p' "${tmp}/forward" | head -n 1)"
  [ -z "${port}" ] || break
  if ! kill -0 "${forward_pid}" 2>/dev/null; then
    show "${tmp}/forward"
    fail "kubectl port-forward exited: $(cause "${tmp}/forward")"
  fi
  attempt=$((attempt + 1))
  if [ "${attempt}" -ge "${forward_attempts}" ]; then
    show "${tmp}/forward"
    fail "no 'Forwarding from' line after ${attempt} checks"
  fi
  sleep "${poll_seconds}"
done

step "signet-admin call" "signet repo list through localhost:${port}"
status=0
timeout "${call_timeout}" "${tmp}/signet" repo list --server "localhost:${port}" --token-file "${tmp}/token" \
  >"${tmp}/call" 2>&1 || status=$?
if [ "${status}" -ne 0 ]; then
  show "${tmp}/call"
  echo "kluster-checks.sh: the port-forward's output:" >&2
  show "${tmp}/forward"
  if [ "${status}" -eq 124 ]; then
    fail "no answer after ${call_timeout} seconds"
  fi
  fail "the call was refused or signet was not reached: $(cause "${tmp}/call")"
fi
cat "${tmp}/call"

echo "kluster-checks.sh: passed: signet in ${signet_namespace} answered signet-admin"
