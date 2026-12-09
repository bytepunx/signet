#!/usr/bin/env sh
# Tests scripts/kluster-ready.sh with a fake `docker` and a fake `flai` first on
# PATH: no Docker, no cluster, no network. Each case sets what the fakes answer
# and asserts the script's exit and what it names. The I-0059 case is S-0079's:
# the daemon is stopped, so the script exits 1 and names it, before a deploy
# fails at its up step.
#
#   scripts/test-kluster-ready.sh
set -eu
cd "$(dirname "$0")/.."

script="$(pwd)/scripts/kluster-ready.sh"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir -p "${work}/bin" "${work}/empty"

# The fakes read DOCKER_INFO ("ok" or "down") and FLAI_STATUS ("running",
# "stopped", or "fail").
cat >"${work}/bin/docker" <<'SH'
#!/usr/bin/env sh
[ "$1" = info ] || { echo "fake docker: unexpected $*" >&2; exit 99; }
if [ "${DOCKER_INFO}" = down ]; then
  echo "Cannot connect to the Docker daemon at unix:///var/run/docker.sock. Is the docker daemon running?" >&2
  exit 1
fi
echo "Server: Docker Engine"
SH
cat >"${work}/bin/flai" <<'SH'
#!/usr/bin/env sh
[ "$1 $2 $3" = "kluster status --json" ] || { echo "fake flai: unexpected $*" >&2; exit 99; }
case "${FLAI_STATUS}" in
  running) printf '{\n  "name": "signet-local",\n  "exists": true,\n  "running": true\n}\n' ;;
  stopped) printf '{\n  "name": "signet-local",\n  "exists": true,\n  "running": false\n}\n' ;;
  fail) echo "kluster status: cannot reach the cluster" >&2; exit 1 ;;
esac
SH
chmod +x "${work}/bin/docker" "${work}/bin/flai"

failures=0
# A PATH of the fakes and the system tools the script needs, never the host's docker or flai.
base_path="${work}/bin:/usr/bin:/bin"

# expect <name> <want-exit> <want-text> <docker-info> <flai-status> [args] — runs the script; sets out.
expect() {
  name="$1" want="$2" text="$3" docker_info="$4" flai_status="$5"
  shift 5
  set +e
  out="$(PATH="${base_path}" DOCKER_INFO="${docker_info}" FLAI_STATUS="${flai_status}" "${script}" "$@" 2>&1)"
  code=$?
  set -e
  if [ "${code}" != "${want}" ]; then
    echo "FAIL ${name}: want exit ${want}, got ${code}:" >&2
    echo "${out}" >&2
    failures=$((failures + 1))
    return 0
  fi
  case "${out}" in
    *"${text}"*) echo "ok   ${name}" ;;
    *)
      echo "FAIL ${name}: output lacks '${text}':" >&2
      echo "${out}" >&2
      failures=$((failures + 1))
      ;;
  esac
}

expect "the daemon answers and the cluster runs" 0 "the Docker daemon answers and the cluster runs" ok running
# I-0059: S-0079's deploy failed at its up step with this daemon error.
expect "I-0059, a stopped daemon" 1 "the Docker daemon does not answer" down running
expect "a stopped daemon names the daemon's own error" 1 "Cannot connect to the Docker daemon" down running
expect "a stopped daemon names the remedy" 1 "start the Docker daemon on this host" down running
expect "a stopped daemon is not asked about the cluster" 1 "the Docker daemon does not answer" down fail
expect "a cluster that does not run" 1 "the cluster does not run" ok stopped
expect "a cluster that does not run names the remedy" 1 "run flai kluster up on this host" ok stopped
expect "a failing kluster status" 1 "cannot reach the cluster" ok fail
expect "an argument" 2 "takes no argument" ok running now

# docker or flai missing is "could not tell", never ready.
set +e
out="$(PATH="${work}/empty" /bin/sh "${script}" 2>&1)"
code=$?
set -e
if [ "${code}" = 2 ]; then
  echo "ok   no docker on PATH"
else
  echo "FAIL no docker on PATH: want exit 2, got ${code}: ${out}" >&2
  failures=$((failures + 1))
fi
mkdir -p "${work}/only-docker"
cp "${work}/bin/docker" "${work}/only-docker/"
set +e
out="$(PATH="${work}/only-docker" /bin/sh "${script}" 2>&1)"
code=$?
set -e
case "${code}:${out}" in
  2:*"flai is not on PATH"*) echo "ok   no flai on PATH" ;;
  *)
    echo "FAIL no flai on PATH: want exit 2 naming flai, got ${code}: ${out}" >&2
    failures=$((failures + 1))
    ;;
esac

if [ "${failures}" -ne 0 ]; then
  echo "test-kluster-ready: ${failures} failed" >&2
  exit 1
fi
echo "test-kluster-ready: every case passed"
