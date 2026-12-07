#!/usr/bin/env sh
# Tests two things the client release workflows got wrong (S-0042), by reading
# the workflow files; no Docker, network, or GitHub needed:
#
#   release-client-typescript.yml installs a pinned npm 11.5.1 or later before it
#   publishes. Older npm cannot use trusted publishing and gets E404.
#   release-client-csharp.yml stops before the tests when the secret NUGET_USER
#   is empty, and says what to set. The step's own shell is run here, both ways.
#
#   scripts/test-release-workflows.sh                # .github/workflows
#   scripts/test-release-workflows.sh <directory>    # other copies of the two files
set -eu
cd "$(dirname "$0")/.."

dir="${1:-.github/workflows}"
typescript="${dir}/release-client-typescript.yml"
csharp="${dir}/release-client-csharp.yml"

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT

failures=0
fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# line_of <file> <regex> — the number of the first line that is not a comment and
# matches, or nothing.
line_of() {
  grep -nE "^[^#]*($2)" "$1" | head -n 1 | cut -d : -f 1
}

# step_script <file> <step name> — the shell of that step's `run: |` block.
step_script() {
  awk -v name="- name: $2" '
    !running && /^ *- (name|uses|run|id):/ { inside = index($0, name) > 0 }
    inside && !running && /^ *run: \|/ { match($0, /^ */); indent = RLENGTH; running = 1; next }
    running {
      if ($0 ~ /^ *$/) { print ""; next }
      match($0, /^ */)
      if (RLENGTH <= indent) exit
      print substr($0, indent + 3)
    }
  ' "$1"
}

# TypeScript.
install="$(line_of "${typescript}" 'npm (install|i) (--global|-g) npm@')"
publish="$(line_of "${typescript}" 'npm publish')"
if [ -z "${publish}" ]; then
  fail "typescript: no 'npm publish' in ${typescript}"
fi
if [ -z "${install}" ]; then
  fail "typescript: ${typescript} installs no npm, so it publishes with the npm Node ships, which cannot do trusted publishing"
else
  version="$(sed -n "${install}s/.*npm@\([^[:space:]\"']*\).*/\1/p" "${typescript}")"
  if ! printf '%s\n' "${version}" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
    fail "typescript: npm@${version} is not pinned to an exact X.Y.Z"
  elif ! printf '%s\n' "${version}" | awk -F . '{ exit !($1 > 11 || ($1 == 11 && ($2 > 5 || ($2 == 5 && $3 >= 1)))) }'; then
    fail "typescript: npm@${version} is older than 11.5.1, the first with trusted publishing"
  fi
  if [ -n "${publish}" ] && [ "${install}" -ge "${publish}" ]; then
    fail "typescript: npm is installed at line ${install}, after the publish at line ${publish}"
  fi
fi

# C#.
step="Check NUGET_USER is set"
guard="$(line_of "${csharp}" "- name: ${step}")"
tests="$(line_of "${csharp}" 'scripts/test-client-csharp\.sh')"
if [ -z "${guard}" ]; then
  fail "csharp: ${csharp} has no step '${step}'"
elif [ -z "${tests}" ] || [ "${guard}" -ge "${tests}" ]; then
  fail "csharp: the step '${step}' must come before the tests"
else
  if ! grep -q 'NUGET_USER: \${{ secrets\.NUGET_USER }}' "${csharp}"; then
    fail "csharp: the step '${step}' is not given secrets.NUGET_USER"
  fi
  step_script "${csharp}" "${step}" >"${work}/guard.sh"
  if env NUGET_USER= sh -e "${work}/guard.sh" >"${work}/out" 2>&1; then
    fail "csharp: the step passes with an empty NUGET_USER"
  fi
  for said in '::error::' 'NUGET_USER' 'docs/operators/release.md'; do
    grep -qF -- "${said}" "${work}/out" || fail "csharp: the failing step does not print '${said}'"
  done
  if ! env NUGET_USER=someone sh -e "${work}/guard.sh" >"${work}/out" 2>&1; then
    fail "csharp: the step fails with NUGET_USER set"
    cat "${work}/out" >&2
  fi
fi

if [ "${failures}" -ne 0 ]; then
  exit 1
fi
echo "test-release-workflows: npm can publish with a trusted publisher; a missing NUGET_USER stops the C# release early"
