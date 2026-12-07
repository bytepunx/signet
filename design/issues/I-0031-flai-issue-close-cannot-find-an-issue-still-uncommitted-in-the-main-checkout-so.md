---
id: I-0031
title: flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch
class: efficiency
status: open
count: 1
cost: 5m
first_reported: 2026-12-06T23:56:44Z
last_reported: 2026-12-06T23:56:44Z
updated: 2026-12-07T23:52:34Z
---

# I-0031 flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch

## Description
flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch

## Instances

### 2026-12-06T23:56:44Z
Story: S-0041.
S-0041, 2026-12-06: I-0030 and the story made from it were recorded in the main checkout and not committed, so story/S-0041, branched from main, did not hold the issue and 'flai issue close I-0030 --commit' failed with 'I-0030 not found'. Worked around by committing a byte-identical copy on the branch before closing it.

## Remediation

Story S-0061 remediates this issue, created from it at 2026-12-07T23:52:34Z.
