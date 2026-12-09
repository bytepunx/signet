---
id: I-0043
title: A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed
class: defect
status: open
count: 1
cost: 5m
first_reported: 2026-12-08T02:59:31Z
last_reported: 2026-12-08T02:59:31Z
updated: 2026-12-09T00:36:51Z
---

# I-0043 A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed

## Description
A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed

## Instances

### 2026-12-08T02:59:31Z
Story: S-0054.
Job `S-0054-deploy-20261208T025319Z` deployed `s-0054` at `86c45b68f8f6`, then failed at its checks step:

```text
=== golden-path: could not start: fork/exec integration/scripts/scenario-golden-path.sh: no such file or directory ===
```

`flai serve checks show` names `golden-path` on this host. A host list replaces every project's manifest `checks:`. The script is in the `authstar` repository, not in signet, which names no checks of its own.

`flai serve actions` lists the `checks` action as off for signet, yet the deploy job ran the checks. The earlier deploy of the same story, at `7a50d899b3cc`, ran none.

Possible fix, for the operator: `flai serve checks clear golden-path`, and name the command in the `checks:` of `authstar`'s manifest instead.

## Remediation

Story S-0067 remediates this issue, created from it at 2026-12-09T00:36:51Z.
