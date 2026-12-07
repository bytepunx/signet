#!/usr/bin/env sh
# Tests scripts/lint-md.sh with the real linter image: a copy of the script and
# .markdownlint.yaml lint a scratch tree. It must fail on the two findings of
# I-0033, an unquoted _build beside another underscore (MD037) and a bare URL
# (MD034), pass on a clean file, and lint nothing under a folder it excludes, so
# a checkout with client-elixir/deps lints the same files as one without.
# Needs Docker.
#
#   scripts/test-lint-md.sh
set -eu
cd "$(dirname "$0")/.."

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/scripts"
cp scripts/lint-md.sh "${work}/scripts/"
cp .markdownlint.yaml "${work}/"

failures=0
fail() {
  echo "FAIL $1" >&2
  cat "${work}/out" >&2
  failures=$((failures + 1))
}

# lint — runs the copy, its output in ${work}/out, and returns its status.
lint() {
  "${work}/scripts/lint-md.sh" >"${work}/out" 2>&1
}

# clean_passes <case> — the run passes and lints the one clean file alone.
clean_passes() {
  if ! lint; then
    fail "$1: expected a pass"
  elif ! grep -q '^Linting: 1 file' "${work}/out"; then
    fail "$1: expected exactly one file linted"
  fi
}

# finds <rule> <line> — a nested file holding <line> fails the run with <rule>.
finds() {
  mkdir -p "${work}/design/issues"
  printf '# Instance\n\n%s\n' "$2" >"${work}/design/issues/bad.md"
  if lint; then
    fail "$1: expected a failure"
  elif ! grep -q "design/issues/bad.md:3.*$1" "${work}/out"; then
    fail "$1: failed without naming the finding"
  fi
  rm "${work}/design/issues/bad.md"
}

# shellcheck disable=SC2016 # the backticks are markdown code spans, not a command
printf '# Clean\n\nA run keeps `deps` and `_build` apart.\n' >"${work}/clean.md"
clean_passes "a clean file"

finds MD037 'Both runs mount deps and _build. One fetch raced, and deps and _build broke.'
finds MD034 'It could not download the document from https://127.0.0.1:41154 here.'

for dir in client-elixir/deps/grpc client-elixir/_build/test .flai-cache/worktrees/S-0000 \
  node_modules/pkg client-typescript/node_modules/pkg server/testdata bin/S-0000 .cache/dotnet/pkg; do
  mkdir -p "${work}/${dir}"
  printf '# Excluded\n\nSee https://example.com now.\n' >"${work}/${dir}/bad.md"
done
clean_passes "bad files under the excluded folders"

if [ "${failures}" -ne 0 ]; then
  exit 1
fi
echo "test-lint-md: MD037 and MD034 fail, a clean file passes, excluded folders are not linted"
