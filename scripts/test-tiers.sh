#!/usr/bin/env sh
# Tests which tiers of system-flow.yaml's `tests` a changed path selects, with
# the real `flai test` in a scratch repository: a copy of the manifest and of
# test.sh, and a fake at every other script, so nothing real runs. This is
# I-0025: with no `tests`, flai test on one markdown file ran the whole suite.
#
# A declared `tests` replaces that default tier, so a gap would go unnoticed.
# So it also fails when a script test.sh runs is no tier's command, when a
# tier's paths leave out its own command, and when a file in a sub-project does
# not select the tier of the sub-project's name.
#
# I-0022: flai keeps only the tail of a failing tier's output, so one tier over
# test.sh lost why a component failed behind what the later ones printed. The
# last case fails a component's script and makes the later ones noisy: the
# report must name that tier and hold the cause, and no tier may run test.sh.
#
# Needs flai on PATH; no Docker, no network.
#
#   scripts/test-tiers.sh              # system-flow.yaml
#   scripts/test-tiers.sh <manifest>   # another manifest
set -eu
manifest="${1:-}"
case "${manifest}" in
  "" | /*) ;;
  *) manifest="$(pwd)/${manifest}" ;;
esac
cd "$(dirname "$0")/.."
manifest="${manifest:-$(pwd)/system-flow.yaml}"

command -v flai >/dev/null 2>&1 || { echo "test-tiers: flai not found; install it (docs/contributors/index.md)" >&2; exit 1; }

# The fixture is a repository of its own, whatever the caller's git state.
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE GIT_OBJECT_DIRECTORY
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
repo="${work}/repo"
mkdir -p "${repo}/scripts"
git -C "${repo}" init -q
cp "${manifest}" "${repo}/system-flow.yaml"
cp scripts/test.sh "${repo}/scripts/"
for script in scripts/*.sh; do
  [ "${script}" = scripts/test.sh ] && continue
  # shellcheck disable=SC2016 # the fake expands $0, not this script
  printf '#!/usr/bin/env sh\necho "scripts/${0##*/}" >>"%s"\n' "${work}/ran" >"${repo}/${script}"
  chmod +x "${repo}/${script}"
done
cd "${repo}"

failures=0
fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# run [flai test arguments] — runs flai test, its JSON answer in ${work}/out.
run() {
  if ! flai test "$@" --json >"${work}/out" 2>"${work}/err"; then
    fail "flai test $*: did not pass"
    cat "${work}/out" "${work}/err" >&2
    return 1
  fi
}

# names — the tiers of the last answer, one a line.
names() {
  sed -n 's/^ *"name": "\(.*\)",$/\1/p' "${work}/out"
}

