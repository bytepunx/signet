#!/usr/bin/env sh
# Tests where scripts/test-client-rust.sh mounts its volumes and where cargo
# builds, without a Docker daemon: a copy of the script runs in two scratch
# trees, each with a stub buf-generate.sh, and a fake `docker` first on PATH
# records every call.
# Asserts that no volume is mounted inside /app, where Docker would leave a
# root-owned folder in the checkout, and that cargo builds into a volume outside
# it. The release workflow runs the test script and then cargo publish on one
# runner, and the publish failed with Permission denied on client-rust/target.
# Asserts too that Cargo.lock exists, owned by the caller, before cargo runs:
# one the root container creates cannot be written by the caller afterwards.
# Asserts that each tree builds into its own directory of that volume, the same
# one on every run. Every tree is mounted at /app and cargo judges freshness by
# modification time, so in one directory a tree counted another's later build as
# its own and tested it (I-0023).
#
#   scripts/test-client-rust-mounts.sh
set -eu
cd "$(dirname "$0")/.."

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin"

cat >"${work}/bin/docker" <<'FAKE'
#!/usr/bin/env sh
echo "$*" >>"${FAKE_DOCKER_LOG}"
if [ ! -f "${FAKE_LOCK}" ]; then
  echo "fake docker: ${FAKE_LOCK} does not exist before the run" >&2
  exit 1
fi
FAKE
chmod +x "${work}/bin/docker"

# tree <name> — a scratch checkout holding a copy of the script.
tree() {
  mkdir -p "${work}/$1/scripts" "${work}/$1/client-rust"
  cp scripts/test-client-rust.sh "${work}/$1/scripts/"
  cat >"${work}/$1/scripts/buf-generate.sh" <<'STUB'
#!/usr/bin/env sh
exit 0
STUB
  chmod +x "${work}/$1/scripts/buf-generate.sh"
}

tree one
tree two

failures=0

fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# check <name> <tree> [command ...] — runs the tree's script with the given
# arguments and inspects every docker run it made. Adds the build directory of
# each run to ${work}/dirs-<tree>.
check() {
  name="$1"
  checkout="$2"
  shift 2
  : >"${work}/log"
  rm -f "${work}/${checkout}/client-rust/Cargo.lock"
  if ! FAKE_LOCK="${work}/${checkout}/client-rust/Cargo.lock" PATH="${work}/bin:${PATH}" FAKE_DOCKER_LOG="${work}/log" \
    "${work}/${checkout}/scripts/test-client-rust.sh" "$@" >"${work}/out" 2>&1; then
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
      *"-v signet-client-rust-target:/target "*"-e CARGO_TARGET_DIR=/target/"?*) ;;
      *) fail "${name}: cargo does not build into a directory of the target volume: ${call}" ;;
    esac
    dir="${call#*CARGO_TARGET_DIR=}"
    echo "${dir%% *}" >>"${work}/dirs-${checkout}"
  done <"${work}/log"
}

check "default test runs" one
check "a passed command" one cargo clippy
check "another checkout" two

one="$(sort -u "${work}/dirs-one")"
two="$(sort -u "${work}/dirs-two")"
if [ "$(printf '%s\n' "${one}" | wc -l)" -ne 1 ]; then
  fail "one checkout builds into more than one directory: ${one}"
fi
if [ "${one}" = "${two}" ]; then
  fail "two checkouts build into the same directory: ${one}"
fi

if [ "${failures}" -ne 0 ]; then
  echo "test-client-rust-mounts.sh: ${failures} failure(s)" >&2
  exit 1
fi
echo "test-client-rust-mounts.sh: passed"
