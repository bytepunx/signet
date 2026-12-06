#!/usr/bin/env sh
# Runs `buf generate` for one component inside the pinned bufbuild/buf image,
# so nothing is installed on a host or a runner beyond Docker. The repository
# root is mounted at /repo and buf runs in /repo/<component>, so a buf.gen.yaml
# input of a BSR module or of ../proto/proto both resolve.
#
#   scripts/buf-generate.sh client-python
#   scripts/buf-generate.sh server --template buf.gen.yaml
#
# The remote plugins run on the Buf Schema Registry (BSR), which rate limits
# anonymous calls. So a run the limit fails (resource_exhausted) is tried again,
# and the output of a run that passed is cached in signet-buf-generate/ inside
# the git common directory, which every worktree shares. Unchanged inputs are
# served from it without Docker or the BSR. The key is the buf image, the
# component, the arguments, the template, proto/buf.yaml, proto/buf.lock, and
# every file under proto/proto. Only a run with no arguments or --template, of a
# template whose one input is ../proto/proto and whose out: folders are all
# inside the component, is cached. Clear the cache with
#
#   rm -rf "$(git rev-parse --git-common-dir)/signet-buf-generate"
#
# BUF_TOKEN, when set, is passed through so remote plugins are not rate limited.
# BUF_GENERATE_NO_CACHE=1     neither reads nor writes the cache
# BUF_GENERATE_ATTEMPTS=3     calls in all while the BSR rate limits them
# BUF_GENERATE_RETRY_WAIT=20  seconds before the second call, doubling after
set -eu
cd "$(dirname "$0")/.."

image="bufbuild/buf:1.71.0"

if [ "$#" -lt 1 ]; then
  echo "buf-generate.sh: usage: scripts/buf-generate.sh <component> [buf generate args]" >&2
  exit 2
fi
component="$1"
shift

if [ ! -f "${component}/buf.gen.yaml" ]; then
  echo "buf-generate.sh: ${component}/buf.gen.yaml not found; name a component folder that has one (server, client-go, client-python, ...)" >&2
  exit 2
fi

attempts="${BUF_GENERATE_ATTEMPTS:-3}"
delay="${BUF_GENERATE_RETRY_WAIT:-20}"
case "${attempts}" in
  *[!0-9]* | 0)
    echo "buf-generate.sh: BUF_GENERATE_ATTEMPTS is '${attempts}'; set it to a whole number of 1 or more" >&2
    exit 2
    ;;
esac
case "${delay}" in
  *[!0-9]*)
    echo "buf-generate.sh: BUF_GENERATE_RETRY_WAIT is '${delay}'; set it to a whole number of seconds" >&2
    exit 2
    ;;
esac

# inputs <template> — the lines of its inputs: list, without indentation.
inputs() {
  awk '/^inputs:/ { listing = 1; next }
    /^[^ \t#-]/ { listing = 0 }
    listing && !/^[ \t]*(#|$)/ { sub(/^[ \t]+/, ""); sub(/[ \t]+$/, ""); print }' "$1"
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$@"
  else
    shasum -a 256 "$@"
  fi
}

# The template a cacheable run reads; empty for arguments that are never cached,
# since they can name inputs the key does not hash.
template=""
case "$#:${1:-}" in
  0:) template="buf.gen.yaml" ;;
  1:--template=*) template="${1#--template=}" ;;
  2:--template) template="$2" ;;
esac

entry=""
if [ "${BUF_GENERATE_NO_CACHE:-}" != "1" ] && [ -n "${template}" ] &&
  [ -f "${component}/${template}" ] &&
  [ "$(inputs "${component}/${template}")" = "- directory: ../proto/proto" ] &&
  # An out: that leaves the component would be lost with the scratch folder.
  ! grep -Eq "out:[[:space:]]*[\"']?(/|\.\.)" "${component}/${template}" &&
  { command -v sha256sum || command -v shasum; } >/dev/null 2>&1 &&
  gitdir="$(git rev-parse --git-common-dir 2>/dev/null)"; then
  key="$(
    {
      printf '%s\n' "${image}" "${component}" "$@"
      for file in "${component}/${template}" proto/buf.yaml proto/buf.lock; do
        [ ! -f "${file}" ] || sha256 "${file}"
      done
      find proto/proto -type f | LC_ALL=C sort | while IFS= read -r file; do
        sha256 "${file}"
      done
    } | sha256 | cut -d ' ' -f 1
  )"
  entry="$(cd "${gitdir}" && pwd)/signet-buf-generate/${key}.tar"
fi

if [ -n "${entry}" ] && [ -f "${entry}" ]; then
  tar -xmf "${entry}" -C "${component}"
  echo "buf-generate.sh: ${component}: inputs unchanged, used the cached output (no BSR call)"
  exit 0
fi

mkdir -p .cache/buf
scratch="$(mktemp -d .cache/buf/run.XXXXXX)"
partial=""
trap 'rm -rf "${scratch}" "${partial}"' EXIT
# A run to be cached generates apart, so that the entry holds only what it wrote.
[ -z "${entry}" ] || set -- "$@" --output "/repo/${scratch}/out"

echo "buf-generate.sh: buf generate in ${component} (${image})"
attempt=1
while :; do
  rm -rf "${scratch}/out"
  mkdir "${scratch}/out"
  status=0
  docker run --rm \
    --user "$(id -u):$(id -g)" \
    -e HOME=/repo/.cache/buf \
    -e BUF_CACHE_DIR=/repo/.cache/buf \
    ${BUF_TOKEN:+-e BUF_TOKEN} \
    -v "$(pwd):/repo" \
    -w "/repo/${component}" \
    "${image}" generate "$@" 2>"${scratch}/stderr" || status=$?
  cat "${scratch}/stderr" >&2
  [ "${status}" -ne 0 ] || break
  grep -q resource_exhausted "${scratch}/stderr" || exit "${status}"
  if [ "${attempt}" -ge "${attempts}" ]; then
    echo "buf-generate.sh: the BSR rate limit failed every attempt (${attempts})" >&2
    if [ -z "${BUF_TOKEN:-}" ]; then
      echo "buf-generate.sh: BUF_TOKEN is not set, so the calls were anonymous. Set BUF_TOKEN (CI takes it from the secret BSR_AUTH_TOKEN) in the environment of the process that runs this script, flai serve included, or wait and run again" >&2
    else
      echo "buf-generate.sh: BUF_TOKEN is set; wait and run again" >&2
    fi
    exit "${status}"
  fi
  echo "buf-generate.sh: the BSR rate limited attempt ${attempt} of ${attempts}; trying again in ${delay}s" >&2
  sleep "${delay}"
  delay=$((delay * 2))
  attempt=$((attempt + 1))
done

if [ -n "${entry}" ]; then
  cp -R "${scratch}/out/." "${component}/"
  # Written under another name and renamed, so no run reads half an entry.
  partial="${entry}.$$"
  if ! { mkdir -p "${entry%/*}" &&
    (cd "${scratch}/out" && find . -type f | tar -cf "${partial}" -T -) &&
    mv -f "${partial}" "${entry}"; }; then
    echo "buf-generate.sh: could not store the output as ${entry}; the next run generates again" >&2
  fi
fi
