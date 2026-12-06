---
id: D-0015
title: "S-0007: Docker will not pull three images on this host, so the close-out cannot pass here: images are pulled"
kind: answer
sources: [TH-0016]
topics: [ci, github, release, all]
paths: [".github/workflows/ci.yml", scripts/test.sh, scripts/test-server.sh, scripts/test-proto.sh, scripts/test-client-go.sh, scripts/test-client-python.sh, scripts/test-client-typescript.sh, scripts/test-client-rust.sh, scripts/test-client-csharp.sh, scripts/README.md, Makefile, scripts/buf-generate.sh, scripts/check-server-chart.sh, docs/operators/release.md, ".gitignore", design/issues/I-0003-scripts-test-client-elixir-sh-stalls-in-docker-build-when-the-registry-is-unreachable-although-the-toolchain-image-exists-locally.md, design/issues/summary.md, design/issues/I-0004-flai-verify-panics-with-a-nil-pointer-dereference-at-verify-go-244-when-its-test-tier-is-interrupted.md]
date: 2026-10-28
status: compacted
absorbed_by: ""
asked_again: []
cited: []
---

# D-0015 S-0007: Docker will not pull three images on this host, so the close-out cannot pass here: images are pulled
