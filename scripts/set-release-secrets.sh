#!/bin/sh
# Check or set the Actions secrets the release workflows need.
# Usage: scripts/set-release-secrets.sh [check|set]
#   check  (default) lists each secret as present or missing; non-zero while any is missing.
#          A secret is present as the repository's own or as an organization secret
#          shared with it, marked "(organization)". Non-zero too when either list
#          cannot be read.
#   set    reads each value from the environment variable of the same name and sets it
# Override the repository with SIGNET_REPO. Values never appear in arguments or output.
set -eu

REPO="${SIGNET_REPO:-bytepunx/signet}"
SECRETS="BSR_AUTH_TOKEN DOCKERHUB_USERNAME DOCKERHUB_TOKEN CARGO_REGISTRY_TOKEN NUGET_USER HEX_API_KEY"

mode="${1:-check}"

if ! command -v gh >/dev/null 2>&1; then
  echo "error: gh is not installed; see https://cli.github.com" >&2
  exit 1
fi
if ! gh auth status >/dev/null 2>&1; then
  echo "error: gh is not logged in; run 'gh auth login'" >&2
  exit 1
fi

case "$mode" in
  check)
    echo "checking secrets of $REPO"
    # gh secret list leaves out the organization's secrets: they have their own endpoint.
    if ! own=$(gh secret list --repo "$REPO" --json name --jq '.[].name'); then
      echo "error: 'gh secret list --repo $REPO' failed; nothing was checked" >&2
      exit 1
    fi
    if ! shared=$(gh api --paginate "repos/$REPO/actions/organization-secrets" --jq '.secrets[].name'); then
      echo "error: 'gh api repos/$REPO/actions/organization-secrets' failed; nothing was checked" >&2
      exit 1
    fi
    missing=0
    for name in $SECRETS; do
      if printf '%s\n' "$own" | grep -qx "$name"; then
        echo "present  $name"
      elif printf '%s\n' "$shared" | grep -qx "$name"; then
        echo "present  $name (organization)"
      else
        echo "missing  $name"
        missing=1
      fi
    done
    exit "$missing"
    ;;
  set)
    echo "setting secrets of $REPO from the environment"
    for name in $SECRETS; do
      value=$(printenv "$name" || true)
      if [ -z "$value" ]; then
        echo "skipped  $name (\$$name is empty)"
        continue
      fi
      # gh reads standard input only without --body: "--body -" stores a hyphen.
      printf '%s' "$value" | gh secret set "$name" --repo "$REPO" >/dev/null
      echo "set      $name"
    done
    ;;
  *)
    echo "usage: $0 [check|set]" >&2
    exit 2
    ;;
esac
