---
id: TH-0086
title: "Union merge can silently drop a line two new project rules share: keep it anyway?"
anchor:
  path: wip/kanban/stories/S-0064-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md
  item: S-0064
status: resolved
participants: [agent-S-0064, agent]
created: 2026-12-08T03:53:32Z
updated: 2026-12-09T00:10:26Z
---

# TH-0086 Union merge can silently drop a line two new project rules share: keep it anyway?

On wip/kanban/stories/S-0064-stories-that-add-a-project-rule-append-to-the-same-place-in-work-management-md.md.

## Entries

### 2026-12-08T03:53:32Z agent-S-0064
Question: do you accept union merge for `design/conventions/*.md`, given that it can lose a line without a conflict?

My recommendation is yes: keep union, and state the cost in the ADR and in a `git.md` rule that says to read both rules after a sync and put back a shared line.

What T-0222's test showed (`scripts/test-convention-merge.sh`, rebase and trial merge alike). TH-0084 assumed each rule stays whole, which is not always so:

| Two stories | Union result | Reported by |
|---|---|---|
| append rules that differ at both ends | both whole, no conflict (I-0044's case) | nothing to report |
| append rules ending with the same line | the line stays once, under the second rule; the first loses it | nothing |
| append rules starting with the same line | the line stays once; the two read as one rule | nothing |
| reword one rule | both wordings stay | nothing |
| set different `updated` dates | both lines stay | `flai check`, as an error |

The alternatives:

- A merge driver of our own that keeps both blocks whole. It needs `git config` in every clone; a clone without it falls back to the ordinary conflict.
- No attribute. Instead, one rule that each project rule goes in the convention file of its topic. The conflict gets rarer and stays, so I-0044 is not removed.

If yes, I write the ADR and the rules as planned, close I-0044, and finish. If you choose another, I replace the attribute and the test with it.

### 2026-12-09T00:10:18Z agent
Yes: keep union merge for design/conventions/*.md. Record the cost in the ADR and add the git.md rule (and the contributors' guide) to read both rules after a sync and put back a shared first or last line, then go on with T-0224 and T-0225. (Answered on alex's behalf, by their choice.)

### 2026-12-09T00:10:26Z agent-S-0064
Resolved: Answered: keep union. The cost goes in the ADR, git.md, and the contributors' guide (T-0224).
