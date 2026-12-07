---
id: T-0180
type: task
nature: remediation
title: Leave the compiled tests and the test fixture out of the npm package, with a test of what npm would pack
status: done
parent: S-0049
owner: alex
created: 2026-12-07T21:28:59Z
updated: 2026-12-07T21:33:32Z
transitions:
  - to: ready
    at: 2026-12-07T21:31:03Z
    by: agent-S-0049
  - to: in-progress
    at: 2026-12-07T21:31:03Z
    by: agent-S-0049
  - to: done
    at: 2026-12-07T21:33:32Z
    by: agent-S-0049
stream: S-0049
tags: [client-typescript]
touches: [client-typescript/package.json, client-typescript/src/package.test.ts, design/system/release.md]
usage:
  source: log
  seconds: 149
  estimated: true
  priced_by: harness
  models:
    - model: claude-sonnet-5-5
      input: 14
      output: 2838
      cache_read: 728208
      cache_write: 27918
      cost: 0.2091
---
# T-0180 Leave the compiled tests and the test fixture out of the npm package, with a test of what npm would pack

## Work

Write `client-typescript/src/package.test.ts` first and see it fail. It runs `npm pack --dry-run --json` in the package folder, after the build, and reads the list of files npm would publish. It fails when that list holds a compiled test or the fixture `fake-workload-api`, when a listed `.js` or `.d.ts` file imports a package that `package.json` does not name in `dependencies`, or when the entry point is missing.

Then exclude them in `client-typescript/package.json` with negated entries in `files`: `!dist/**/*.test.*` and `!dist/fake-workload-api.*`. Leave `tsconfig.json` alone: `npm test` runs the compiled tests from `dist`, so they must still be built there.

`npm test` already runs in `scripts/test-client-typescript.sh`, in CI, and in `release-client-typescript.yml` before the publish, so no script or workflow changes.

Add the rule and the test that holds it to the table under "What a publish depends on" in `design/system/release.md`.

This task waits for no other.

## Done when

- The new test failed on the package as it was, and passes with the change.
- `npm pack --dry-run` lists `dist/index.js` and `dist/index.d.ts`, and no compiled test and no `fake-workload-api` file.
- `scripts/test-client-typescript.sh` passes.
- `design/system/release.md` names the rule and its test.

## Notes
