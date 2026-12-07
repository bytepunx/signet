#!/usr/bin/env sh
# Integration tests for the Elixir client, run inside Docker so nothing is
# installed on the host. Ensures the same toolchain image as
# scripts/test-client-elixir.sh (client-elixir/Dockerfile, which also installs
# the real sops binary; built only when missing or changed, see
# scripts/ensure-client-elixir-image.sh), then with the repository root mounted
# at /repo and client-elixir/ as the working directory (buf.gen.yaml reads
# ../proto/proto, I-0028): generates the stubs, fetches dependencies, and runs
# the tests under client-elixir/tests/integration/ with the :integration tag
# included, which mix test alone excludes. The containers run as the caller
# (scripts/elixir-container.sh, I-0017).
#
# One run holds scripts/elixir-lock.sh to its end, so a second Elixir script
# run in this worktree waits for the first (I-0012).
#
#   scripts/integration-client-elixir.sh
set -eu
cd "$(dirname "$0")/.."

. scripts/elixir-lock.sh
elixir_lock_acquire

. scripts/elixir-container.sh
elixir_container_prepare

run() {
  elixir_docker_run -e MIX_ENV="${MIX_ENV:-test}" "${elixir_image}" "$@"
}

echo "integration-client-elixir.sh: generating stubs"
run buf generate
run buf generate --template buf.gen.spiffe.yaml
echo "integration-client-elixir.sh: fetching dependencies"
run mix deps.get

echo "integration-client-elixir.sh: running tests/integration"
run mix test tests/integration --include integration
