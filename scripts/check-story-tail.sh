#!/usr/bin/env sh
# Refuses a story branch whose own change to its story file reaches the file's
# last line. Each send-back from review appends a `moved to in-progress` line
# to the end of the story file's `## Notes` in the main checkout, and the next
# acceptance commits it onto main before it rebases the branch. A branch that
# also wrote at the end of the file then conflicts, and each send-back adds the
# line that makes the next acceptance conflict again (I-0060).
#
# Run in a story's worktree. The story is CLOSE_OUT_STORY, which `flai verify`
# sets for a tier, else the branch's name, `story/S-nnnn`. On any other branch,
# without a story file, or without a main branch to compare to, it passes and
# says so.
#
#   scripts/check-story-tail.sh
set -eu
cd "$(dirname "$0")/.."

story="${CLOSE_OUT_STORY:-}"
if [ -z "${story}" ]; then
  branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
  case "${branch}" in
    story/S-*) story="${branch#story/}" ;;
    *)
      echo "check-story-tail: not a story branch (${branch:-no branch}); nothing to check"
      exit 0
      ;;
  esac
fi

file=""
for candidate in wip/kanban/stories/"${story}"-*.md; do
  [ -f "${candidate}" ] && file="${candidate}"
done
if [ -z "${file}" ]; then
  echo "check-story-tail: no story file for ${story}; nothing to check"
  exit 0
fi

if ! base="$(git merge-base HEAD main 2>/dev/null)"; then
  echo "check-story-tail: no main branch to compare ${file} to; nothing to check"
  exit 0
fi
if ! git cat-file -e "${base}:${file}" 2>/dev/null; then
  echo "check-story-tail: ${file} is not on main yet; nothing to check"
  exit 0
fi

last="$(wc -l <"${file}")"
# Each hunk header is `@@ -a,b +c,d @@`; a count left out is 1. A hunk that
# deletes lines (d = 0) sits after line c.
hunks="$(git diff -U0 "${base}" HEAD -- "${file}" | awk -v last="${last}" '
  /^@@ / {
    new = $3
    sub(/^\+/, "", new)
    n = split(new, part, ",")
    start = part[1] + 0
    count = (n > 1) ? part[2] + 0 : 1
    end = (count == 0) ? start : start + count - 1
    if (end >= last) print (count == 0) ? "after line " start : "lines " start "-" end
  }
')"

if [ -n "${hunks}" ]; then
  {
    echo "check-story-tail: this branch changes the end of ${file} (${last} lines):"
    echo "${hunks}" | sed 's/^/  /'
    echo "A send-back appends a line there in the main checkout, so the next acceptance conflicts (I-0060)."
    echo "Move the text directly under \`## Notes\`, above \`### Planning\`, in the commit that added it,"
    echo "as design/conventions/work-management.md says."
  } >&2
  exit 1
fi
echo "check-story-tail: ${file} keeps its last line as main has it"
