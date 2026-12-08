#!/usr/bin/env sh
# Tests how two stories' changes to one convention file merge, in a scratch
# repository with a copy of the real .gitattributes. This is I-0044: each story
# appends its project rule at the end of the file, so any two such appends
# conflicted. The convention files merge by union, which keeps both.
#
# Each case is merged both ways: by a rebase, which `flai stream sync` runs,
# and by `git merge-tree --write-tree`, which a trial merge runs.
#
# The later cases pin what union costs, so that a change in it is noticed. A
# line that two appended rules end or start with is kept only once. It also
# keeps both sides of two different `updated` dates, which `flai check`
# reports, and of two rewordings of one rule. Nothing reports the others.
#
# Needs git 2.38 or later and flai on PATH; no Docker, no network.
#
#   scripts/test-convention-merge.sh                   # .gitattributes
#   scripts/test-convention-merge.sh <gitattributes>   # another file
set -eu
attributes="${1:-}"
case "${attributes}" in
  "" | /*) ;;
  *) attributes="$(pwd)/${attributes}" ;;
esac
cd "$(dirname "$0")/.."
attributes="${attributes:-$(pwd)/.gitattributes}"
manifest="$(pwd)/system-flow.yaml"

command -v flai >/dev/null 2>&1 || { echo "test-convention-merge: flai not found; install it (docs/contributors/index.md)" >&2; exit 1; }

# The fixture is a repository of its own, whatever the caller's git state.
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE GIT_OBJECT_DIRECTORY
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@localhost
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@localhost

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
repo="${work}/repo"
file=design/conventions/work-management.md

failures=0
fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# convention <date> <rules file ...> — writes the convention file, the rules
# appended below `## Project additions` in the order given.
convention() {
  {
    printf -- '---\ntitle: Work management\nupdated: %s\naudience: agent\norder: 30\nstatus: active\n---\n\n' "$1"
    printf '# Work management\n\n<!-- system-flow:end-of-baseline -->\n\n## Project additions\n\n'
    shift
    [ "$#" -eq 0 ] || cat "$@"
  } >"${file}"
}

# commit <message> — commits the whole fixture.
commit() {
  git add -A
  git commit -q -m "$1"
}

# start [rules file ...] — a new repository whose main holds the convention
# file with those rules already in it.
start() {
  rm -rf "${repo}"
  mkdir -p "${repo}/$(dirname "${file}")"
  cd "${repo}"
  git init -q -b main
  cp "${attributes}" .gitattributes
  cp "${manifest}" system-flow.yaml
  convention 2026-01-01 "$@"
  commit base
}

# side <branch> <date> <rules file ...> — a branch from main whose convention
# file holds those rules, with that `updated` date.
side() {
  branch="$1"
  shift
  git checkout -q -b "${branch}" main
  convention "$@"
  commit "${branch}"
}

# merge <case> — merges branch two with branch one both ways, leaving the
# results in ${work}/trial and ${work}/rebase, and the rebased file checked
# out. Returns 1 when either conflicts.
merge() {
  clean=0
  if tree="$(git merge-tree --write-tree one two 2>"${work}/err")"; then
    git show "${tree}:${file}" >"${work}/trial"
  else
    fail "$1: the trial merge conflicts"
    clean=1
  fi
  git checkout -q -b rebased two
  if git rebase -q one >"${work}/err" 2>&1; then
    cp "${file}" "${work}/rebase"
  else
    fail "$1: the rebase conflicts"
    git rebase --abort
    clean=1
  fi
  return "${clean}"
}

# holds <result> <block> — the block's lines are in the result, in one piece.
holds() {
  awk '
    NR == FNR { want[++n] = $0; next }
    { got[++m] = $0 }
    END {
      for (i = 1; i <= m - n + 1; i++) {
        for (j = 1; j <= n; j++) if (got[i + j - 1] != want[j]) break
        if (j > n) exit 0
      }
      exit 1
    }
  ' "$2" "$1"
}

# keeps <case> <block ...> — both merges hold each block whole.
keeps() {
  case_name="$1"
  shift
  for result in trial rebase; do
    for block in "$@"; do
      if ! holds "${work}/${result}" "${block}"; then
        fail "${case_name}: the ${result} merge does not hold ${block##*/} whole"
        cat "${work}/${result}" >&2
      fi
    done
  done
}

# dates <case> <count> — both merges hold that many `updated` lines.
dates() {
  for result in trial rebase; do
    got="$(grep -c '^updated:' "${work}/${result}" || true)"
    [ "${got}" = "$2" ] || fail "$1: the ${result} merge holds ${got} updated lines, not $2"
  done
}

