---
id: TH-0106
title: flai serve could not promote main into the kluster's default namespace
anchor:
  path: system-flow.yaml
status: resolved
participants: [flai serve]
created: 2026-12-09T15:14:53Z
updated: 2026-12-09T15:21:32Z
---

# TH-0106 flai serve could not promote main into the kluster's default namespace

On system-flow.yaml.

## Entries

### 2026-12-09T15:14:53Z flai serve
flai serve's promotion of main into the default namespace `signet` at a commit not resolved failed before its first step, with no exit code. Its log is no log.

```text
the kept kubeconfig /home/alex/git/bytepunx/signet/.flai-cache/kluster/kubeconfig does not reach the cluster signet-local (its server https://127.0.0.1:40728 did not answer as the cluster: dial tcp 127.0.0.1:40728: connect: connection refused), and flai could not read whether the cluster runs, to write it again: kluster status, for the cluster signet-local from kluster.yaml in /home/alex/git/bytepunx/signet, failed: exit status 1; run kluster status there to see why
Error: list clusters: runtime failed to list nodes: docker failed to get containers with labels 'map[app:k3d]': failed to list containers: Cannot connect to the Docker daemon at unix:///var/run/docker.sock. Is the docker daemon running?
Usage:
  kluster status [flags]

Flags:
  -h, --help   help for status

Global Flags:
      --config string     Config file path (default: ./kluster.yaml)
      --provider string   Cluster provider: k3d (local) or kind (CI) (default "k3d")

list clusters: runtime failed to list nodes: docker failed to get containers with labels 'map[app:k3d]': failed to list containers: Cannot connect to the Docker daemon at unix:///var/run/docker.sock. Is the docker daemon running?; run flai kluster up
```

The default namespace keeps what the failed promotion left, and flai serve moves nothing. The next acceptance promotes again, and flai kluster promote does from a shell; this thread is resolved once a promotion passes.

### 2026-12-09T15:21:32Z flai serve
Resolved: flai serve promoted main into the default namespace signet at 19acb33d06c9.
