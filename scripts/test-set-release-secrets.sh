#!/usr/bin/env sh
# Tests scripts/set-release-secrets.sh against a fake gh on PATH. Needs no Docker,
# no network, and no real gh.
#
# check: signet's release secrets are shared from the organization, and
# gh secret list --repo does not list those, so check reported them all missing
# (I-0019). The fake answers the repository list and the organization endpoint
# from separate files, as GitHub keeps them. The managed names are read from the
# SECRETS line of the script, never copied.
#
#   scripts/test-set-release-secrets.sh
set -eu
cd "$(dirname "$0")/.."

script="scripts/set-release-secrets.sh"
managed="$(sed -n 's/^SECRETS="\(.*\)"$/\1/p' "${script}")"
if [ -z "${managed}" ]; then
  echo "FAIL: no SECRETS list found in ${script}" >&2
  exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin"

cat >"${work}/bin/gh" <<'FAKE'
#!/usr/bin/env sh
# Fake gh: repository secret names in $FAKE_DIR/repo, organization secret names
# shared with the repository in $FAKE_DIR/org. A missing file fails that call.
case "$*" in
  "auth status") ;;
  "secret list --repo example/repo --json name --jq .[].name")
    cat "${FAKE_DIR}/repo"
    ;;
  "api --paginate repos/example/repo/actions/organization-secrets --jq .secrets[].name")
    cat "${FAKE_DIR}/org"
    ;;
  *)
    echo "fake gh: unexpected call: $*" >&2
    exit 64
    ;;
esac
FAKE
chmod +x "${work}/bin/gh"

failures=0
fail() {
  echo "FAIL ${case_name}: $1" >&2
  sed 's/^/  | /' "${work}/out" >&2
  failures=$((failures + 1))
}

# new_case <name> — starts a case with both lists empty.
new_case() {
  case_name="$1"
  : >"${work}/repo"
  : >"${work}/org"
}

# run_check — runs check against the fake; leaves its output in out, its exit in status.
run_check() {
  status=0
  PATH="${work}/bin:${PATH}" FAKE_DIR="${work}" SIGNET_REPO=example/repo \
    "${script}" check >"${work}/out" 2>&1 || status=$?
}

expect_status() {
  [ "${status}" -eq "$1" ] || fail "expected exit $1, got ${status}"
}

expect_line() {
  grep -qxF "$1" "${work}/out" || fail "expected the line: $1"
}

expect_no_missing() {
  if grep -q '^missing' "${work}/out"; then
    fail "expected no missing line"
  fi
}

new_case "every name shared from the organization only"
for name in ${managed}; do echo "${name}" >>"${work}/org"; done
run_check
expect_status 0
expect_no_missing
for name in ${managed}; do expect_line "present  ${name} (organization)"; done

new_case "names split between the two lists"
list=repo
for name in ${managed}; do
  echo "${name}" >>"${work}/${list}"
  if [ "${list}" = repo ]; then list=org; else list=repo; fi
done
run_check
expect_status 0
expect_no_missing
while read -r name; do expect_line "present  ${name}"; done <"${work}/repo"
while read -r name; do expect_line "present  ${name} (organization)"; done <"${work}/org"

new_case "a name in neither list"
for name in ${managed}; do
  [ "${name}" = NUGET_USER ] || echo "${name}" >>"${work}/org"
done
run_check
expect_status 1
expect_line "missing  NUGET_USER"
[ "$(grep -c '^missing' "${work}/out")" -eq 1 ] || fail "expected one missing line"

new_case "the organization call failing"
for name in ${managed}; do echo "${name}" >>"${work}/repo"; done
rm "${work}/org"
run_check
expect_status 1
expect_no_missing
expect_line "error: 'gh api repos/example/repo/actions/organization-secrets' failed; nothing was checked"

new_case "the repository call failing"
rm "${work}/repo"
run_check
expect_status 1
expect_no_missing
expect_line "error: 'gh secret list --repo example/repo' failed; nothing was checked"

if [ "${failures}" -ne 0 ]; then
  exit 1
fi
echo "test-set-release-secrets: check counts repository and organization secrets"
