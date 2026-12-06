---
id: D-0032
title: "The kluster build script makes one image, `signetd`, not `components`: the chart runs only `signetd`"
kind: decision
sources: [S-0035]
topics: [kluster, docker, scripts, server]
paths: [scripts/kluster-build.sh, system-flow.yaml]
date: 2026-11-09
status: absorbed
absorbed_by: "docs/operators/kluster.md#build"
asked_again: []
cited: [TH-0045]
---

# D-0032 The kluster build script makes one image, `signetd`, not `components`: the chart runs only `signetd`

S-0035 chose one build in the manifest's kluster block, not a `components` list, because the chart runs only `signetd`. The echo images belong to the smoke-test story of E-0003.

> One build, not `components`: the chart runs only `signetd`. The echo images belong to the smoke-test story of E-0003.

Source: S-0035 narrative, Decisions (wip/archive/agents/S-0035.md).
