#!/usr/bin/env sh
# Tests how a story branch's change to its own story file merges with the line
# flai writes there, in a scratch repository with a copy of the real
# .gitattributes. This is I-0060: each send-back from review appends a
# `moved to in-progress` line to the end of the story file's `## Notes` in the
# main checkout, and the next acceptance commits it onto main before it rebases
# the story's branch. A branch that also wrote at the end of the file, after
# `### Planning`, then conflicts, and each send-back adds a line that makes the
# next acceptance conflict again.
#
# Each case is merged both ways: by a rebase, which `flai stream sync` and an
# acceptance run, and by `git merge-tree --write-tree`, which a trial merge runs.
#
# The first case pins the cause, so that the test fails if git or
# .gitattributes ever stops causing it. The others pin what the project rule in
# design/conventions/work-management.md asks for: a section directly under
# `## Notes`, above `### Planning`, merges clean, however many lines main adds.
#
# Needs git 2.38 or later; no flai, no Docker, no network.
#
#   scripts/test-story-file-merge.sh                   # .gitattributes
#   scripts/test-story-file-merge.sh <gitattributes>   # another file
set -eu
attributes="${1:-}"
case "${attributes}" in
  "" | /*) ;;
  *) attributes="$(pwd)/${attributes}" ;;
esac
cd "$(dirname "$0")/.."
attributes="${attributes:-$(pwd)/.gitattributes}"

# The fixture is a repository of its own, whatever the caller's git state.
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE GIT_OBJECT_DIRECTORY
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@localhost
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@localhost

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
repo="${work}/repo"
file=wip/kanban/stories/S-0001-a-story.md

failures=0
fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# story — the story file as flai writes it and the planner leaves it: front
# matter, the sections, and `## Notes` ending in a `### Planning` section.
story() {
  cat <<'EOF'
---
id: S-0001
type: story
status: in-progress
touches: [scripts/example.sh]
---
# S-0001 A story

## Goal

Remediate an issue.

## Acceptance criteria
- [ ] The cause no longer occurs
- [ ] The issue is closed

## Tasks
- T-0001 The one task

## Notes

### Planning

The proposal, in a few lines.

Tasks, in layers: one.

Figures: a forecast, and the reason for it.
EOF
}

# start — a new repository whose main holds the story file.
start() {
  rm -rf "${repo}"
  mkdir -p "${repo}/$(dirname "${file}")"
  cd "${repo}"
  git init -q -b main
  cp "${attributes}" .gitattributes
  story >"${file}"
  git add -A
  git commit -q -m base
}

# sendback <n> — main appends the line a send-back writes at the end of the file.
sendback() {
  git checkout -q main
  printf -- '- 2026-12-0%s: moved to in-progress: sent back from review\n' "$1" >>"${file}"
  git commit -q -am "send-back $1"
}

# branch <place> — a branch from main whose own Notes text goes at the end of
# the file (`tail`) or directly under `## Notes` (`top`).
branch() {
  git checkout -q -b "$1" main
  case "$2" in
    tail) printf '\n### Decisions\n\nThe agent'"'"'s own Notes text.\n' >>"${file}" ;;
    top)
      awk '{ print } /^## Notes$/ { print ""; print "### Decisions"; print ""; print "The agent'"'"'s own Notes text." }' "${file}" >"${file}.new"
      mv "${file}.new" "${file}"
      ;;
  esac
  git commit -q -am "$1"
}

# merge <case> — merges the branch into main both ways, leaving the result of
# each in ${work}/trial and ${work}/rebase. Returns 1 when either conflicts, and
# prints no failure: the caller says which result the case expects.
merge() {
  clean=0
  if tree="$(git merge-tree --write-tree main "$1" 2>"${work}/err")"; then
    git show "${tree}:${file}" >"${work}/trial"
  else
    clean=1
  fi
  git checkout -q "$1"
  if git rebase -q main >"${work}/err" 2>&1; then
    cp "${file}" "${work}/rebase"
  else
    clean=1
    git rebase --abort
  fi
  git checkout -q main
  return "${clean}"
}

# conflicts <case> <branch> — both merges conflict.
conflicts() {
  git checkout -q "$2"
  clean=0
  git merge-tree --write-tree main "$2" >/dev/null 2>&1 || clean=$((clean + 1))
  git rebase -q main >/dev/null 2>&1 || {
    clean=$((clean + 1))
    git rebase --abort
  }
  git checkout -q main
  [ "${clean}" -eq 2 ] || fail "$1: git no longer conflicts on text added after the send-back lines, in ${clean} of 2 merges"
}

# holds <case> — both results hold the agent's section and every send-back line.
holds() {
  for result in trial rebase; do
    grep -q "^The agent's own Notes text.$" "${work}/${result}" || fail "$1: the ${result} merge lost the agent's section"
    got="$(grep -c 'moved to in-progress' "${work}/${result}" || true)"
    [ "${got}" = "$2" ] || fail "$1: the ${result} merge holds ${got} send-back lines, not $2"
  done
  # The section is above `### Planning`, so a send-back line stays the last line.
  for result in trial rebase; do
    last="$(tail -n 1 "${work}/${result}")"
    case "${last}" in
      *"moved to in-progress"*) ;;
      *) fail "$1: the ${result} merge does not end with a send-back line: ${last}" ;;
    esac
  done
}

# I-0060: text after `### Planning` conflicts with the send-back line.
start
branch tail tail
sendback 1
conflicts "text after Planning" tail

# The rule: a section directly under `## Notes` merges clean.
start
branch top top
sendback 1
if merge top; then
  holds "section above Planning" 1
else
  fail "section above Planning: a merge conflicts"
fi

# S-0079 was sent back seven times: each line goes on the end, one commit each.
start
branch top top
for n in 1 2 3 4 5 6 7; do sendback "${n}"; done
if merge top; then
  holds "section above Planning, seven send-backs" 7
else
  fail "section above Planning, seven send-backs: a merge conflicts"
fi

if [ "${failures}" -ne 0 ]; then
  echo "test-story-file-merge: ${failures} failed" >&2
  exit 1
fi
echo "test-story-file-merge: text after Planning conflicts with the send-back line and a section above it merges clean, in a rebase and in a trial merge"
