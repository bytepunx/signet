#!/usr/bin/env sh
# Tests scripts/buf-generate.sh without Docker, a network, or the BSR: a copy of
# the script runs in a throwaway repository with a fake `docker` first on PATH.
# The fake records each call, so a call is a request to the BSR for the remote
# plugins, and writes one stub made from the schema. FAKE_RATE_LIMITED=N makes
# the first N calls fail as the BSR rate limit does; FAKE_OTHER_ERROR=1 makes
# every call fail otherwise. Asserts that unchanged inputs are served from a
# cache the worktrees share, that a changed input generates again, and that the
# rate limit, and nothing else, is retried. This is I-0007 and I-0005: every run
# asked the BSR, anonymously, and one rate-limit answer failed it.
#
#   scripts/test-buf-generate.sh
set -eu
cd "$(dirname "$0")/.."

root="$(pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin"

# The fixtures are repositories of their own, whatever the caller's git state.
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE GIT_OBJECT_DIRECTORY
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1

cat >"${work}/bin/docker" <<'EOF'
#!/usr/bin/env sh
set -eu
echo "$*" >>"${FAKE_DOCKER_LOG}"
mount=""
workdir=""
output=""
generate=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    -v) mount="${2%:/repo}"; shift ;;
    -w) workdir="$2"; shift ;;
    generate) generate=1 ;;
    --output | -o) output="$2"; shift ;;
  esac
  shift
done
if [ -z "${mount}" ] || [ -z "${workdir}" ] || [ -z "${generate}" ]; then
  echo "fake docker: unexpected call" >&2
  exit 2
fi
if [ "${FAKE_OTHER_ERROR:-}" = "1" ]; then
  echo "Failure: plugin not found" >&2
  exit 7
fi
if [ "$(wc -l <"${FAKE_DOCKER_LOG}")" -le "${FAKE_RATE_LIMITED:-0}" ]; then
  echo "Failure: resource_exhausted: too many requests" >&2
  exit 1
