---
id: T-0169
type: task
nature: remediation
title: Clear the two markdown lint findings in I-0012 and I-0020
status: backlog
parent: S-0045
owner: alex
created: 2026-12-07T19:15:19Z
updated: 2026-12-07T19:15:19Z
transitions: []
stream: S-0045
tags: [docs, ci]
touches: [design/issues/I-0012-concurrent-flai-test-runs-in-one-worktree-corrupt-client-elixir-deps-so-later.md, design/issues/I-0020-flai-serve-s-kluster-deploy-fails-at-the-namespace-step-kubectl-cannot-verify.md]
---
# T-0169 Clear the two markdown lint findings in I-0012 and I-0020

## Work

- In the I-0012 file, line 22, put `_build`, and the other paths and commands in that sentence, in backticks. This clears MD037.
- In the I-0020 file, line 22, put the bare URL `https://127.0.0.1:41154` in backticks. This clears MD034.
- Change the markup only. The words of an instance are the record.
- Lint every tracked markdown file again and fix any finding that reached main since 2026-12-07, when these two were the only ones.

Waits for no task.

## Done when

- `markdownlint-cli2` with `.markdownlint.yaml` reports no finding in any tracked markdown file.

## Notes
