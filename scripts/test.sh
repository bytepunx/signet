#!/usr/bin/env sh
# Behavior tests: the whole suite, as `make test` runs it. Needs Docker, and flai
# on PATH for test-tiers.sh and test-convention-merge.sh; no other external
# dependencies. flai test runs only the tiers a change selects, as
# system-flow.yaml's `tests` declare them, so a script added here needs a tier
# there too.
# One line per component; each script exits non-zero on failure. Every component
# runs even when an earlier one fails, so one run shows every failure.
# The markdown lint runs here too, first. A story's close-out lints through the
# `markdown` tier, so a finding stops it rather than the check on main (I-0033).
set -eu
cd "$(dirname "$0")/.."

failed=""
echo "test.sh: test-lint-md"
if ! scripts/test-lint-md.sh; then
  echo "test.sh: test-lint-md FAILED" >&2
  failed="${failed} test-lint-md"
fi
echo "test.sh: lint-md"
if ! scripts/lint-md.sh; then
  echo "test.sh: lint-md FAILED" >&2
  failed="${failed} lint-md"
fi
echo "test.sh: tiers"
if ! scripts/test-tiers.sh; then
  echo "test.sh: tiers FAILED" >&2
  failed="${failed} tiers"
fi
echo "test.sh: convention-merge"
if ! scripts/test-convention-merge.sh; then
  echo "test.sh: convention-merge FAILED" >&2
  failed="${failed} convention-merge"
fi
echo "test.sh: story-file-merge"
if ! scripts/test-story-file-merge.sh; then
  echo "test.sh: story-file-merge FAILED" >&2
  failed="${failed} story-file-merge"
fi
echo "test.sh: buf-generate"
if ! scripts/test-buf-generate.sh; then
  echo "test.sh: buf-generate FAILED" >&2
  failed="${failed} buf-generate"
fi
echo "test.sh: ensure-client-elixir-image"
if ! scripts/test-ensure-client-elixir-image.sh; then
  echo "test.sh: ensure-client-elixir-image FAILED" >&2
  failed="${failed} ensure-client-elixir-image"
fi
echo "test.sh: elixir-lock"
if ! scripts/test-elixir-lock.sh; then
  echo "test.sh: elixir-lock FAILED" >&2
  failed="${failed} elixir-lock"
fi
for release_test in server-mounts client-rust-mounts client-elixir-mounts release-workflows; do
  echo "test.sh: ${release_test}"
  if ! "scripts/test-${release_test}.sh"; then
    echo "test.sh: ${release_test} FAILED" >&2
    failed="${failed} ${release_test}"
  fi
done
echo "test.sh: check-release-head"
if ! scripts/test-check-release-head.sh; then
  echo "test.sh: check-release-head FAILED" >&2
  failed="${failed} check-release-head"
fi
for kluster_test in env build deploy teardown checks needed ready; do
  echo "test.sh: kluster-${kluster_test}"
  if ! "scripts/test-kluster-${kluster_test}.sh"; then
    echo "test.sh: kluster-${kluster_test} FAILED" >&2
    failed="${failed} kluster-${kluster_test}"
  fi
done
echo "test.sh: set-release-secrets"
if ! scripts/test-set-release-secrets.sh; then
  echo "test.sh: set-release-secrets FAILED" >&2
  failed="${failed} set-release-secrets"
fi
echo "test.sh: workflow-secrets"
if ! scripts/test-workflow-secrets.sh; then
  echo "test.sh: workflow-secrets FAILED" >&2
  failed="${failed} workflow-secrets"
fi
for component in server proto client-go client-python client-typescript client-rust client-csharp client-elixir; do
  echo "test.sh: ${component}"
  if "scripts/test-${component}.sh"; then
    echo "test.sh: ${component} passed"
  else
    echo "test.sh: ${component} FAILED" >&2
    failed="${failed} ${component}"
  fi
done

if [ -n "${failed}" ]; then
  echo "test.sh: failed:${failed}" >&2
  exit 1
fi
echo "test.sh: every component passed"
