#!/usr/bin/env sh
# Tests scripts/kluster-deploy.sh without a cluster: fake `helm` and `kubectl`
# first on PATH record every call. `kubectl get secret` answers from
# FAKE_SECRETS, and `kubectl create secret` keeps the files it was given.
# FAKE_API_ERROR makes every `kubectl` call fail with that text, as a cluster
# that cannot be reached does.
# Asserts, for the default namespace and for s-0035:
#
#   - the helm release name and the values, among them the admin allowlist
#     naming the namespace's own signet-admin ServiceAccount
#   - both secrets are made on a first run, with a 32-byte master key and a
#     64-hex-digit audit chain key, and neither is made on a second run
#   - --dry-run writes nothing to the cluster
#   - the unseal wait fails with the last log lines when the line is absent
#   - the refusals (no KUBECONFIG, no tag, no namespace, an unknown option)
#   - an API certificate kubectl does not trust (I-0020) stops the deploy before
#     anything is applied, naming the cause and the remedy; another API failure
#     stops it the same way, without that advice
#
# Then it replays the values of --dry-run through `helm template` in the pinned
# alpine/helm image, so a value the chart's values.schema.json rejects fails
# here, and checks that the rendered SIGNET_ADMIN_SUBJECTS names the admin
# ServiceAccount the chart makes. That part is skipped, saying so, when Docker or
# the image is missing.
#
#   scripts/test-kluster-deploy.sh
set -eu
cd "$(dirname "$0")/.."

root="$(pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin"

cat >"${work}/bin/helm" <<'EOF'
#!/usr/bin/env sh
echo "$*" >>"${FAKE_HELM_LOG}"
case "$1" in
  upgrade|template) ;;
  *) echo "fake helm: unexpected call: $*" >&2; exit 2 ;;
esac
EOF

cat >"${work}/bin/kubectl" <<'EOF'
#!/usr/bin/env sh
echo "$*" >>"${FAKE_KUBECTL_LOG}"
if [ -n "${FAKE_API_ERROR:-}" ]; then
  echo "${FAKE_API_ERROR}" >&2
  exit 1
fi
case "$1 $2" in
  "get --raw") echo '{"gitVersion": "v1.31.0"}' ;;
  "get secret")
    case " ${FAKE_SECRETS:-} " in
      *" $3 "*) echo "secret/$3" ;;
    esac
    ;;
  "create namespace") printf 'apiVersion: v1\nkind: Namespace\nmetadata:\n  name: %s\n' "$3" ;;
  "apply -f") [ -s "$3" ] || { echo "fake kubectl: empty manifest $3" >&2; exit 1; } ;;
  "create secret")
    name="$4"
    for arg in "$@"; do
      case "${arg}" in
        --from-file=*)
          pair="${arg#--from-file=}"
          cp "${pair#*=}" "${FAKE_FILES}/${name}.${pair%%=*}"
          ;;
      esac
    done
    ;;
  "rollout status") ;;
  "logs "*) printf '%s\n' "${FAKE_LOGS:-}" ;;
  *) echo "fake kubectl: unexpected call: $*" >&2; exit 2 ;;
esac
EOF
chmod +x "${work}/bin/helm" "${work}/bin/kubectl"

tag="s-0035-0123456789ab"
failures=0

# run <VAR=value ...> — runs the script with only the given variables, plus the
# fakes, with the arguments in ${args}; sets ${code} and leaves the output in
# ${work}/out and the recorded calls in ${work}/helm.log and kubectl.log.
args=""
run() {
  : >"${work}/helm.log"
  : >"${work}/kubectl.log"
  rm -rf "${work}/files"
  mkdir "${work}/files"
  set +e
  # shellcheck disable=SC2086
  env -i PATH="${work}/bin:${PATH}" TMPDIR="${work}" \
    FAKE_HELM_LOG="${work}/helm.log" FAKE_KUBECTL_LOG="${work}/kubectl.log" FAKE_FILES="${work}/files" \
    SIGNET_KLUSTER_POLL_SECONDS=0 SIGNET_KLUSTER_UNSEAL_ATTEMPTS=2 "$@" \
    "${root}/scripts/kluster-deploy.sh" ${args} >"${work}/out" 2>&1
  code=$?
  set -e
}

