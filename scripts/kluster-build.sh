#!/usr/bin/env sh
# The manifest's kluster `build` command: builds the signetd image from the
# checkout flai is deploying and lists its reference in the file
# FLAI_KLUSTER_IMAGES names, so flai loads it into every node of the cluster.
#
#   scripts/kluster-build.sh
#
# Reads FLAI_KLUSTER_IMAGES (the file to write) and FLAI_KLUSTER_TAG (the image
# tag), which flai sets for a kluster build. Only signetd is built and loaded:
# the chart runs only signetd, and the echo images belong to the smoke tests.
set -eu
script_dir="$(cd "$(dirname "$0")" && pwd)"
cd "${script_dir}/.."

# shellcheck source=scripts/kluster-env.sh
. "${script_dir}/kluster-env.sh"

for var in FLAI_KLUSTER_IMAGES FLAI_KLUSTER_TAG; do
  eval "value=\${${var}:-}"
  if [ -z "${value}" ]; then
    echo "kluster-build.sh: ${var} is required: flai sets it for a kluster build" >&2
    exit 2
  fi
done

require_tool docker

echo "+ docker build --target signetd -t ${signet_image} server"
docker build --target signetd -t "${signet_image}" server

echo "${signet_image}" >"${FLAI_KLUSTER_IMAGES}"
echo "kluster-build.sh: built ${signet_image}, listed in ${FLAI_KLUSTER_IMAGES}"
