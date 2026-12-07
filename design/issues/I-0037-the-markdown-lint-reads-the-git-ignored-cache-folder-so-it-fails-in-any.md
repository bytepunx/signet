---
id: I-0037
title: "The markdown lint reads the git-ignored .cache folder, so it fails in any checkout that has run the C# tests"
class: defect
status: open
count: 1
cost: 8m
first_reported: 2026-12-07T20:36:10Z
last_reported: 2026-12-07T20:36:10Z
updated: 2026-12-07T20:36:10Z
---

# I-0037 The markdown lint reads the git-ignored .cache folder, so it fails in any checkout that has run the C# tests

## Description
The markdown lint reads the git-ignored .cache folder, so it fails in any checkout that has run the C# tests

## Instances

### 2026-12-07T20:36:10Z
Story: S-0044.
flai test failed with 147 lint findings, all in NuGet package READMEs under .cache/dotnet. Fixed in this story by T-0177: scripts/lint-md.sh excludes .cache, and scripts/test-lint-md.sh covers it.

## Remediation
