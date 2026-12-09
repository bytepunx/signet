---
title: Deploying signet into the local kluster
updated: 2026-12-09
status: active
topics: [kluster, deployment, testing]
---

# Deploying signet into the local kluster

`flai serve` deploys each story in review into a namespace of its own in the project's local k3d cluster, made by `bytepunx/kluster`, and deploys main into the default namespace on each acceptance. How flai runs the cluster is in system-flow's `design/system/kluster.md`. This page covers what this project's scripts do, and what they need: three that build, deploy, and tear down, and one that [checks the deploy](#checks).

The `kluster:` block of `system-flow.yaml` names the first three:

```yaml
kluster:
  config: kluster.yaml
  build: [scripts/kluster-build.sh]
  deploy: [scripts/kluster-deploy.sh]
  teardown: [scripts/kluster-teardown.sh]
```

## Which `kluster:` block flai reads

flai takes these commands from the `system-flow.yaml` of the main checkout, not from the story being deployed. It runs them in the story's worktree. This was checked on 2026-12-08 with flai 1.115.16: a branch that added `--dry-run` to `deploy` was still installed for real.

| A story branch changes | A deploy of the story shows the change |
|------------------------|----------------------------------------|
| A script the block names, or what that script reads in the checkout | Yes |
| The block: a command or its arguments | No. The change takes effect once the story is accepted. |

So the block keeps naming the three scripts, and a change in what is built, deployed, or torn down goes inside them. Making flai read the block of the checkout it deploys is a change to flai, which belongs to system-flow.

### Try a change to the block before acceptance

This is for the operator: it uses the kubeconfig of the whole cluster, which no agent may use. Run the commands the branch's block names, with the arguments it gives them. The example runs the block as it stands above.

Start a new shell in the main checkout, with the cluster up. The namespace is one of its own, so what flai deploys for the story is left alone.

```sh
cd .flai-cache/worktrees/S-nnnn
export KUBECONFIG="$PWD/../../kluster/kubeconfig"
export FLAI_KLUSTER_NAMESPACE=try-s-nnnn
export FLAI_KLUSTER_TAG="try-$(git rev-parse --short=12 HEAD)"
export FLAI_KLUSTER_IMAGES="$(mktemp)"
```

flai gives a job more variables than these, listed in system-flow's `design/system/kluster.md`. Set any other that a new command reads.

Build, then import the images into every node, as flai does:

```sh
scripts/kluster-build.sh
docker ps --filter label=k3d.cluster=signet-local --format '{{.Names}} {{.Label "k3d.role"}}' |
  awk '$2 == "server" || $2 == "agent" { print $1 }' |
  while read -r node; do
    xargs docker save <"$FLAI_KLUSTER_IMAGES" | docker exec -i "$node" ctr -n k8s.io images import -
  done
```

Deploy, and check what the change was for:

```sh
scripts/kluster-deploy.sh
```

Remove it all, then close the shell:

```sh
scripts/kluster-teardown.sh
kubectl delete namespace "$FLAI_KLUSTER_NAMESPACE"
rm "$FLAI_KLUSTER_IMAGES"
```

## When a story deploys

A story's agent asks `flai serve` for a deploy of its story in progress only when there is something to check there: the branch changes what the deploy reads, or an acceptance criterion needs a running system. It tears the namespace down once that is checked. The rule is under Project additions in [work-management.md](../../design/conventions/work-management.md#project-additions).

`scripts/kluster-needed.sh`, run in the story's worktree, answers the first question. It compares the working tree with the commit where the branch left `main`.

| Exit | Meaning |
|------|---------|
| `0` | A deploy is needed. It lists the paths that call for it. |
| `1` | No deploy is needed. |
| `2` | It could not tell, as without a local `main`. |

