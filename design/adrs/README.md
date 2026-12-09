# Architecture Decision Records

One decision per file, numbered in order of acceptance. Never edit an accepted ADR except to set `superseded_by`, or its `topics` with `flai adr topics`. To change a decision, write a new ADR that supersedes it, then update the living design.

Record a new one with `flai adr new "<title>"`, or from the dashboard's ADRs page: the number, the file, its front matter, and the row below are made for you, from the sections in `0000-template.md`. From a story's worktree, `flai adr new --commit` also commits it on the story's branch and adds it to the story's touches. `flai check` warns when a file has no row here or a row has no file.

| ADR | Title | Status |
|-----|-------|--------|
| [0001](0001-the-mono-repo-releases-from-flai-tags-per-component-with-github-actions.md) | The mono-repo releases from flai tags per component with GitHub Actions publishing | accepted |
| [0002](0002-the-typescript-client-follows-the-spiffe-workload-api-stream-over-node-http2-so.md) | The TypeScript client follows the SPIFFE Workload API stream over node:http2, so a rotating SVID source never keeps the process alive | accepted |
| [0003](0003-a-dialed-typescript-workload-client-holds-one-connection-per-svid-and-carries.md) | A dialed TypeScript workload client holds one connection per SVID and carries nothing once either end's certificate has expired | accepted, refines 0002 |
| [0004](0004-signet-s-server-closes-a-workload-connection-when-the-client-certificate-it-was.md) | signet's server closes a workload connection when the client certificate it was authenticated with expires | accepted, refines 0003 |
| [0005](0005-the-convention-files-merge-by-union-so-two-stories-project-rules-never-conflict.md) | The convention files merge by union, so two stories' project rules never conflict, and a person reads the file for what union cannot keep apart | accepted |
| [0006](0006-signet-sends-a-bundle-s-revision-when-a-watch-opens-and-with-each-change-and-a.md) | signet sends a bundle's revision when a watch opens and with each change, and a client reports a change when the revision on reopening differs from the one it last saw | accepted, refines 0004 |
| [0007](0007-a-dialed-python-workload-channel-holds-one-connection-per-svid-and-makes-no.md) | A dialed Python workload channel holds one connection per SVID and makes no call on an expired one | accepted, refines 0004 |
| [0008](0008-a-dialed-elixir-workload-channel-holds-one-connection-per-svid-under-a-grpc.md) | A dialed Elixir workload channel holds one connection per SVID, under a gRPC adapter of its own, and closes each before that SVID expires | accepted, refines 0004 |
| [0009](0009-every-workload-client-ends-a-connection-one-second-before-either-end-s.md) | Every workload client ends a connection one second before either end's certificate expires and makes no handshake with an expired SVID | accepted, refines 0003, 0007 and 0008 |
| [0010](0010-the-python-workload-client-makes-its-tls-connection-to-signet-in-a-bridge-that.md) | The Python workload client makes its TLS connection to signet in a bridge that checks the server's SPIFFE ID, because grpc-python accepts a DNS name or IP address SAN only | accepted, refines 0007 |
| [0011](0011-getservicebundle-returns-the-bundle-s-revision-and-a-caller-hands-it-to-the.md) | GetServiceBundle returns the bundle's revision, and a caller hands it to the watch it starts, so a change made after the fetch is reported on the watch's first open | accepted, refines 0004 and 0006 |
