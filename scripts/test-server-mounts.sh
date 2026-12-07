#!/usr/bin/env sh
# Tests that scripts/test-server.sh leaves no build output in the checkout,
# without a Docker daemon: a copy of the script runs in a scratch tree, with
# stubs for the scripts it calls and a fake `docker` and `git` first on PATH.
# Asserts that no volume is mounted inside /app, and that make build writes
# outside it, by the BINARY_DIR the script passes and by what server/Makefile
# then does with it. This is I-0017: the containers run as root, so the build
# left a root-owned server/bin in the story worktree and `git worktree remove`
# failed with Permission denied.
#
#   scripts/test-server-mounts.sh
set -eu
cd "$(dirname "$0")/.."

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin" "${work}/scripts" "${work}/server"
cp scripts/test-server.sh "${work}/scripts/"
cp server/Makefile "${work}/server/"

for stub in "${work}/scripts/buf-generate.sh" "${work}/scripts/check-server-chart.sh" "${work}/bin/git"; do
  printf '#!/usr/bin/env sh\nexit 0\n' >"${stub}"
  chmod +x "${stub}"
done

# Logs the arguments of each call on one line.
cat >"${work}/bin/docker" <<'FAKE'
#!/usr/bin/env sh
printf '%s' "$*" | tr '\n' ' ' >>"${FAKE_DOCKER_LOG}"
echo >>"${FAKE_DOCKER_LOG}"
FAKE
chmod +x "${work}/bin/docker"

failures=0

fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

: >"${work}/log"
if ! PATH="${work}/bin:${PATH}" FAKE_DOCKER_LOG="${work}/log" \
  "${work}/scripts/test-server.sh" >"${work}/out" 2>&1; then
  fail "script exited non-zero"
  cat "${work}/out" >&2
fi

while IFS= read -r call; do
  case "${call}" in
    *:/app/*) fail "a volume is mounted inside /app: ${call}" ;;
  esac
done <"${work}/log"

build="$(grep ' make build' "${work}/log" || true)"
if [ -z "${build}" ]; then
  fail "make build was not run"
else
  case "${build}" in
    *" BINARY_DIR="*)
      dir="${build##* BINARY_DIR=}"
      dir="${dir%% *}"
      ;;
    # The Makefile's own default, relative to the mounted folder.
    *) dir="bin" ;;
  esac
  case "${dir}" in
    /app | /app/*) fail "make build writes into the mounted folder: ${dir}" ;;
    /*)
      # Every folder the Makefile makes or writes to must be the one passed.
      if ! make -n -C "${work}/server" build "BINARY_DIR=${dir}" >"${work}/make" 2>&1; then
        fail "make -n build failed"
        cat "${work}/make" >&2
      elif ! awk -v dir="${dir}" '
        { for (i = 1; i < NF; i++)
            if ($i == "-o" || $i == "-p") {
              written++
              if ($(i + 1) != dir && index($(i + 1), dir "/") != 1) bad = 1
            } }
        END { exit (bad || !written) ? 1 : 0 }' "${work}/make"; then
        fail "server/Makefile does not build into BINARY_DIR=${dir}"
        cat "${work}/make" >&2
      fi
      ;;
    *) fail "make build writes into the mounted folder: ${dir} is relative to /app" ;;
  esac
fi

if [ "${failures}" -ne 0 ]; then
  echo "test-server-mounts.sh: ${failures} failure(s)" >&2
  exit 1
fi
echo "test-server-mounts.sh: passed"