# commands — each tier of the last answer and its command, one a line.
commands() {
  awk '
    /^ *"name": / { name = $2; gsub(/[",]/, "", name) }
    /^ *"command": \[/ { getline; gsub(/^ +|[",]/, ""); print name, $0 }
  ' "${work}/out"
}

# sorted <word ...> — the words, sorted, on one line.
sorted() {
  printf '%s\n' "$@" | LC_ALL=C sort | tr '\n' ' '
}

# sample <file> — makes the file in the fixture, keeping what is there.
sample() {
  mkdir -p "$(dirname "$1")"
  [ -e "$1" ] || : >"$1"
}

# selects <name> <tiers> <file ...> — the files select exactly those tiers.
selects() {
  case_name="$1"
  want="$2"
  shift 2
  for file in "$@"; do
    sample "${file}"
  done
  run "$@" || return 0
  # shellcheck disable=SC2046,SC2086 # each tier name is one word
  got="$(sorted $(names))"
  # shellcheck disable=SC2086
  want="$(sorted ${want})"
  [ "${got}" = "${want}" ] || fail "${case_name}: expected the tiers ${want}- got ${got}"
}

clients="client-csharp client-elixir client-go client-python client-rust client-typescript"
generated="client-csharp client-go client-python client-rust client-typescript"

selects "a markdown file outside the components (I-0025)" "markdown" \
  design/workflows/roles/orchestrator.md
selects "a script and a document" "kluster-build markdown" \
  scripts/kluster-build.sh docs/operators/release.md
selects "a TypeScript client source" "client-typescript" \
  client-typescript/src/sample.ts
selects "the schema" "proto server ${clients} client-elixir-mounts" \
  proto/proto/signet/v1/sample.proto
selects "buf-generate.sh" "buf-generate server ${generated}" \
  scripts/buf-generate.sh
selects "the server chart" "kluster-deploy server" \
  server/deploy/helm/signet/values.yaml
selects "a workflow" "workflow-secrets" \
  .github/workflows/ci.yml
selects "the manifest" "tiers" \
  system-flow.yaml

# Every script test.sh runs is a tier's command.
: >"${work}/ran"
if ! scripts/test.sh >"${work}/out" 2>&1; then
  fail "test.sh runs a script that is not in scripts/"
  cat "${work}/out" >&2
fi
LC_ALL=C sort -u "${work}/ran" >"${work}/suite"

# --all lists every tier, each command as the line after its "command" key.
if run --all; then
  commands >"${work}/tiers"

  while read -r script; do
    grep -q " ${script}\$" "${work}/tiers" || fail "test.sh runs ${script}, which is no tier's command"
  done <"${work}/suite"

  # Every tier's paths select its own command.
  while read -r tier script; do
    run "${script}" || continue
    names | grep -qx "${tier}" || fail "tier ${tier}: its paths leave out its command ${script}"
  done <"${work}/tiers"
fi

# Every sub-project has a tier of its name that a file in its folder selects.
awk '
  /^[^[:space:]#]/ { listing = ($0 ~ /^projects:/); next }
  listing && $1 == "-" && $2 == "name:" { name = $3 }
  listing && $1 == "path:" { print name, $2 }
' system-flow.yaml | tr -d "\"'" >"${work}/projects"
[ -s "${work}/projects" ] || fail "the manifest lists no projects"
while read -r name path; do
  sample "${path}/sample.txt"
  run "${path}/sample.txt" || continue
  names | grep -qx "${name}" || fail "sub-project ${name}: ${path}/ selects no tier named ${name}"
done <"${work}/projects"

# A failing script's output reaches the report (I-0022). This case rewrites
# fakes, so it comes last.
cause="the cause client-rust failed with"
printf '#!/usr/bin/env sh\necho "%s"\nexit 1\n' "${cause}" >scripts/test-client-rust.sh
# The components test.sh runs after client-rust print more than flai keeps.
for later in client-csharp client-elixir; do
  # shellcheck disable=SC2016 # the fake expands $i, not this script
  printf '#!/usr/bin/env sh\ni=0\nwhile [ "$i" -lt 30 ]; do echo "passing"; i=$((i + 1)); done\n' >"scripts/test-${later}.sh"
done
status=0
flai test --all --json >"${work}/out" 2>"${work}/err" || status=$?
[ "${status}" -eq 1 ] || fail "I-0022: flai test --all exited ${status}, not 1, with a failing client-rust"
failed="$(awk '
  /^ *"name": / { name = $2; gsub(/[",]/, "", name) }
  /^ *"state": "failed"/ { print name }
' "${work}/out")"
[ "${failed}" = client-rust ] || fail "I-0022: expected the failed tier client-rust - got ${failed:-none}"
grep -q "\"message\": .*${cause}" "${work}/out" || fail "I-0022: no finding holds the failing script's output"
if commands | grep -q ' scripts/test\.sh$'; then
  fail "I-0022: a tier runs the whole suite, scripts/test.sh"
fi

if [ "${failures}" -ne 0 ]; then
  echo "test-tiers: ${failures} failed" >&2
  exit 1
fi
echo "test-tiers: each path selects its tiers; every script of test.sh and every sub-project has one; a failing script's output reaches the report"