fi
base="${mount}${workdir#/repo}"
case "${output}" in
  "") ;;
  /repo/*) base="${mount}${output#/repo}" ;;
  *) base="${base}/${output}" ;;
esac
mkdir -p "${base}/gen"
{
  echo "generated"
  find "${mount}/proto" -type f | LC_ALL=C sort | xargs cat
} >"${base}/gen/stub.txt"
EOF
chmod +x "${work}/bin/docker"

failures=0
fixtures=0

# fixture — a fresh committed repository holding the script, a schema, and a
# component named comp; sets repo, gen (its script), and an empty call log.
fixture() {
  fixtures=$((fixtures + 1))
  repo="${work}/repo${fixtures}"
  gen="${repo}/scripts/buf-generate.sh"
  log="${work}/log${fixtures}"
  : >"${log}"
  : >"${work}/out"
  mkdir -p "${repo}/scripts" "${repo}/proto/proto/signet/v1" "${repo}/comp"
  cp "${root}/scripts/buf-generate.sh" "${gen}"
  printf 'version: v2\nmodules:\n  - path: proto\n' >"${repo}/proto/buf.yaml"
  printf 'syntax = "proto3";\npackage signet.v1;\n' >"${repo}/proto/proto/signet/v1/a.proto"
  cat >"${repo}/comp/buf.gen.yaml" <<'EOF'
version: v2
plugins:
  - remote: buf.build/protocolbuffers/go:v1.0.0
    out: gen
# The schema is the one in this repository.
inputs:
  - directory: ../proto/proto
EOF
  printf '.cache/\ncomp/gen/\n' >"${repo}/.gitignore"
  git -C "${repo}" init -q
  git -C "${repo}" add -A
  git -C "${repo}" -c user.name=test -c user.email=test@example.invalid commit -q -m fixture
}

# run [VAR=value ...] <script> [args] — runs it with only the given BUF_*
# variables set; sets status and writes its output to ${work}/out.
run() {
  status=0
  env -u BUF_TOKEN -u BUF_GENERATE_ATTEMPTS -u BUF_GENERATE_RETRY_WAIT -u BUF_GENERATE_NO_CACHE \
    PATH="${work}/bin:${PATH}" FAKE_DOCKER_LOG="${log}" "$@" >"${work}/out" 2>&1 || status=$?
}

# The assertions set why and return non-zero on a mismatch.
expect_ok() {
  [ "${status}" -eq 0 ] || { why="the script exited ${status}"; return 1; }
}

expect_status() {
  [ "${status}" -eq "$1" ] || { why="expected exit status $1, got ${status}"; return 1; }
}

expect_calls() {
  calls="$(wc -l <"${log}" | tr -d ' ')"
  [ "${calls}" -eq "$1" ] || { why="expected $1 docker call(s), got ${calls}"; return 1; }
}

expect_output() {
  grep -q -- "$1" "${work}/out" || { why="the output does not say '$1'"; return 1; }
}

# expect_stub [checkout] — comp/gen/stub.txt matches the checkout's schema.
expect_stub() {
  checkout="${1:-${repo}}"
  {
    echo "generated"
    find "${checkout}/proto" -type f | LC_ALL=C sort | xargs cat
  } >"${work}/want"
  cmp -s "${work}/want" "${checkout}/comp/gen/stub.txt" ||
    { why="${checkout}/comp/gen/stub.txt is missing or not the schema's output"; return 1; }
}

first_run_generates() {
  run "${gen}" comp
  expect_ok && expect_calls 1 && expect_stub || return 1
  [ -z "$(find "${repo}/.cache" -name stub.txt)" ] || { why="generated files were left under .cache"; return 1; }
}

unchanged_inputs_are_cached() {
  run "${gen}" comp
  rm -rf "${repo}/comp/gen"
  run "${gen}" comp
  expect_ok && expect_calls 1 && expect_stub
}

cache_hit_restores_an_edited_stub() {
  run "${gen}" comp
  echo "edited by hand" >"${repo}/comp/gen/stub.txt"
  run "${gen}" comp
  expect_ok && expect_calls 1 && expect_stub
}

# changed <command> — generate, generate again from the cache, change an input
# with the command (run in the repository), and expect one more call.
changed() {
  run "${gen}" comp
  run "${gen}" comp
  expect_calls 1 || return 1
  (cd "${repo}" && eval "$1")
  run "${gen}" comp
  expect_ok && expect_calls 2 && expect_stub
}

changed_proto_generates() {
  changed 'echo "message B {}" >>proto/proto/signet/v1/a.proto'
}

added_proto_generates() {
  changed 'echo "syntax = \"proto3\";" >proto/proto/signet/v1/b.proto'
}

renamed_proto_generates() {
  changed 'mv proto/proto/signet/v1/a.proto proto/proto/signet/v1/c.proto'
}

changed_template_generates() {
  changed 'sed -i.bak "s/v1.0.0/v1.0.1/" comp/buf.gen.yaml && rm comp/buf.gen.yaml.bak'
}

changed_module_config_generates() {
  changed 'echo "# changed" >>proto/buf.yaml'
}

changed_arguments_generate() {
  run "${gen}" comp
  run "${gen}" comp --template buf.gen.yaml
  expect_ok && expect_calls 2 || return 1
  run "${gen}" comp --template buf.gen.yaml
  expect_ok && expect_calls 2 && expect_stub
}

changed_named_template_generates() {
  cp "${repo}/comp/buf.gen.yaml" "${repo}/comp/other.gen.yaml"
  run "${gen}" comp --template other.gen.yaml
  run "${gen}" comp --template other.gen.yaml
  expect_calls 1 || return 1
  echo "# changed" >>"${repo}/comp/other.gen.yaml"
  run "${gen}" comp --template other.gen.yaml
  expect_ok && expect_calls 2
}

other_arguments_are_never_cached() {
  run "${gen}" comp --clean
  run "${gen}" comp --clean
  expect_ok && expect_calls 2
}

other_inputs_are_never_cached() {
  sed -i.bak 's|directory: ../proto/proto|directory: proto|' "${repo}/comp/buf.gen.yaml"
  rm "${repo}/comp/buf.gen.yaml.bak"
  run "${gen}" comp
  run "${gen}" comp
  expect_ok && expect_calls 2
}

outputs_outside_the_component_are_never_cached() {
  sed -i.bak 's|out: gen|out: ../elsewhere|' "${repo}/comp/buf.gen.yaml"
  rm "${repo}/comp/buf.gen.yaml.bak"
  run "${gen}" comp
  run "${gen}" comp
  expect_ok && expect_calls 2
}

worktrees_share_the_cache() {
  run "${gen}" comp
  git -C "${repo}" worktree add -q "${repo}-worktree" 2>/dev/null
  run "${repo}-worktree/scripts/buf-generate.sh" comp
  expect_ok && expect_calls 1 && expect_stub "${repo}-worktree"
}

failed_generate_stores_nothing() {
  run FAKE_OTHER_ERROR=1 "${gen}" comp
  run "${gen}" comp
  expect_ok && expect_calls 2 && expect_stub
}

rate_limit_is_retried() {
  run FAKE_RATE_LIMITED=2 BUF_GENERATE_RETRY_WAIT=0 "${gen}" comp
  expect_ok && expect_calls 3 && expect_stub
}

lasting_rate_limit_fails_with_a_hint() {
  run FAKE_RATE_LIMITED=99 BUF_GENERATE_RETRY_WAIT=0 "${gen}" comp
  expect_status 1 && expect_calls 3 &&
    expect_output "resource_exhausted" && expect_output "BUF_TOKEN" && expect_output "BSR_AUTH_TOKEN"
}

attempts_are_configurable() {
  run FAKE_RATE_LIMITED=99 BUF_GENERATE_ATTEMPTS=2 BUF_GENERATE_RETRY_WAIT=0 "${gen}" comp
  expect_status 1 && expect_calls 2 && expect_output "BUF_TOKEN"
}

other_errors_are_not_retried() {
  run FAKE_OTHER_ERROR=1 BUF_GENERATE_RETRY_WAIT=0 "${gen}" comp
  expect_status 7 && expect_calls 1 && expect_output "Failure: plugin not found"
}

no_cache_always_generates() {
  run "${gen}" comp
  run BUF_GENERATE_NO_CACHE=1 "${gen}" comp
  run BUF_GENERATE_NO_CACHE=1 "${gen}" comp
  expect_ok && expect_calls 3 && expect_stub
}

no_cache_stores_nothing() {
  run BUF_GENERATE_NO_CACHE=1 "${gen}" comp
  run "${gen}" comp
  run "${gen}" comp
  expect_ok && expect_calls 2
}

token_is_passed_by_name_only() {
  run BUF_TOKEN=not-a-real-token "${gen}" comp
  expect_ok && expect_calls 1 || return 1
  grep -q -- "-e BUF_TOKEN" "${log}" || { why="docker was not given BUF_TOKEN"; return 1; }
  ! grep -q "not-a-real-token" "${log}" "${work}/out" || { why="the token's value was printed or passed as an argument"; return 1; }
}

# check <name> <function> — runs one case in a fresh fixture.
check() {
  fixture
  why=""
  if "$2"; then
    echo "ok   $1"
  else
    echo "FAIL $1: ${why}" >&2
    sed 's/^/     /' "${work}/out" >&2
    failures=$((failures + 1))
  fi
}

check "first run: generates through docker" first_run_generates
check "unchanged inputs: served from the cache" unchanged_inputs_are_cached
check "cache hit: restores an edited stub" cache_hit_restores_an_edited_stub
check "changed .proto: generates again" changed_proto_generates
check "added .proto: generates again" added_proto_generates
check "renamed .proto: generates again" renamed_proto_generates
check "changed buf.gen.yaml: generates again" changed_template_generates
check "changed proto/buf.yaml: generates again" changed_module_config_generates
check "changed arguments: generates again" changed_arguments_generate
check "changed --template file: generates again" changed_named_template_generates
check "other arguments: never cached" other_arguments_are_never_cached
check "other inputs than ../proto/proto: never cached" other_inputs_are_never_cached
check "out: outside the component: never cached" outputs_outside_the_component_are_never_cached
check "worktree: shares the cache" worktrees_share_the_cache
check "failed generate: stores nothing" failed_generate_stores_nothing
check "rate limit twice: retried until it generates" rate_limit_is_retried
check "lasting rate limit: fails and names BUF_TOKEN" lasting_rate_limit_fails_with_a_hint
check "BUF_GENERATE_ATTEMPTS: bounds the calls" attempts_are_configurable
check "other error: not retried, exit status kept" other_errors_are_not_retried
check "BUF_GENERATE_NO_CACHE=1: always generates" no_cache_always_generates
check "BUF_GENERATE_NO_CACHE=1: stores nothing" no_cache_stores_nothing
check "BUF_TOKEN: passed by name, never printed" token_is_passed_by_name_only

if [ "${failures}" -gt 0 ]; then
  echo "test-buf-generate.sh: ${failures} failed" >&2
  exit 1
fi
echo "test-buf-generate.sh: all passed"
