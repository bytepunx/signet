#!/usr/bin/env sh
# Tests where scripts/test-client-rust.sh mounts its volumes, without a Docker
# daemon: a copy of the script runs in a scratch tree, with a stub
# buf-generate.sh and a fake `docker` first on PATH that records every call.
# Asserts that no volume is mounted inside /app, where Docker would leave a
# root-owned folder in the checkout, and that cargo builds into a volume outside
# it. The release workflow runs the test script and then cargo publish on one
# runner, and the publish failed with Permission denied on client-rust/target.
# Asserts too that Cargo.lock exists, owned by the caller, before cargo runs:
# one the root container creates cannot be written by the caller afterwards.
#
#   scripts/test-client-rust-mounts.sh
set -eu
cd "$(dirname "$0")/.."

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin" "${work}/scripts" "${work}/client-rust"
cp scripts/test-client-rust.sh "${work}/scripts/"

cat >"${work}/scripts/buf-generate.sh" <<'STUB'
#!/usr/bin/env sh
exit 0
STUB

cat >"${work}/bin/docker" <<'FAKE'
#!/usr/bin/env sh
echo "$*" >>"${FAKE_DOCKER_LOG}"
if [ ! -f "${FAKE_LOCK}" ]; then
  echo "fake docker: ${FAKE_LOCK} does not exist before the run" >&2
  exit 1
fi
FAKE
chmod +x "${work}/scripts/buf-generate.sh" "${work}/bin/docker"

failures=0

fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# check <name> [command ...] — runs the script with the given arguments and
# inspects every docker run it made.
check() {
  name="$1"
  shift
  : >"${work}/log"
  rm -f "${work}/client-rust/Cargo.lock"
  if ! FAKE_LOCK="${work}/client-rust/Cargo.lock" PATH="${work}/bin:${PATH}" FAKE_DOCKER_LOG="${work}/log" \
    "${work}/scripts/test-client-rust.sh" "$@" >"${work}/out" 2>&1; then
    fail "${name}: script exited non-zero"
    cat "${work}/out" >&2
    return
  fi
  if [ ! -s "${work}/log" ]; then
    fail "${name}: docker was not run"
    return
  fi
  while IFS= read -r call; do
    case "${call}" in
      *:/app/*) fail "${name}: a volume is mounted inside /app: ${call}" ;;
    esac
    case "${call}" in
      *"-v signet-client-rust-target:/target "*"-e CARGO_TARGET_DIR=/target "*) ;;
      *) fail "${name}: cargo does not build into the target volume: ${call}" ;;
    esac
  done <"${work}/log"
}

check "default test runs"
check "a passed command" cargo clippy

if [ "${failures}" -ne 0 ]; then
  echo "test-client-rust-mounts.sh: ${failures} failure(s)" >&2
  exit 1
fi
echo "test-client-rust-mounts.sh: passed"