# story <VAR=value ...> — run with a complete environment for s-0035.
story() {
  run KUBECONFIG=/fake/kubeconfig FLAI_KLUSTER_NAMESPACE=s-0035 FLAI_KLUSTER_TAG="${tag}" \
    FAKE_LOGS="server: unsealed via Kubernetes Secret" "$@"
}

pass() { echo "ok   $1"; }
fail() { echo "FAIL $1" >&2; failures=$((failures + 1)); }

# has <name> <file> <fixed string>; lacks <name> <file> <fixed string>
has() { if grep -qF -- "$3" "$2"; then pass "$1"; else fail "$1: '$3' not in $2"; sed 's/^/    /' "$2" >&2; fi; }
lacks() { if grep -qF -- "$3" "$2"; then fail "$1: '$3' found in $2"; else pass "$1"; fi; }
code_is() { if [ "${code}" = "$2" ]; then pass "$1"; else fail "$1: exit ${code}, want $2"; sed 's/^/    /' "${work}/out" >&2; fi; }

# values_for <namespace> <image tag> — the --set arguments helm must get.
values_for() {
  echo "--set signet.trustDomain=dev.cluster.local --set signet.existingSecret=signet-secrets --set signet.spireSocket=unix:///run/spire/sockets/spire-agent.sock --set spire.socketHostPath=/run/spire/agent-sockets --set autoUnseal.enabled=true --set autoUnseal.secretName=signet-master-key --set cockroachdb.enabled=true --set admin.clusterAccess=true --set admin.tls.acknowledgeInsecure=true --set signet.adminSubjects=serviceaccount:$1:signet-admin --set image.registry=ghcr.io --set image.repository=bytepunx/signetd --set image.tag=$2 --set image.pullPolicy=Never"
}
values="$(values_for s-0035 "${tag}")"
default_values="$(values_for signet main-0123456789ab)"

# A story namespace, first run.
args=""
story
code_is "story, first run: exits 0" 0
has "story: helm upgrade --install with the release, chart, namespace, and values" "${work}/helm.log" \
  "upgrade --install signet-s-0035 server/deploy/helm/signet --namespace s-0035 --wait --timeout 10m ${values}"
has "story: namespace applied" "${work}/kubectl.log" "apply -f"
has "story: master key secret created" "${work}/kubectl.log" "create secret generic signet-master-key --namespace s-0035"
has "story: database secret created" "${work}/kubectl.log" "create secret generic signet-secrets --namespace s-0035"
has "story: waits for CockroachDB" "${work}/kubectl.log" "rollout status statefulset/signet-s-0035-cockroachdb --namespace s-0035"
has "story: waits for signetd" "${work}/kubectl.log" "rollout status deployment/signet-s-0035 --namespace s-0035"
has "story: connection string names the release's CockroachDB" "${work}/files/signet-secrets.SIGNET_DB_CONN_STRING" \
  "postgresql://root@signet-s-0035-cockroachdb.s-0035.svc.cluster.local:26257/signet?sslmode=disable"
if [ "$(wc -c <"${work}/files/signet-master-key.master.key" | tr -d ' ')" = "32" ]; then
  pass "story: master key is 32 bytes"
else
  fail "story: master key is not 32 bytes"
fi
if grep -qE '^[0-9a-f]{64}$' "${work}/files/signet-secrets.SIGNET_AUDIT_CHAIN_KEY"; then
  pass "story: audit chain key is 64 hex digits"
else
  fail "story: audit chain key is not 64 hex digits"
fi
has "story: prints the image" "${work}/out" "image:     ghcr.io/bytepunx/signetd:${tag}"
has "story: prints the workload name" "${work}/out" "workload:  signet-s-0035.s-0035.svc.cluster.local:8443"
has "story: prints the admin name" "${work}/out" "admin:     signet-s-0035.s-0035.svc.cluster.local:8444"

