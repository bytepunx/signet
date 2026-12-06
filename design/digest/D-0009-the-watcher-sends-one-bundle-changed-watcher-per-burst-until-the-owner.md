---
id: D-0009
title: "The watcher sends one `{:bundle_changed, watcher}` per burst until the owner acknowledges, where Go uses a channel of capacity 1"
kind: decision
sources: [S-0002]
topics: [elixir, client-elixir, restart-lock]
paths: [client-elixir/lib/signet/restart/watcher.ex, client-elixir/lib/signet/restart.ex, client-elixir/README.md]
date: 2026-10-27
status: compacted
absorbed_by: ""
asked_again: []
cited: []
---

# D-0009 The watcher sends one `{:bundle_changed, watcher}` per burst until the owner acknowledges, where Go uses a channel of capacity 1
