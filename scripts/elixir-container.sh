#!/usr/bin/env sh
# Sourced, not run: how the Elixir client's scripts run the toolchain image.
# Their containers run as the caller, so that what they write into the checkout,
# client-elixir/deps, _build/, and lib/gen/, is the caller's. As root they left
# folders there that git worktree remove could not delete, which stopped
# flai accept (I-0017).
#
#   cd "$(dirname "$0")/.."
#   . scripts/elixir-lock.sh
#   elixir_lock_acquire
#   . scripts/elixir-container.sh
#   elixir_container_prepare
#   elixir_docker_run -e MIX_ENV=test "${elixir_image}" mix test
#
# Take the lock first: elixir_container_prepare changes the folders it guards.

elixir_image="signet-client-elixir:toolchain"

# Gives the caller what a run as another user left in the three folders, which a
# run as the caller cannot write. Only this container runs as root.
elixir_take_back() {
  set --
  for elixir_dir in deps _build lib/gen; do
    if [ -e "client-elixir/${elixir_dir}" ]; then
      set -- "$@" "${elixir_dir}"
    fi
  done
  [ "$#" -gt 0 ] || return 0
  [ -n "$(cd client-elixir && find "$@" ! -user "$(id -u)" 2>/dev/null | head -n 1)" ] || return 0
  echo "elixir-container.sh: giving $* in client-elixir/ to the caller; another user owns files there"
  docker run --rm \
    -v "$(pwd)/client-elixir:/app" \
    -w /app \
    "${elixir_image}" chown -R -h "$(id -u):$(id -g)" "$@"
}

# Ensures the toolchain image, then takes back what earlier runs left.
elixir_container_prepare() {
  scripts/ensure-client-elixir-image.sh
  elixir_take_back
}

# Runs docker run as the caller, with the repository root at /repo and
# client-elixir/ as the working directory (buf.gen.yaml reads ../proto/proto,
# I-0028). The arguments are further docker run options, the image, and the
# command. The caller has no home in the image and cannot write the Hex home the
# image sets, so both point into the container's /tmp.
elixir_docker_run() {
  docker run --rm \
    --user "$(id -u):$(id -g)" \
    -e HOME=/tmp \
    -e HEX_HOME=/tmp/hex \
    -v "$(pwd):/repo" \
    -w /repo/client-elixir \
    "$@"
}