# A second run keeps both secrets.
story FAKE_SECRETS="signet-master-key signet-secrets"
code_is "story, second run: exits 0" 0
lacks "second run: no secret created" "${work}/kubectl.log" "create secret"
has "second run: helm upgrade again" "${work}/helm.log" "upgrade --install signet-s-0035"

# Only the master key exists: the database secret is still made.
story FAKE_SECRETS="signet-master-key"
lacks "master key exists: kept" "${work}/kubectl.log" "create secret generic signet-master-key"
has "master key exists: database secret made" "${work}/kubectl.log" "create secret generic signet-secrets"

# The default namespace keeps the release name signet.
run KUBECONFIG=/fake/kubeconfig FLAI_KLUSTER_NAMESPACE=signet FLAI_KLUSTER_TAG=main-0123456789ab \
  FAKE_LOGS="unsealed via Kubernetes Secret"
code_is "default namespace: exits 0" 0
has "default namespace: release signet, with its own signet-admin allowed" "${work}/helm.log" \
  "upgrade --install signet server/deploy/helm/signet --namespace signet --wait --timeout 10m ${default_values}"
has "default namespace: connection string" "${work}/files/signet-secrets.SIGNET_DB_CONN_STRING" \
  "postgresql://root@signet-cockroachdb.signet.svc.cluster.local:26257"

# --dry-run renders and writes nothing.
args="--dry-run"
story
code_is "dry run: exits 0" 0
has "dry run: helm template" "${work}/helm.log" "template signet-s-0035 server/deploy/helm/signet --namespace s-0035 ${values}"
lacks "dry run: no helm upgrade" "${work}/helm.log" "upgrade"
lacks "dry run: no apply" "${work}/kubectl.log" "apply"
lacks "dry run: no secret read" "${work}/kubectl.log" "get secret"
lacks "dry run: no secret created" "${work}/kubectl.log" "create secret generic"
lacks "dry run: no rollout wait" "${work}/kubectl.log" "rollout"
lacks "dry run: no API check" "${work}/kubectl.log" "get --raw"
cp "${work}/helm.log" "${work}/dry-run-story.log"
run KUBECONFIG=/fake/kubeconfig FLAI_KLUSTER_NAMESPACE=signet FLAI_KLUSTER_TAG=main-0123456789ab
has "dry run, default namespace: helm template" "${work}/helm.log" \
  "template signet server/deploy/helm/signet --namespace signet ${default_values}"
cp "${work}/helm.log" "${work}/dry-run-default.log"

# The unseal wait fails with the last log lines when the line never comes.
args=""
story FAKE_LOGS="listening on :8443"
code_is "no unseal line: exits 1" 1
has "no unseal line: names the line" "${work}/out" "unsealed via Kubernetes Secret"
has "no unseal line: shows the last log lines" "${work}/out" "listening on :8443"

# nothing_applied <name> — the deploy changed nothing and called no helm.
nothing_applied() {
  lacks "$1: no apply" "${work}/kubectl.log" "apply"
  lacks "$1: no secret read or made" "${work}/kubectl.log" "secret"
  if [ -s "${work}/helm.log" ]; then fail "$1: helm was called"; else pass "$1: no helm call"; fi
}

# I-0020: a kubeconfig that no longer matches the cluster.
untrusted="Unable to connect to the server: tls: failed to verify certificate: x509: certificate signed by unknown authority"
advice="the kubeconfig flai gave this job does not match the cluster"
story FAKE_API_ERROR="${untrusted}"
code_is "untrusted certificate: exits 1" 1
has "untrusted certificate: shows kubectl's error" "${work}/out" "${untrusted}"
has "untrusted certificate: names the cause" "${work}/out" "${advice}"
has "untrusted certificate: clears the change being deployed" "${work}/out" "The change being deployed is not the cause"
has "untrusted certificate: names the remedy" "${work}/out" "flai kluster up"
nothing_applied "untrusted certificate"
lacks "untrusted certificate: stops before step 1" "${work}/out" "[1/5]"

