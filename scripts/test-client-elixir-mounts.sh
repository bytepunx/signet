#!/usr/bin/env sh
# Tests, without a Docker daemon, how the Elixir test, integration, and publish
# scripts run their containers: copies of them run in a scratch tree, with a
# fake `docker` first on PATH that records each `docker run`. Asserts that
#
# - each run resolves the directory input of client-elixir/buf.gen.yaml to
#   proto/proto. This is I-0028: publish and integration mounted client-elixir/
#   alone, so stub generation, and with it release-client-elixir.yml, failed
#   with "stat ../proto/proto".
# - each run is the caller's, with HOME and HEX_HOME under the container's /tmp.
#   This is I-0017: runs as root left client-elixir/deps, _build/, and lib/gen/
#   root-owned, and git worktree remove could not delete them.
# - when another user owns files in those folders, one run as root gives them to
#   the caller before any other, and no such run is made otherwise. A fake `id`
#   makes the caller someone else, so no file has to be root's.
#
#   scripts/test-client-elixir-mounts.sh
set -eu
cd "$(dirname "$0")/.."

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
tree="${work}/tree"
mkdir -p "${work}/bin" "${work}/other" "${tree}/scripts" "${tree}/client-elixir/lib" "${tree}/proto"
for script in test-client-elixir.sh integration-client-elixir.sh publish-client-elixir.sh \
  elixir-container.sh elixir-lock.sh ensure-client-elixir-image.sh; do
  cp "scripts/${script}" "${tree}/scripts/"
done
cp client-elixir/Dockerfile client-elixir/buf.gen.yaml "${tree}/client-elixir/"
cp -R proto/proto "${tree}/proto/"

# Logs "<user>|<host dir>|<container dir>|<working dir>|<-e values>|<image and command>" per run.
cat >"${work}/bin/docker" <<'FAKE'
#!/usr/bin/env sh
case "$1" in
  image) echo "${FAKE_LABEL}"; exit 0 ;;
  run) shift ;;
  *) echo "fake docker: unexpected call: $*" >&2; exit 2 ;;
esac
user="" host="" target="" workdir="/app" envs=" "
while [ "$#" -gt 0 ]; do
  case "$1" in
    --rm) shift ;;
    --user) user="$2"; shift 2 ;;
    -v) host="${2%%:*}"; target="${2#*:}"; shift 2 ;;
    -w) workdir="$2"; shift 2 ;;
    -e) envs="${envs}$2 "; shift 2 ;;
    -*) echo "fake docker: unknown option: $1" >&2; exit 2 ;;
    *) break ;;
  esac
done
echo "${user}|${host}|${target}|${workdir}|${envs}|$*" >>"${FAKE_DOCKER_LOG}"
FAKE

# A caller who owns nothing in the scratch tree.
other_uid=$(($(id -u) + 1))
other_gid=$(($(id -g) + 1))
cat >"${work}/other/id" <<FAKE
#!/usr/bin/env sh
case "\$1" in
  -u) echo ${other_uid} ;;
  -g) echo ${other_gid} ;;
  *) echo "fake id: unexpected call: \$*" >&2; exit 2 ;;
esac
FAKE
chmod +x "${work}/bin/docker" "${work}/other/id"

if command -v sha256sum >/dev/null 2>&1; then
  hash="$(sha256sum client-elixir/Dockerfile | cut -d ' ' -f 1)"
else
  hash="$(shasum -a 256 client-elixir/Dockerfile | cut -d ' ' -f 1)"
fi

input="$(sed -n 's/^  - directory: //p' client-elixir/buf.gen.yaml)"
failures=0

fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# check <name> <owner> <left> <script> [args ...] — makes the folders named in
# <left> under client-elixir/, runs the script as <owner> (self, or other, who
# does not own them), and inspects every docker run it made. As other, with
# folders left, the first run must give exactly those to the caller.
check() {
  name="$1"
  owner="$2"
  left="$3"
  script="$4"
  shift 4
  failed_before="${failures}"

  rm -rf "${tree}/client-elixir/deps" "${tree}/client-elixir/_build" "${tree}/client-elixir/lib/gen"
  for dir in ${left}; do
    mkdir -p "${tree}/client-elixir/${dir}"
    : >"${tree}/client-elixir/${dir}/file"
  done

  path="${work}/bin:${PATH}"
  caller="$(id -u):$(id -g)"
  take_back=""
  if [ "${owner}" = other ]; then
    path="${work}/other:${path}"
    caller="${other_uid}:${other_gid}"
    if [ -n "${left}" ]; then
      take_back="|${tree}/client-elixir|/app|/app| |signet-client-elixir:toolchain chown -R -h ${caller} ${left}"
    fi
  fi

  : >"${work}/log"
  if ! env -u SIGNET_REBUILD -u MIX_ENV PATH="${path}" FAKE_DOCKER_LOG="${work}/log" \
    FAKE_LABEL="${hash}" HEX_API_KEY=not-a-key "${tree}/scripts/${script}" "$@" >"${work}/out" 2>&1; then
    fail "${name}: script exited non-zero"
    cat "${work}/out" >&2
    return
  fi
  if ! grep -q ' buf generate$' "${work}/log"; then
    fail "${name}: no 'buf generate' run"
    cat "${work}/log" >&2
    return
  fi

  if [ -n "${take_back}" ]; then
    first="$(head -n 1 "${work}/log")"
    if [ "${first}" != "${take_back}" ]; then
      fail "${name}: the first run does not give ${left} to ${caller}: ${first}"
      return
    fi
    sed 1d "${work}/log" >"${work}/runs"
  else
    cp "${work}/log" "${work}/runs"
  fi

  while IFS='|' read -r user host target workdir envs command; do
    if [ "${user}" != "${caller}" ]; then
      fail "${name}: '${command}' runs as '${user:-the image user, root}', not as the caller ${caller}"
      return
    fi
    case "${envs}" in
      *" HOME=/tmp "*) ;;
      *) fail "${name}: '${command}' has no writable HOME: ${envs}"; return ;;
    esac
    case "${envs}" in
      *" HEX_HOME=/tmp/hex "*) ;;
      *) fail "${name}: '${command}' has no writable HEX_HOME: ${envs}"; return ;;
    esac
    case "${workdir}" in
      "${target}") inside="" ;;
      "${target}"/*) inside="${workdir#"${target}"/}" ;;
      *) inside="outside-the-mount" ;;
    esac
    # ".." must not climb above the mounted folder, where the container has
    # nothing of the host's.
    if [ "${inside}" != "client-elixir" ] || [ "${host}" != "${tree}" ] ||
      [ ! -d "${host}/${inside}/${input}" ]; then
      fail "${name}: '${command}' runs in ${workdir} with ${host} at ${target}, where ${input} is not the schema"
      return
    fi
  done <"${work}/runs"

  [ "${failures}" -ne "${failed_before}" ] || echo "ok   ${name}"
}

all="deps _build lib/gen"
check "tests run as the caller" self "${all}" test-client-elixir.sh
check "a passed command runs as the caller" self "${all}" test-client-elixir.sh mix format
check "integration tests run as the caller" self "${all}" integration-client-elixir.sh
check "publish dry run runs as the caller" self "${all}" publish-client-elixir.sh --dry-run client-elixir/v0.0.0
check "publish runs as the caller" self "${all}" publish-client-elixir.sh client-elixir/v0.0.0
check "tests take back another user's folders" other "${all}" test-client-elixir.sh
check "integration tests take back another user's folders" other "${all}" integration-client-elixir.sh
check "publish takes back another user's folders" other "${all}" publish-client-elixir.sh --dry-run client-elixir/v0.0.0
check "only the folders that exist are taken back" other "_build" test-client-elixir.sh
check "a fresh checkout has nothing to take back" other "" test-client-elixir.sh

if [ "${failures}" -gt 0 ]; then
  echo "test-client-elixir-mounts.sh: ${failures} failed" >&2
  exit 1
fi
echo "test-client-elixir-mounts.sh: all passed"
