---
id: I-0031
title: flai issue close cannot find an issue still uncommitted in the main checkout, so the story remediating it must copy the file onto its branch
class: efficiency
status: closed
count: 1
cost: 5m
first_reported: 2026-12-06T23:56:44Z
last_reported: 2026-12-06T23:56:44Z
updated: 2026-12-08T03:16:15Z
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
Closed 2026-12-08T03:16:15Z: S-0061: two project rules in design/conventions/continuous-improvement.md. A story for an issue in the main checkout is made with flai issue story --autocommit, so the issue is on main before the branch is cut; and a close that still answers not found has a written way out. flai itself is unchanged: on 1.115.16 flai issue close reads only the checkout it runs in, so an issue left uncommitted in the main checkout is still not found. system-flow records that as its I-0427.
