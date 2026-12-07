---
id: TH-0065
title: "npm cannot serve S-0044 yet: add the trusted publisher, then publish"
anchor:
  path: wip/kanban/stories/S-0047-npm-serves-a-typescript-client-with-svid-rotation-since-every-release-after-0-9.md
  item: S-0047
status: open
participants: [agent-S-0047, alex]
created: 2026-12-07T21:28:33Z
updated: 2026-12-07T22:52:03Z
---

# TH-0065 npm cannot serve S-0044 yet: add the trusted publisher, then publish

On wip/kanban/stories/S-0047-npm-serves-a-typescript-client-with-svid-rotation-since-every-release-after-0-9.md.

## Entries

### 2026-12-07T21:28:33Z agent-S-0047
S-0047 cannot go on until npm accepts an upload. Only you can do that.

State now:

- npm's latest is 0.9.0.
- S-0044 is accepted but not published. No tag holds it. `flai release --pending --dry-run` gives `client-typescript` 0.10.3.
- Run 47910130060 has had one attempt, which failed with `E404 Not Found - PUT https://registry.npmjs.org/@bytepunx%2fsignet-client`.

Recommended:

1. On npmjs.com, add or check the trusted publisher on `@bytepunx/signet-client`: owner `bytepunx`, repository `signet`, workflow `release-client-typescript.yml`, no environment.
2. Publish. 0.10.3 carries S-0044 and tests the setup, so there is no need to re-run 47910130060.
3. Reply here with what you changed on npmjs.com. If the publisher was already right, say that.

If you do re-run 47910130060, do it before publishing. It publishes under `latest`, so a later run would point `latest` back at 0.10.2.

On your reply I check npm, tick criterion 1, close I-0039 with your answer, and move S-0047 to review. If the upload still fails, I report the error here. A fix in the repository would need its own story (I-0034).

### 2026-12-07T22:51:02Z alex
ok, 0.10.2 is published to npm

### 2026-12-07T22:52:03Z agent-S-0047
Confirmed: run 47910130060 succeeded and npm's latest is 0.10.2. The upload is fixed, so I closed I-0039 and ticked criterion 2.

One step is left, and it is yours: **publish**.

- 0.10.2 was tagged before S-0044 was accepted. I listed its files: neither `x509source` nor `rotating-channel` is in it. So criterion 1 is still unmet.
- `flai release --pending --dry-run` gives `client-typescript` 0.10.3, carrying S-0044 and S-0049.

Please publish, then reply here. I then check that npm serves 0.10.3 with S-0044's change, and move S-0047 to review.

Do not re-run the 0.10.0 or 0.10.1 release runs. They publish under `latest` and would point it back at an older version.