refused="The connection to the server 127.0.0.1:41154 was refused - did you specify the right host or port?"
story FAKE_API_ERROR="${refused}"
code_is "other API failure: exits 1" 1
has "other API failure: shows kubectl's error" "${work}/out" "${refused}"
lacks "other API failure: no certificate advice" "${work}/out" "${advice}"
nothing_applied "other API failure"

# Refusals.
run FLAI_KLUSTER_NAMESPACE=s-0035 FLAI_KLUSTER_TAG="${tag}"
code_is "no KUBECONFIG: exits 2" 2
has "no KUBECONFIG: names it" "${work}/out" "KUBECONFIG"
run KUBECONFIG=/fake/kubeconfig FLAI_KLUSTER_NAMESPACE=s-0035
code_is "no tag: exits 2" 2
has "no tag: names it" "${work}/out" "FLAI_KLUSTER_TAG"
run KUBECONFIG=/fake/kubeconfig FLAI_KLUSTER_TAG="${tag}"
code_is "no namespace: exits 2" 2
has "no namespace: names it" "${work}/out" "FLAI_KLUSTER_NAMESPACE"
args="--bogus"
story
code_is "unknown option: exits 2" 2
lacks "refusals call neither tool" "${work}/helm.log" "upgrade"

# Render the values for real, against the chart and its values.schema.json.
image="alpine/helm:3.17.0"
render() { # render <name> <recorded helm call file> <want image tag> <namespace>
  line="$(cat "$2")"
  rest="${line#template }"
  release="${rest%% *}"
  rest="${rest#"${release}" }"
  rest="${rest#server/deploy/helm/signet }"
  # shellcheck disable=SC2086
  if ! docker run --rm -v "${root}/server/deploy/helm/signet:/chart:ro" "${image}" \
    template "${release}" /chart ${rest} >"${work}/render" 2>"${work}/render.err"; then
    fail "$1: chart render failed"
    sed 's/^/    /' "${work}/render.err" >&2
    return
  fi
  pass "$1: chart renders against values.schema.json"
  has "$1: image pull policy Never" "${work}/render" "imagePullPolicy: Never"
  has "$1: image from the build" "${work}/render" "ghcr.io/bytepunx/signetd:$3"
  has "$1: admin listener rebound" "${work}/render" '"0.0.0.0:8444"'
  has "$1: CockroachDB rendered" "${work}/render" "kind: StatefulSet"
  # I-0021: without this the server refuses every admin command.
  subjects="$(sed -n 's/^ *SIGNET_ADMIN_SUBJECTS: *//p' "${work}/render")"
  if [ "${subjects}" = "\"serviceaccount:$4:signet-admin\"" ]; then
    pass "$1: only the namespace's signet-admin may administer"
  else
    fail "$1: SIGNET_ADMIN_SUBJECTS is ${subjects}, want \"serviceaccount:$4:signet-admin\""
  fi
  has "$1: the chart makes that ServiceAccount" "${work}/render" "  name: signet-admin"
}

if ! command -v docker >/dev/null 2>&1; then
  echo "skip chart render: docker is not on PATH"
elif ! docker image inspect "${image}" >/dev/null 2>&1 &&
  ! { command -v timeout >/dev/null 2>&1 && timeout 120 docker pull "${image}" >/dev/null 2>&1; }; then
  echo "skip chart render: ${image} is not present and could not be pulled in 120s"
else
  render "story namespace" "${work}/dry-run-story.log" "${tag}" s-0035
  render "default namespace" "${work}/dry-run-default.log" "main-0123456789ab" signet
fi

if [ "${failures}" -gt 0 ]; then
  echo "test-kluster-deploy.sh: ${failures} failed" >&2
  exit 1
fi
echo "test-kluster-deploy.sh: all passed"
