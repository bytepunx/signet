---
id: I-0043
title: A kluster deploy of signet runs the host's golden-path check, whose script signet does not have, so the deploy job ends failed
class: defect
status: closed
count: 1
cost: 5m
first_reported: 2026-12-08T02:59:31Z
last_reported: 2026-12-08T02:59:31Z
updated: 2026-12-09T00:47:47Z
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
Closed 2026-12-09T00:47:47Z: Fixed outside signet, then confirmed here by S-0067. flai no longer reads a host-wide checks list for any project: a host's own list belongs to one project (system-flow ADR-0341), as `flai serve checks --help` says, and authstar keeps `golden-path` as its own host checks. signet's manifest has named its own `kluster` check since S-0066. Deploy job `S-0067-deploy-20261209T004313Z` ran that check alone at `ebce1c79b03e`, and it passed. No test in signet: the cause was in how flai picked the list. Not explained: why the S-0054 job ran checks while the `checks` action was listed as off. The journal records no checks run for the three deploys of S-0066, made while it was off.
