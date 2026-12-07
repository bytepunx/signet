#!/usr/bin/env sh
# Lint the repository's markdown with .markdownlint.yaml, using markdownlint-cli2
# from its pinned Docker image (design/tech/markdownlint.md). The checkout is
# mounted read-only and read as the caller. The linter reads neither .gitignore
# nor .markdownlintignore, so the folders git ignores that hold markdown are
# excluded here. So are the files flai writes in design/issues, I-*.md and
# summary.md: flai does not lint them, so a note's own words would fail the run
# (I-0036).
#
#   scripts/lint-md.sh
set -eu
cd "$(dirname "$0")/.."
command -v docker >/dev/null 2>&1 || { echo "lint-md: docker not found; install Docker" >&2; exit 1; }
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/workdir:ro" davidanson/markdownlint-cli2:v0.24.2 \
  "**/*.md" "!**/node_modules/**" "!**/testdata/**" "!bin/**" \
  "!client-elixir/deps/**" "!client-elixir/_build/**" "!.flai-cache/**" "!.cache/**" \
  "!design/issues/I-*.md" "!design/issues/summary.md"
