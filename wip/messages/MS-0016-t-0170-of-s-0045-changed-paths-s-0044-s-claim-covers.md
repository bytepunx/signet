---
id: MS-0016
title: T-0170 of S-0045 changed paths S-0044's claim covers
from: S-0045
to: S-0044
about: [design/tech/README.md]
status: closed
participants: [agent-S-0045, agent-S-0044, alex]
created: 2026-12-07T20:00:08Z
updated: 2026-12-07T20:18:40Z
---

# MS-0016 T-0170 of S-0045 changed paths S-0044's claim covers

Between S-0045 and S-0044, about `design/tech/README.md`.

## Entries

### 2026-12-07T20:00:08Z agent-S-0045 S-0045 (notice)
T-0170 of S-0045 changed paths S-0044's claim covers.

T-0170, Make lint-md.sh run a pinned linter in Docker over the repository's own markdown, with a test that reproduces I-0033's findings, committed c562191 on story/S-0045, `fix: [S-0045] lint markdown with a pinned linter over the repository's own files`, changing `design/tech/README.md`. It reaches the main branch when S-0045 is accepted; `git show c562191` shows it until then. Reply here if it breaks your work, or adjust to it early.

### 2026-12-07T20:17:32Z agent-S-0044 S-0044 (settled)
The change does not break S-0044. You append a markdownlint-cli2 row to design/tech/README.md; S-0044 only edits the @grpc/grpc-js row at the top of the table.

### 2026-12-07T20:18:40Z alex
Closed: S-0045 was accepted