# reports — the findings of `flai check` on the convention file checked out.
reports() {
  flai check >"${work}/check" 2>&1 || true
  grep "^${file}:" "${work}/check" || true
}

printf -- '- Existing rule.\n  - Already here.\n' >"${work}/existing"
# Two rules in the shape of S-0059's and S-0061's, with one sub-line the same.
printf -- '- Rule of the first story.\n  - Its first step.\n  - Say so in the narrative.\n  - Its last step.\n' >"${work}/first"
printf -- '- Rule of the second story.\n  - Another first step.\n  - Say so in the narrative.\n  - Another last step.\n' >"${work}/second"

# I-0044: two stories append a rule at the end of the file.
start
side one 2026-02-01 "${work}/first"
side two 2026-02-01 "${work}/second"
if merge "two appended rules"; then
  keeps "two appended rules" "${work}/first" "${work}/second"
  dates "two appended rules" 1
  findings="$(reports)"
  [ -z "${findings}" ] || fail "two appended rules: flai check reports ${findings}"
fi

# The same, where the file already holds a rule.
start "${work}/existing"
side one 2026-02-01 "${work}/existing" "${work}/first"
side two 2026-02-01 "${work}/existing" "${work}/second"
if merge "appended after a rule"; then
  keeps "appended after a rule" "${work}/existing" "${work}/first" "${work}/second"
  dates "appended after a rule" 1
fi

# A line both rules end with is kept once, after the second rule: the first
# rule loses it, with no conflict, and nothing reports it.
printf -- '- Rule of the first story.\n  - Its first step.\n  - Say so in the narrative.\n' >"${work}/first-ends"
printf -- '- Rule of the second story.\n  - Another first step.\n  - Say so in the narrative.\n' >"${work}/second-ends"
printf -- '- Rule of the first story.\n  - Its first step.\n- Rule of the second story.\n  - Another first step.\n  - Say so in the narrative.\n' >"${work}/last-line-once"
start
side one 2026-02-01 "${work}/first-ends"
side two 2026-02-01 "${work}/second-ends"
if merge "shared last line"; then
  keeps "shared last line" "${work}/last-line-once"
  findings="$(reports)"
  [ -z "${findings}" ] || fail "shared last line: flai check now reports it: ${findings}"
fi

# A line both rules start with is kept once too: the two become one rule.
printf -- '- Before review:\n  - Run the first check.\n' >"${work}/first-starts"
printf -- '- Before review:\n  - Run the second check.\n' >"${work}/second-starts"
printf -- '- Before review:\n  - Run the first check.\n  - Run the second check.\n' >"${work}/first-line-once"
start
side one 2026-02-01 "${work}/first-starts"
side two 2026-02-01 "${work}/second-starts"
if merge "shared first line"; then
  keeps "shared first line" "${work}/first-line-once"
fi

# Two different dates: both stay, and flai check reports the front matter.
start
side one 2026-02-01 "${work}/first"
side two 2026-03-01 "${work}/second"
if merge "different dates"; then
  keeps "different dates" "${work}/first" "${work}/second"
  dates "different dates" 2
  findings="$(reports)"
  case "${findings}" in
    *updated*) ;;
    *) fail "different dates: flai check does not report two updated lines: ${findings:-no finding}" ;;
  esac
fi

# Two rewordings of one rule: both stay, and nothing reports it.
printf -- '- Existing rule, as the first story words it.\n  - Already here.\n' >"${work}/reworded-first"
printf -- '- Existing rule, as the second story words it.\n  - Already here.\n' >"${work}/reworded-second"
printf -- '- Existing rule, as the first story words it.\n- Existing rule, as the second story words it.\n  - Already here.\n' >"${work}/both-wordings"
start "${work}/existing"
side one 2026-02-01 "${work}/reworded-first"
side two 2026-02-01 "${work}/reworded-second"
if merge "one rule reworded twice"; then
  keeps "one rule reworded twice" "${work}/both-wordings"
  findings="$(reports)"
  [ -z "${findings}" ] || fail "one rule reworded twice: flai check now reports it: ${findings}"
fi

if [ "${failures}" -ne 0 ]; then
  echo "test-convention-merge: ${failures} failed" >&2
  exit 1
fi
echo "test-convention-merge: two stories' project rules merge with no conflict, in a rebase and in a trial merge, and union costs what the cases pin"