The paths that call for a deploy are `server/` (but its markdown and `_test.go` files), `scripts/kluster-env.sh`, `kluster-build.sh`, `kluster-deploy.sh`, `kluster-teardown.sh`, `kluster.yaml`, and the `kluster:` block of `system-flow.yaml`. A deploy [does not show a change to the block](#which-kluster-block-flai-reads), so a branch that changes nothing else asks for none.

Stories in progress share `kluster.agent_namespaces` namespaces, two while the manifest does not set it. A deploy a story's agent asks for beyond that is refused. `flai kluster deployments` shows which stories hold one, and the last refusal. The deploy `flai serve` makes of each story in review is unchanged, and does not count against the limit.

A teardown asked with `--job`, or with the MCP tool `kluster_teardown`, while a deploy or checks job of the story waits or runs is answered with that job, and queues nothing. The namespace then stays. So a story's agent asks only once those jobs have ended, and the [rule](../../design/conventions/work-management.md#project-additions) says how to read the answer. If `flai kluster deployments` still lists a story's namespace after its agent finished with it, run `flai kluster teardown S-nnnn`. A running deploy job was seen to do this with flai 1.115.17 on 2026-12-08; that a waiting job and a checks job do too is from reading flai's source. Queuing the teardown behind the other job is a change to flai, which belongs to system-flow.

## When the Docker daemon is stopped

`flai serve` deploys every story it moves to review, whatever the story changes (ADR-0292 in system-flow), and the `up` step of that deploy runs `flai kluster status` before any script the `kluster:` block names. With the Docker daemon stopped, that step fails and flai sends the story back to its agent on a thread. This happened to S-0079 and S-0080 ([I-0059](../../design/issues/I-0059-flai-serve-s-kluster-deploy-of-a-story-that-needs-none-fails-at-the-up-step.md)). No script in this repository runs before that step, so none can skip it, and asking for no deploy does not avoid it.

What a story's agent can do is see the stopped daemon first. `scripts/kluster-ready.sh`, run before the move to review, reads `docker info` and `flai kluster status --json` and changes nothing.

| Exit | Meaning |
|------|---------|
| `0` | The Docker daemon answers and the cluster runs. |
| `1` | One does not. The output names it, quotes the daemon's own error, and says what the operator does. |
| `2` | It could not tell: `docker` or `flai` is not on `PATH`, or it was given an argument. |

On exit 1 the agent asks the operator on a thread on the story, and does not move the story to review until the operator has started the daemon (or run `flai kluster up` for a cluster that does not run) and the script exits 0. A story's agent cannot start either: `flai guard` refuses it `kluster up`. The [rule](../../design/conventions/work-management.md#project-additions) is under Project additions in `work-management.md`.

The script cannot close the gap between its answer and the deploy: a daemon that stops after the script exits 0 still fails the deploy at its `up` step. Skipping the deploy of a story that needs none, or telling a stopped daemon from a failed deploy, is a change to flai, which belongs to system-flow.

## Prerequisites

| Tool | Used by |
|------|---------|
| `docker` | `kluster-build.sh`, `kluster-checks.sh` |
| `helm` | `kluster-deploy.sh`, `kluster-teardown.sh`, `kluster-checks.sh` |
| `kubectl` | `kluster-deploy.sh`, `kluster-teardown.sh`, `kluster-checks.sh` |
| `timeout` (coreutils) | `kluster-checks.sh` |

A script exits 127 naming a missing tool. The scripts run on the host, as the operator.

## Names

`scripts/kluster-env.sh` defines the names the scripts share.

| Name | Default namespace (`signet`) | A story's namespace (`s-0035`) |
|------|------------------------------|--------------------------------|
| Helm release | `signet` | `signet-s-0035` |
| Image | `ghcr.io/bytepunx/signetd:main-<12 hex digits>` | `ghcr.io/bytepunx/signetd:s-0035-<12 hex digits>` |
| Master key secret | `signet-master-key` (field `master.key`) | the same, in the story's namespace |
| Database and audit secret | `signet-secrets` (`SIGNET_DB_CONN_STRING`, `SIGNET_AUDIT_CHAIN_KEY`) | the same, in the story's namespace |

The release name carries the namespace because the chart's ClusterRole and ClusterRoleBinding are cluster-scoped and named after the release: two namespaces cannot share one release name.

| Setting | Where | Default | Meaning |
|---------|-------|---------|---------|
| `SIGNET_KLUSTER_TRUST_DOMAIN` | Environment of the deploy | `dev.cluster.local` | The SPIFFE trust domain, kluster's default |
| `SIGNET_KLUSTER_UNSEAL_ATTEMPTS` | Environment of the deploy | `24` | Checks of the log for the unseal line |
| `SIGNET_KLUSTER_POLL_SECONDS` | Environment of the deploy and of the checks | `5` for the deploy, `1` for the checks | Seconds between the deploy's checks of the log, or the checks' looks for the port-forward |
| `SIGNET_KLUSTER_FORWARD_ATTEMPTS` | Environment of the checks | `30` | Looks for the port-forward before the checks give up |
| `SIGNET_KLUSTER_CALL_TIMEOUT` | Environment of the checks | `60` | Seconds the admin call may take |

## Build

`scripts/kluster-build.sh` builds the `signetd` target of `server/Dockerfile` with the context `server/`, and lists the image in the file `FLAI_KLUSTER_IMAGES` names. flai loads it into every node of the cluster. Only `signetd` is built: the chart runs only it.

## Deploy

`scripts/kluster-deploy.sh` is idempotent. A second run at a new commit upgrades the release in place.

Before it changes anything, it asks the cluster's API server for its version. When that fails, it prints `kubectl`'s error and exits 1, with nothing applied. For an untrusted certificate it also names the cause and the remedy: see [the runbook](#when-kubectl-does-not-trust-the-api-certificate).

Then it:

1. Makes the namespace.
1. Makes the master key secret and the database and audit secret, each only when absent, so a redeploy keeps the master key and the audit chain key.
1. Runs `helm upgrade --install` of `server/deploy/helm/signet` with the values of kluster's own signet addon: the SPIRE socket, auto-unseal, the in-chart CockroachDB, and admin cluster access without TLS (a disposable local cluster). The image is the one flai loaded, with `image.pullPolicy=Never`. One value is added to the addon's: `signet.adminSubjects`, which [lets the namespace's `signet-admin` administer](#admin-access).
1. Waits for the CockroachDB StatefulSet and the Deployment, then for `unsealed via Kubernetes Secret` in signetd's log, and fails with the last log lines when it does not appear.
1. Prints the release, namespace, image, chart version, and the in-cluster names of the workload port (`<release>.<namespace>.svc.cluster.local:8443`) and the admin port (`:8444`).

`scripts/kluster-deploy.sh --dry-run` renders the chart with `helm template` and writes nothing to the cluster.

## When kubectl does not trust the API certificate

The deploy fails with this, in `flai kluster log S-nnnn --step deploy`:

```text
tls: failed to verify certificate: x509: certificate signed by unknown authority
```

The kubeconfig flai gave the job does not match the cluster. The change being deployed is not the cause, and every story's deploy fails the same way until it is fixed. On 2026-12-06 four stories' deploys failed like this. Why the certificate stopped matching was not established.

Fix it on the host, in the project's main checkout:

1. Run `flai kluster up`. For a running cluster it recreates nothing: it writes the kubeconfig again. Then deploy again, with `flai kluster deploy S-nnnn` for a story. `main` is deployed again at the next acceptance.
1. If it refuses because the cluster is stopped, start the cluster's containers, then run `flai kluster up` again. `docker ps --all --filter name=k3d-signet-local` lists them, and `docker start <name>` starts one.
1. If the deploy still fails the same way, run `flai kluster down`, then `flai kluster up`. This is the last resort: it destroys the cluster and all its data, in every namespace. The bring-up takes minutes.

To keep it from happening, run `flai kluster up` after Docker or the host restarts, before the next deploy. The cluster's API port can change when its containers restart, leaving the old one in the kubeconfig. That is not known to be what happened on 2026-12-06. A connection refused by the API server after a restart has the same remedy.

flai writes the kubeconfig, so this project's scripts do not fetch or replace one.

## Admin access

Each deploy allows one identity to run admin commands against it: the `signet-admin` ServiceAccount the chart makes in the same namespace. The deploy sets `signet.adminSubjects=serviceaccount:<namespace>:signet-admin`, in the default namespace and in each story's. Nobody else is granted: one namespace's account cannot administer another namespace's signet. This setting is this project's addition to the values it copies from kluster's own signet addon.

The server still needs a token for that account with the audience `signet`. Anyone who may create such a token in the namespace may therefore administer its signet. That is meant for this disposable cluster only.

### Try an admin command

Run these from the repository root, with `kubectl` pointed at the cluster. For a story's namespace, `flai kluster env S-nnnn` prints the variables that point it there, and `flai kluster exec S-nnnn -- <command>` runs one command with them. Local port 8444 must be free. Wait for the port-forward to print `Forwarding from` before you run a `signet` command.

```sh
ns=signet        # a story's namespace: s-0035
release=signet   # a story's release: signet-s-0035
(cd server && go build -o ../bin/signet ./cmd/signet)
kubectl port-forward --namespace "$ns" "deployment/$release" 8444:8444 &
TOKEN="$(kubectl create token signet-admin --namespace "$ns" --audience signet --duration 10m)"
bin/signet repo list --server localhost:8444 --token "$TOKEN"
```

A new deploy has no repositories, and `repo list` says so. To push plain config, commit a file laid out as `config/<namespace>/<service>.yaml` to a scratch repository and push it:

```sh
scratch="$(mktemp -d)"
git -C "$scratch" init
mkdir -p "$scratch/config/demo"
echo 'greeting: hello' >"$scratch/config/demo/echo.yaml"
git -C "$scratch" add config
git -C "$scratch" commit -m demo
bin/signet bundle push "$scratch" --config-path config/ --server localhost:8444 --token "$TOKEN"
```

Then stop the port-forward with `kill %1` and remove the scratch repository.

## Checks

A deploy that passed says the release installed. The check says signet in the namespace answers. The `checks:` list of `system-flow.yaml` names it:

```yaml
checks:
  - name: kluster
    command: [scripts/kluster-checks.sh]
```

`scripts/kluster-checks.sh` reads `FLAI_KLUSTER_NAMESPACE`, which also gives the release name, and `KUBECONFIG`, both as flai gives them to a checks run. It stops at the first of its steps that fails:

1. Runs `helm test` on the namespace's release. The chart's test pod (`templates/tests/test-connection.yaml`) connects to the workload port through the Service.
1. Builds the `signet` CLI of the checkout, the `signet` target of `server/Dockerfile`. The host needs no Go.
1. Makes a token for the namespace's [`signet-admin`](#admin-access), good for ten minutes. It is never printed.
1. Forwards a free local port to the admin port.
1. Runs `signet repo list` through it. It fails when the call is refused or signet is not reached, and changes nothing.

A failure prints the failing command's output, then `kluster-checks.sh: FAILED at [n/5] <step>: <cause>`. A failed Helm test also prints the test pod's log. The script exits 1 for a failed step, 2 without its variables, and 127 without a tool.

### When flai runs the checks

flai runs them only while the `checks` host action is on, which the operator turns on with `flai serve enable checks`. With the `kluster` action on too, they run:

- after each deploy of a story that passes: of a story in review, or one its agent asked for
- when a story's agent asks for them alone, with `flai checks run S-nnnn --job` or the MCP tool `kluster_checks`

flai takes the `checks:` list from the main checkout, and runs it in the story's worktree. So a branch's change to the script is checked, and its change to the list is not until the story is accepted. A branch cut before the script was added fails the check until `flai stream sync S-nnnn` brings it in. One run may take 15 minutes unless the manifest or the host says otherwise.

A host can name its own list, with `flai serve checks set`. It belongs to one project, and runs in place of that project's manifest list, never merged with it. No other project's checks change. `flai serve checks show`, run in the main checkout, says which list applies.

A host-wide list, set with an older flai, reaches no project. While the host's configuration holds one, flai refuses every checks run on the host, for every project. `flai serve checks move --to <root>` moves it into the own checks of each project named, then removes it. `flai serve checks clear --host-wide` only removes it. These rules are from `flai serve checks --help`, read on 2026-12-09.

### Run the checks by hand

The namespace must be deployed. For a story's namespace, from the repository root:

```sh
flai kluster exec S-nnnn -- scripts/kluster-checks.sh
```

It runs the script of the story's worktree, with the namespace's variables and its own kubeconfig.

For the default namespace, which holds main, this is the operator's, since it uses the kubeconfig of the whole cluster. Run it from the root of the main checkout:

```sh
FLAI_KLUSTER_NAMESPACE=signet KUBECONFIG="$PWD/.flai-cache/kluster/kubeconfig" scripts/kluster-checks.sh
```

## Teardown

`scripts/kluster-teardown.sh` runs before flai deletes the namespace. It uninstalls the release when it exists, then deletes any `<release>-tokenreview` ClusterRole and ClusterRoleBinding left behind by an interrupted deploy. A release already gone is not an error. Each namespace has its own CockroachDB, so nothing in a shared service needs removing.

## Tests

`scripts/test-kluster-env.sh`, `test-kluster-build.sh`, `test-kluster-deploy.sh`, and `test-kluster-teardown.sh` run from `scripts/test.sh`. They put fake `docker`, `helm`, and `kubectl` first on `PATH`. The deploy test also renders the chart for real in the pinned `alpine/helm` image, so a value the chart's schema rejects fails there; it skips that part, with a message, when Docker or the image is not available.

`scripts/test-kluster-checks.sh` runs from `scripts/test.sh` too. With the same fakes and a fake `signet` CLI, it shows the checks passing, and failing at each step with the step and the cause named. It needs no cluster and no Docker.

`scripts/test-kluster-needed.sh` runs from `scripts/test.sh` too. It tests `kluster-needed.sh` against throwaway git repositories.

`scripts/test-kluster-ready.sh` runs from `scripts/test.sh` too. With a fake `docker` and a fake `flai`, it shows the script exiting 0, and exiting 1 for a stopped daemon, a cluster that does not run, and a failing status, and 2 when it cannot tell. It needs no Docker and no cluster.
