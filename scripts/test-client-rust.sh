#!/usr/bin/env sh
# Behavior tests for the Rust client, run inside Docker so nothing is installed
# on the host. Generates the stubs into client-rust/src/gen (gitignored) with
# scripts/buf-generate.sh, then with client-rust/ mounted at /app runs
# cargo test for the default features and for spiffe-workload. The cargo
# registry and the build output live in named volumes mounted outside /app.
# A volume mounted inside it leaves a root-owned folder in the checkout, and
# the release workflow's cargo publish, run after this on the same runner, then
# cannot write client-rust/target. Cargo.lock (gitignored) is made before the
# first run, because cargo writes it in place: the root container then leaves it
# owned by the user who ran this, who can write it again.
#
#   scripts/test-client-rust.sh                  # both cargo test runs
#   scripts/test-client-rust.sh cargo clippy     # any other command
set -eu
cd "$(dirname "$0")/.."

image="rust:1.90-bookworm"

echo "test-client-rust.sh: generating stubs"
scripts/buf-generate.sh client-rust

touch client-rust/Cargo.lock

run() {
  docker run --rm \
    -v "$(pwd)/client-rust:/app" \
    -v signet-client-rust-cargo:/usr/local/cargo/registry \
    -v signet-client-rust-target:/target \
    -e CARGO_TARGET_DIR=/target \
    -w /app \
    "${image}" "$@"
}

if [ "$#" -gt 0 ]; then
  echo "test-client-rust.sh: running $*"
  run "$@"
else
  echo "test-client-rust.sh: cargo test --all-targets"
  run cargo test --all-targets
  echo "test-client-rust.sh: cargo test --features spiffe-workload"
  run cargo test --features spiffe-workload
fi
