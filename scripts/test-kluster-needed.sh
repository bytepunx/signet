#!/usr/bin/env sh
# Tests scripts/kluster-needed.sh against throwaway git repositories: no Docker,
# no cluster, no network. Each case builds a story branch off main and asserts
# the script's exit and what it names. The I-0027 case is S-0024's: a branch
# that changes only markdown under design/issues/ calls for no deploy.
#
#   scripts/test-kluster-needed.sh
set -eu
cd "$(dirname "$0")/.."

root="$(pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT

# The fixtures are repositories of their own, whatever the caller's git state.
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE GIT_OBJECT_DIRECTORY
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_CEILING_DIRECTORIES="${work}"

failures=0
git_quiet() { git -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false "$@"; }

# repo <name> — a story branch off a main that holds a server, the four kluster
# scripts, a manifest, and this repository's kluster-needed.sh. Sets dir.
repo() {
  dir="${work}/$1"
  git init -q -b main "${dir}"
  mkdir -p "${dir}/scripts" "${dir}/server/cmd" "${dir}/server/docs" \
    "${dir}/server/deploy/helm/signet" "${dir}/design/issues"
  cat >"${dir}/system-flow.yaml" <<'YAML'
name: demo
kluster:
  config: kluster.yaml
  deploy: [scripts/kluster-deploy.sh]
tests:
  - name: markdown
    command: [scripts/lint-md.sh]
YAML
  for seed in server/cmd/main.go server/cmd/main_test.go server/docs/guide.md \
    server/deploy/helm/signet/values.yaml design/issues/I-0001.md kluster.yaml \
    scripts/kluster-env.sh scripts/kluster-build.sh scripts/kluster-deploy.sh \
    scripts/kluster-teardown.sh; do
    echo "as on main" >"${dir}/${seed}"
  done
  echo "*.log" >"${dir}/.gitignore"
  cp "${root}/scripts/kluster-needed.sh" "${dir}/scripts/"
  git_quiet -C "${dir}" add -A
  git_quiet -C "${dir}" commit -q -m "feat: the project"
  git -C "${dir}" checkout -q -b story/S-0001
}

# change <file ...> — appends a line to each file of the fixture.
change() {
  for target in "$@"; do
    echo "changed" >>"${dir}/${target}"
  done
}

commit() {
  git_quiet -C "${dir}" add -A
  git_quiet -C "${dir}" commit -q -m "feat: the story"
}

# expect <name> <want-exit> [want-text] — runs the script in dir; sets out.
expect() {
  set +e
  out="$(cd "${dir}" && scripts/kluster-needed.sh 2>&1)"
  code=$?
  set -e
  if [ "${code}" != "$2" ]; then
    echo "FAIL $1: want exit $2, got ${code}:" >&2
    echo "${out}" >&2
    failures=$((failures + 1))
    return 0
  fi
  case "${out}" in
    *"${3:-}"*) echo "ok   $1" ;;
    *)
      echo "FAIL $1: output lacks '$3':" >&2
      echo "${out}" >&2
      failures=$((failures + 1))
      ;;
  esac
}

repo unchanged
expect "a branch with no change" 1 "no deploy needed"

repo i0027
change design/issues/I-0001.md
commit
expect "I-0027, only design/issues markdown" 1 "no deploy needed"

repo unbuilt
change server/docs/guide.md server/cmd/main_test.go
commit
expect "server markdown and Go tests" 1 "no deploy needed"

for file in server/cmd/main.go server/deploy/helm/signet/values.yaml kluster.yaml \
  scripts/kluster-env.sh scripts/kluster-build.sh scripts/kluster-deploy.sh \
  scripts/kluster-teardown.sh; do
  repo "read-$(echo "${file}" | tr / -)"
  change "${file}" design/issues/I-0001.md
  commit
  expect "a change to ${file}" 0 "  ${file}"
done

repo block
sed 's|kluster-deploy.sh]|kluster-deploy.sh, --dry-run]|' "${dir}/system-flow.yaml" >"${work}/manifest"
cp "${work}/manifest" "${dir}/system-flow.yaml"
commit
expect "a change to the kluster: block" 0 "system-flow.yaml (kluster: block)"

repo tiers
cat >>"${dir}/system-flow.yaml" <<'YAML'
  - name: another
    command: [scripts/test-another.sh]
YAML
commit
expect "a change to the test tiers alone" 1 "no deploy needed"

repo comments
awk '{ print } /^kluster:/ { print "# a note"; print ""; print "  # another" }' \
  "${dir}/system-flow.yaml" >"${work}/manifest"
cp "${work}/manifest" "${dir}/system-flow.yaml"
commit
expect "comments and blank lines in the kluster: block" 1 "no deploy needed"

repo moved
git_quiet -C "${dir}" mv server/cmd/main.go design/main.go
commit
expect "a file moved out of server/" 0 "  server/cmd/main.go"

repo unstaged
change server/cmd/main.go
expect "an uncommitted change" 0 "  server/cmd/main.go"

repo staged
change server/cmd/main.go
git -C "${dir}" add -A
expect "a staged change" 0 "  server/cmd/main.go"

repo untracked
change server/cmd/new.go
expect "an untracked file" 0 "  server/cmd/new.go"

repo ignored
change server/cmd/debug.log
expect "an ignored file" 1 "no deploy needed"

# What main gained after the branch left it is not the branch's change.
repo behind
git -C "${dir}" checkout -q main
change server/cmd/main.go
commit
git -C "${dir}" checkout -q story/S-0001
expect "a server change on main alone" 1 "no deploy needed"

# What it cannot tell is an error, never "no deploy needed".
repo no-main
git -C "${dir}" branch -q -D main
expect "no local main" 2 "no local main branch"

repo argument
set +e
out="$(cd "${dir}" && scripts/kluster-needed.sh main 2>&1)"
code=$?
set -e
if [ "${code}" = 2 ]; then
  echo "ok   an argument"
else
  echo "FAIL an argument: want exit 2, got ${code}: ${out}" >&2
  failures=$((failures + 1))
fi

dir="${work}/plain"
mkdir -p "${dir}/scripts"
cp "${root}/scripts/kluster-needed.sh" "${dir}/scripts/"
expect "not a git checkout" 2 "is not a git checkout"

# A git command that fails with 1, the "no deploy" code, still answers 2.
repo failing-git
change server/cmd/main.go
commit
real_git="$(command -v git)"
mkdir -p "${work}/fake"
cat >"${work}/fake/git" <<SH
#!/usr/bin/env sh
for arg in "\$@"; do
  [ "\${arg}" != diff ] || exit 1
done
exec "${real_git}" "\$@"
SH
chmod +x "${work}/fake/git"
saved_path="${PATH}"
PATH="${work}/fake:${PATH}"
expect "a failing git diff" 2
PATH="${saved_path}"

if [ "${failures}" -ne 0 ]; then
  echo "test-kluster-needed: ${failures} failed" >&2
  exit 1
fi
echo "test-kluster-needed: every case passed"
