#!/usr/bin/env sh
# Tests scripts/check-release-head.sh against throwaway git repositories with a
# bare origin: no Docker, no network. Each case builds a checkout and asserts the
# check's exit and the reason it names. The I-0011 case is a `chore: commit wip`
# commit that is checked out as main and contains origin/main, but whose tree
# has no release workflow: only the workflow check refuses it.
#
#   scripts/test-check-release-head.sh
set -eu
cd "$(dirname "$0")/.."

root="$(pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT

failures=0
git_quiet() { git -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false "$@"; }

# expect <name> <want> <got>
expect() {
  if [ "$2" = "$3" ]; then
    echo "ok   $1"
  else
    echo "FAIL $1: want '$2', got '$3'" >&2
    failures=$((failures + 1))
  fi
}

# repo <name> — a checkout on main with two components whose release workflows
# are committed and pushed to a bare origin, with this repository's scripts
# copied in. Prints its path.
repo() {
  dir="${work}/$1"
  git init -q --bare "${work}/$1.git"
  git init -q -b main "${dir}"
  mkdir -p "${dir}/.github/workflows" "${dir}/scripts"
  cat >"${dir}/system-flow.yaml" <<'YAML'
name: demo
projects:
  - name: server # the Go server
    path: server
    kind: go
  - name: proto
    path: proto
    kind: buf
dashboard:
  - name: not-a-project
YAML
  : >"${dir}/.github/workflows/release-server.yml"
  : >"${dir}/.github/workflows/release-proto.yml"
  cp "${root}/scripts/check-release-head.sh" "${root}/scripts/fetch.sh" "${dir}/scripts/"
  git_quiet -C "${dir}" add -A
  git_quiet -C "${dir}" commit -q -m "feat: release workflows"
  git -C "${dir}" remote add origin "${work}/$1.git"
  git -C "${dir}" push -q origin main
  echo "${dir}"
}

# run <name> <command...> — runs the command in the checkout; sets code and out.
run() {
  dir="$1"
  shift
  set +e
  out="$(cd "${dir}" && "$@" 2>&1)"
  code=$?
  set -e
}

# case_check <name> <dir> <want-exit> [want-text] — runs the check in dir.
case_check() {
  run "$2" scripts/check-release-head.sh
  expect "$1: exit" "$3" "${code}"
  if [ -n "${4:-}" ]; then
    case "${out}" in
      *"$4"*) echo "ok   $1: names '$4'" ;;
      *)
        echo "FAIL $1: output lacks '$4':" >&2
        echo "${out}" >&2
        failures=$((failures + 1))
        ;;
    esac
  fi
}

# A good main.
dir="$(repo good)"
case_check "good main" "${dir}" 0 "ok"

# I-0011: a wip commit on main, containing origin/main, whose tree has no release
# workflow.
dir="$(repo i0011)"
git_quiet -C "${dir}" rm -q .github/workflows/release-server.yml
git_quiet -C "${dir}" commit -q -m "chore: commit wip"
case_check "I-0011, no release-server.yml" "${dir}" 1 "release-server.yml"
run "${dir}" scripts/check-release-head.sh
case "${out}" in
  *release-proto.yml* | *"branch checked out"* | *origin/main*)
    echo "FAIL I-0011 names a reason other than the missing workflow:\n${out}" >&2
    failures=$((failures + 1))
    ;;
  *) echo "ok   I-0011 is refused by the workflow check alone" ;;
esac

# A detached HEAD.
dir="$(repo detached)"
git -C "${dir}" checkout -q --detach
case_check "detached HEAD" "${dir}" 1 "detached"

# Another branch that contains origin/main.
dir="$(repo branch)"
git -C "${dir}" checkout -q -b feature
case_check "another branch" "${dir}" 1 "feature"

# A main that lacks a commit of origin/main.
dir="$(repo behind)"
git_quiet -C "${dir}" commit -q --allow-empty -m "feat: ahead"
git -C "${dir}" push -q origin main
git -C "${dir}" reset -q --hard HEAD~1
case_check "main lacking origin/main" "${dir}" 1 "does not contain origin/main"

# No origin/main at all.
dir="$(repo no-origin)"
git -C "${dir}" update-ref -d refs/remotes/origin/main
case_check "no origin/main" "${dir}" 1 "origin/main does not resolve"

# Every reason is named, not only the first.
dir="$(repo many)"
git_quiet -C "${dir}" rm -q .github/workflows/release-proto.yml
git_quiet -C "${dir}" commit -q -m "chore: commit wip"
git -C "${dir}" checkout -q -b feature
case_check "many reasons, branch" "${dir}" 1 "feature"
case_check "many reasons, workflow" "${dir}" 1 "release-proto.yml"

# scripts/fetch.sh fetches, then runs the same check. It came from the template,
# so these cases are what catch a flai upgrade that drops the call.
dir="$(repo fetch-good)"
run "${dir}" scripts/fetch.sh
expect "fetch.sh on a good main: exit" "0" "${code}"

dir="$(repo fetch-i0011)"
git_quiet -C "${dir}" rm -q .github/workflows/release-server.yml
git_quiet -C "${dir}" commit -q -m "chore: commit wip"
run "${dir}" scripts/fetch.sh
expect "fetch.sh on the I-0011 shape: exit" "1" "${code}"
case "${out}" in
  *release-server.yml*) echo "ok   fetch.sh on the I-0011 shape names release-server.yml" ;;
  *)
    echo "FAIL fetch.sh on the I-0011 shape does not name release-server.yml:" >&2
    echo "${out}" >&2
    failures=$((failures + 1))
    ;;
esac

if [ "${failures}" -ne 0 ]; then
  echo "test-check-release-head: ${failures} failed" >&2
  exit 1
fi
echo "test-check-release-head: every case passed"
