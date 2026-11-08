#!/usr/bin/env sh
# Tests scripts/kluster-build.sh without a Docker daemon: a fake `docker` first
# on PATH records every call. Asserts the build arguments, the images file, that
# an old images file is replaced, and the refusals when FLAI_KLUSTER_IMAGES or
# FLAI_KLUSTER_TAG is unset.
#
#   scripts/test-kluster-build.sh
set -eu
cd "$(dirname "$0")/.."

root="$(pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin"

cat >"${work}/bin/docker" <<'EOF'
#!/usr/bin/env sh
echo "$*" >>"${FAKE_DOCKER_LOG}"
case "$1" in
  build) ;;
  *) echo "fake docker: unexpected call: $*" >&2; exit 2 ;;
esac
EOF
chmod +x "${work}/bin/docker"

failures=0

# expect <name> <want> <got>
expect() {
  if [ "$2" = "$3" ]; then
    echo "ok   $1"
  else
    echo "FAIL $1: want '$2', got '$3'" >&2
    failures=$((failures + 1))
  fi
}

# run_build [VAR=value ...] — runs the script with only the given variables set
# and sets `code` to its exit status.
run_build() {
  : >"${work}/log"
  set +e
  env -i PATH="${work}/bin:${PATH}" FAKE_DOCKER_LOG="${work}/log" "$@" \
    "${root}/scripts/kluster-build.sh" >"${work}/out" 2>&1
  code=$?
  set -e
}

images="${work}/images"
base="FLAI_KLUSTER_NAMESPACE=s-0035"

# A build writes the image reference to the images file and builds the signetd
# target from server/. The old content of the file is replaced.
echo "stale" >"${images}"
run_build "${base}" FLAI_KLUSTER_TAG=s-0035-0123456789ab FLAI_KLUSTER_IMAGES="${images}"
expect "build exits 0" "0" "${code}"
expect "docker build arguments" \
  "build --target signetd -t ghcr.io/bytepunx/signetd:s-0035-0123456789ab server" \
  "$(cat "${work}/log")"
expect "images file holds the reference" \
  "ghcr.io/bytepunx/signetd:s-0035-0123456789ab" "$(cat "${images}")"

# The default namespace builds the same image under main's tag.
rm -f "${images}"
run_build FLAI_KLUSTER_NAMESPACE=signet FLAI_KLUSTER_TAG=main-0123456789ab FLAI_KLUSTER_IMAGES="${images}"
expect "default namespace exits 0" "0" "${code}"
expect "default namespace images file" \
  "ghcr.io/bytepunx/signetd:main-0123456789ab" "$(cat "${images}")"

# Refusals exit 2, name the variable, and build nothing.
run_build "${base}" FLAI_KLUSTER_TAG=s-0035-0123456789ab
expect "unset FLAI_KLUSTER_IMAGES exits 2" "2" "${code}"
if grep -q FLAI_KLUSTER_IMAGES "${work}/out"; then
  echo "ok   unset FLAI_KLUSTER_IMAGES names the variable"
else
  echo "FAIL unset FLAI_KLUSTER_IMAGES does not name the variable" >&2
  failures=$((failures + 1))
fi
expect "unset FLAI_KLUSTER_IMAGES builds nothing" "" "$(cat "${work}/log")"

rm -f "${images}"
run_build "${base}" FLAI_KLUSTER_IMAGES="${images}"
expect "unset FLAI_KLUSTER_TAG exits 2" "2" "${code}"
if grep -q FLAI_KLUSTER_TAG "${work}/out"; then
  echo "ok   unset FLAI_KLUSTER_TAG names the variable"
else
  echo "FAIL unset FLAI_KLUSTER_TAG does not name the variable" >&2
  failures=$((failures + 1))
fi
expect "unset FLAI_KLUSTER_TAG builds nothing" "" "$(cat "${work}/log")"
if [ -e "${images}" ]; then
  echo "FAIL unset FLAI_KLUSTER_TAG wrote the images file" >&2
  failures=$((failures + 1))
else
  echo "ok   unset FLAI_KLUSTER_TAG writes no images file"
fi

if [ "${failures}" -gt 0 ]; then
  echo "test-kluster-build.sh: ${failures} failed" >&2
  exit 1
fi
echo "test-kluster-build.sh: all passed"
