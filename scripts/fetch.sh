#!/usr/bin/env sh
# Fetch the remote's branch and tags into this checkout, then refuse a checkout
# that is not a release head: the first step of the publish formula
# (design/workflows/formulas/publish.md, ADR-0240), which runs it from the
# project's main checkout before flai release --pending, since flai never
# fetches. The refusal is scripts/check-release-head.sh (I-0011): the branch
# checked out is main, it contains origin/main, and its tree holds every
# component's release workflow. Exit status is the check's.
set -eu
cd "$(dirname "$0")/.."
echo "fetch.sh: git fetch --tags"
git fetch --tags
echo "fetch.sh: scripts/check-release-head.sh"
scripts/check-release-head.sh
