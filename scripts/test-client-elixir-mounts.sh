#!/usr/bin/env sh
# Tests, without a Docker daemon, that every container the Elixir publish and
# integration scripts run can reach the schema: a fake `docker` first on PATH
# records each call, and for each `docker run` this asserts that the host folder
# mounted and the working directory chosen resolve the directory input of
# client-elixir/buf.gen.yaml to proto/proto. This is I-0028: both scripts
# mounted client-elixir/ alone, so stub generation, and with it
# release-client-elixir.yml, failed with "stat ../proto/proto".
#
#   scripts/test-client-elixir-mounts.sh
set -eu
cd "$(dirname "$0")/.."

root="$(pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin"

# Logs "<host dir>|<container dir>|<working dir>|<image and command>" per run.
cat >"${work}/bin/docker" <<'FAKE'
#!/usr/bin/env sh
case "$1" in
  image) echo "${FAKE_LABEL}"; exit 0 ;;
  run) shift ;;
  *) echo "fake docker: unexpected call: $*" >&2; exit 2 ;;
esac
host="" target="" workdir="/app"
while [ "$#" -gt 0 ]; do
  case "$1" in
    --rm) shift ;;
    -v) host="${2%%:*}"; target="${2#*:}"; shift 2 ;;
    -w) workdir="$2"; shift 2 ;;
    -e) shift 2 ;;
    *) break ;;
  esac
done
echo "${host}|${target}|${workdir}|$*" >>"${FAKE_DOCKER_LOG}"
FAKE
chmod +x "${work}/bin/docker"

if command -v sha256sum >/dev/null 2>&1; then
  hash="$(sha256sum client-elixir/Dockerfile | cut -d ' ' -f 1)"
else
  hash="$(shasum -a 256 client-elixir/Dockerfile | cut -d ' ' -f 1)"
fi

input="$(sed -n 's/^  - directory: //p' client-elixir/buf.gen.yaml)"
failures=0

# check <name> <script> [args ...] — runs the script against the fake docker and
# requires each `docker run` to resolve buf.gen.yaml's input on the host.
check() {
  name="$1"
  script="$2"
  shift 2
  : >"${work}/log"
  if ! env -u SIGNET_REBUILD PATH="${work}/bin:${PATH}" FAKE_DOCKER_LOG="${work}/log" \
    FAKE_LABEL="${hash}" HEX_API_KEY=not-a-key "${root}/scripts/${script}" "$@" >"${work}/out" 2>&1; then
    echo "FAIL ${name}: script exited non-zero" >&2
    cat "${work}/out" >&2
    failures=$((failures + 1))
    return
  fi
  if ! grep -q ' buf generate$' "${work}/log"; then
    echo "FAIL ${name}: no 'buf generate' run" >&2
    cat "${work}/log" >&2
    failures=$((failures + 1))
    return
  fi
  while IFS='|' read -r host target workdir command; do
    case "${workdir}" in
      "${target}") inside="" ;;
      "${target}"/*) inside="${workdir#"${target}"/}" ;;
      *) inside="outside-the-mount" ;;
    esac
    # ".." must not climb above the mounted folder, where the container has
    # nothing of the host's.
    if [ "${inside}" != "client-elixir" ] || [ "${host}" != "${root}" ] ||
      [ ! -d "${host}/${inside}/${input}" ]; then
      echo "FAIL ${name}: '${command}' runs in ${workdir} with ${host} at ${target}, where ${input} is not the schema" >&2
      failures=$((failures + 1))
      return
    fi
  done <"${work}/log"
  echo "ok   ${name}"
}

check "publish dry run reaches the schema" publish-client-elixir.sh --dry-run client-elixir/v0.0.0
check "publish reaches the schema" publish-client-elixir.sh client-elixir/v0.0.0
check "integration tests reach the schema" integration-client-elixir.sh

if [ "${failures}" -gt 0 ]; then
  echo "test-client-elixir-mounts.sh: ${failures} failed" >&2
  exit 1
fi
echo "test-client-elixir-mounts.sh: all passed"
