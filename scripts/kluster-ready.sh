#!/usr/bin/env sh
# Say whether the Docker daemon and the project's cluster answer, before a story
# moves to review. flai serve deploys every story it moves to review (ADR-0292),
# whatever the story changes, and its `up` step reads `kluster status` before any
# script the manifest names. With the daemon stopped that step fails and flai
# sends the story back (I-0059). No script here runs before it, so none can stop
# it; this one lets a story's agent see the stopped daemon first and ask the
# operator. The rule that uses the answer is in
# design/conventions/work-management.md.
#
#   scripts/kluster-ready.sh
#
#   exit 0  the daemon answers and the cluster runs
#   exit 1  one of them does not; the output names it and the operator's remedy
#   exit 2  it could not tell: docker or flai is not on PATH, or it was given an argument
#
# It only reads: `docker info` and `flai kluster status --json`. It cannot close
# the race where the daemon stops after this answer and before the deploy.
set -eu

# Any exit before an answer is reached is 2, so a failure never reads as ready.
answer=2
trap 'exit "${answer}"' EXIT
trap 'exit 2' INT TERM

die() {
  echo "kluster-ready: $*" >&2
  exit 2
}

[ $# -eq 0 ] || die "takes no argument; usage: scripts/kluster-ready.sh"
command -v docker >/dev/null 2>&1 || die "docker is not on PATH, so it cannot tell whether the daemon answers"
command -v flai >/dev/null 2>&1 || die "flai is not on PATH, so it cannot tell whether the cluster runs"

# unready <what> <remedy> — the answer is 1: say what does not answer, and what
# the operator does about it. A story's agent cannot start either (flai guard
# refuses it kluster up), so the remedy is the operator's.
unready() {
  echo "kluster-ready: ${1}" >&2
  echo "Ask the operator on a thread on the story: ${2}" >&2
  echo "A deploy flai serve makes on the move to review fails at its up step until then (I-0059)." >&2
  answer=1
  exit 1
}

if ! docker_out="$(docker info 2>&1 >/dev/null)"; then
  unready "the Docker daemon does not answer: ${docker_out}" "start the Docker daemon on this host."
fi

if ! status="$(flai kluster status --json 2>&1)"; then
  unready "flai kluster status fails: ${status}" "check the daemon and the cluster, then run flai kluster up."
fi

# The status is one JSON object; running is a boolean.
case "${status}" in
  *'"running": true'* | *'"running":true'*)
    echo "kluster-ready: the Docker daemon answers and the cluster runs."
    answer=0
    ;;
  *)
    unready "the cluster does not run: flai kluster status reports it not running." "run flai kluster up on this host."
    ;;
esac
exit "${answer}"
