#!/usr/bin/env sh
# Tests that every secret a workflow reads is one scripts/set-release-secrets.sh
# manages (or GITHUB_TOKEN, which GitHub provides). A workflow that reads a
# secret nobody sets runs without it: this is I-0006, where ci.yml passed
# secrets.BUF_TOKEN while the secret set on the repository is BSR_AUTH_TOKEN, so
# every BSR call ran unauthenticated and hit the rate limit. The managed names
# are read from the SECRETS line of set-release-secrets.sh, never copied.
# Needs no Docker, no network, and no gh. A fixture workflow that reads
# secrets.BUF_TOKEN proves the check fails on the defect.
#
#   scripts/test-workflow-secrets.sh
set -eu
cd "$(dirname "$0")/.."

managed="$(sed -n 's/^SECRETS="\(.*\)"$/\1/p' scripts/set-release-secrets.sh)"
if [ -z "${managed}" ]; then
  echo "FAIL: no SECRETS list found in scripts/set-release-secrets.sh" >&2
  exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT

# unmanaged <dir> — prints "<file>: secrets.<NAME>" for each secret a workflow in
# <dir> reads that is neither GITHUB_TOKEN nor managed.
unmanaged() {
  for file in "$1"/*.yml "$1"/*.yaml; do
    [ -f "${file}" ] || continue
    # Only inside a ${{ }} expression: a step that runs scripts/…-secrets.sh is no read.
    { grep -o '\${{[^}]*}}' "${file}" || true; } | grep -o 'secrets\.[A-Za-z0-9_]*' | sort -u | while read -r ref; do
      name="${ref#secrets.}"
      [ "${name}" = "GITHUB_TOKEN" ] && continue
      case " ${managed} " in
        *" ${name} "*) ;;
        *) echo "${file}: secrets.${name}" ;;
      esac
    done
  done
}

failures=0

found="$(unmanaged .github/workflows)"
if [ -n "${found}" ]; then
  echo "FAIL repository workflows read secrets set-release-secrets.sh does not manage:" >&2
  echo "${found}" >&2
  failures=$((failures + 1))
fi

mkdir "${work}/wf"
cat >"${work}/wf/fixture.yml" <<'EOF'
name: fixture
on: push
jobs:
  buf:
    runs-on: ubuntu-latest
    steps:
      - run: buf generate
        env:
          BUF_TOKEN: ${{ secrets.BUF_TOKEN }}
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
EOF
found="$(unmanaged "${work}/wf")"
if [ "${found}" != "${work}/wf/fixture.yml: secrets.BUF_TOKEN" ]; then
  echo "FAIL fixture reading secrets.BUF_TOKEN: expected exactly that one finding, got: ${found:-nothing}" >&2
  failures=$((failures + 1))
fi

if [ "${failures}" -ne 0 ]; then
  exit 1
fi
echo "test-workflow-secrets: every secret a workflow reads is managed; the fixture is caught"
