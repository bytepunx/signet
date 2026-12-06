#!/usr/bin/env sh
# Refuse to publish from a checkout whose head is not a release head: the
# branch checked out must be main, HEAD must contain origin/main, and the tree
# of HEAD must hold every component's release workflow
# (.github/workflows/release-<name>.yml for each project in system-flow.yaml).
# This is I-0011: flai release --pending tagged server/v0.11.1 on a commit on
# no branch whose tree had no release-server.yml, so the tag started nothing.
#
# It fetches nothing and writes nothing; scripts/fetch.sh fetches, then runs
# it. It names every reason it refuses, then exits 1.
#
#   scripts/check-release-head.sh
set -eu
cd "$(dirname "$0")/.."

bad=0
refuse() {
  echo "check-release-head: $*" >&2
  bad=1
}

branch="$(git symbolic-ref --short -q HEAD || true)"
if [ -z "${branch}" ]; then
  refuse "HEAD is detached; check out main"
elif [ "${branch}" != "main" ]; then
  refuse "the branch checked out is ${branch}, not main"
fi

if ! git rev-parse --verify -q refs/remotes/origin/main >/dev/null; then
  refuse "origin/main does not resolve; run scripts/fetch.sh"
elif ! git merge-base --is-ancestor refs/remotes/origin/main HEAD; then
  refuse "HEAD does not contain origin/main; take the remote's commits first"
fi

if ! manifest="$(git show HEAD:system-flow.yaml 2>/dev/null)"; then
  refuse "HEAD has no system-flow.yaml"
else
  # The name of each entry under the top-level projects: key.
  components="$(printf '%s\n' "${manifest}" | awk '
    /^[^[:space:]#]/ { in_projects = ($0 ~ /^projects:/); next }
    in_projects && /^[[:space:]]+-[[:space:]]+name:/ {
      sub(/^[[:space:]]+-[[:space:]]+name:[[:space:]]*/, "")
      sub(/[[:space:]]*(#.*)?$/, "")
      print
    }')"
  if [ -z "${components}" ]; then
    refuse "system-flow.yaml lists no projects"
  fi
  for name in ${components}; do
    if ! git cat-file -e "HEAD:.github/workflows/release-${name}.yml" 2>/dev/null; then
      refuse "HEAD has no .github/workflows/release-${name}.yml, so a ${name}/v* tag would start no release"
    fi
  done
fi

if [ "${bad}" -ne 0 ]; then
  exit 1
fi
echo "check-release-head: ok, ${branch} at $(git rev-parse --short HEAD) contains origin/main and every release workflow"
