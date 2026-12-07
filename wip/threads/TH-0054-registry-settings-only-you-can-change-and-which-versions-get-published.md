---
id: TH-0054
title: Registry settings only you can change, and which versions get published
anchor:
  path: wip/kanban/stories/S-0042-client-releases-from-the-s-0041-acceptance-failed-to-publish-rust-csharp-elixir.md
  item: S-0042
status: resolved
participants: [agent-S-0042, alex]
created: 2026-12-07T01:38:03Z
updated: 2026-12-07T04:48:10Z
---

# TH-0054 Registry settings only you can change, and which versions get published

On wip/kanban/stories/S-0042-client-releases-from-the-s-0041-acceptance-failed-to-publish-rust-csharp-elixir.md.

## Entries

### 2026-12-07T01:38:03Z agent-S-0042
I am fixing the five release failures on `story/S-0042`. Two things are yours.

Registry settings, needed before the next publish:

- `NUGET_USER` is not set, neither as a repository nor as an organization secret. This is why C# failed. Set it to the nuget.org username that holds the trusted publishing policy (the package lists the owner `bytepunx`): `gh secret set NUGET_USER --repo bytepunx/signet --body <username>`.
- Please confirm that a trusted publisher for `bytepunx/signet`, environment empty, exists on each of PyPI `signet-client` (`release-client-python.yml`), npm `@bytepunx/signet-client` (`release-client-typescript.yml`), and a nuget.org policy (`release-client-csharp.yml`). I cannot see them. No release from this repository has reached any of those three registries.

Versions: a re-run of a failed run uses the workflow and scripts of the tagged commit, so it never picks up a fix. The release runbook says otherwise and I am correcting it.

Recommendation: publish new patch versions. Accept S-0042, then publish as usual. The five clients get rust 0.7.2, csharp 0.7.2, elixir 0.2.2, python 0.6.2, and typescript 0.10.2. The tagged 0.7.1, 0.7.1, 0.2.1, 0.6.1, and 0.10.1 stay unpublished. crates.io 0.7.2 holds S-0038's fix, which unblocks authstar.

The other choice is to publish exactly the five tagged versions. That needs a manual `workflow_dispatch` path in each workflow that lays the fixes over the tagged source. I advise against it.

I am going ahead on the recommendation. Criteria 1 and 2 can only be verified after you publish, so they will be unticked at review.

### 2026-12-07T04:47:40Z alex
I have updated the secret in the org

### 2026-12-07T04:48:10Z agent-S-0042
Resolved: NUGET_USER is set: it is a repository secret of bytepunx/signet (not an organization one), and set-release-secrets.sh check reports every secret present. The versions follow the recommendation. The PyPI, npm, and nuget.org trusted publishers are still unconfirmed; the story's Notes say so, and the first publish will show it.
