#!/usr/bin/env sh
# Tests scripts/elixir-lock.sh in a temporary directory, without Docker. Each
# holder is a separate sh process that takes the lock, writes "start <pid>" to a
# log, sleeps, and writes "end <pid>". Holders started together must not overlap:
# this is I-0012, concurrent runs corrupting client-elixir/deps. Also asserts
# that a dead holder's lock and a lock with no holder are taken over, that a
# waiter gives up at its timeout, and that TERM releases the lock and stops the
# script.
#
#   scripts/test-elixir-lock.sh
set -eu
cd "$(dirname "$0")/.."

helper="$(pwd)/scripts/elixir-lock.sh"
work="$(mktemp -d)"
pids=""
cleanup() {
  for pid in ${pids}; do
    kill "${pid}" 2>/dev/null || true
  done
  rm -rf "${work}"
}
trap cleanup EXIT

# The helper takes the repository root from the working directory.
cd "${work}"
lock="${work}/.flai-cache/locks/client-elixir"
log="${work}/log"

cat >"${work}/holder.sh" <<'EOF'
set -eu
. "$1"
elixir_lock_acquire
echo "start $$" >>"$2"
sleep "$3"
echo "end $$" >>"$2"
EOF

failures=0
fail() {
  echo "FAIL $1: $2" >&2
  for file in "${log}" "${work}"/out.*; do
    [ ! -f "${file}" ] || sed "s|^|  ${file##*/}: |" "${file}" >&2
  done
  failures=$((failures + 1))
}

reset() {
  rm -rf "${work}/.flai-cache" "${work}"/out.*
  : >"${log}"
}

# hold <n> <seconds> [VAR=value ...] — starts a holder in the background with its
# output in out.<n>; its pid is in $!.
hold() {
  n="$1"
  seconds="$2"
  shift 2
  env SIGNET_ELIXIR_LOCK_TIMEOUT=60 "$@" \
    sh "${work}/holder.sh" "${helper}" "${log}" "${seconds}" >"${work}/out.${n}" 2>&1 &
  pids="${pids} $!"
}

# await_start — waits until a holder has the lock.
await_start() {
  tries=0
  until grep -q '^start ' "${log}"; do
    tries=$((tries + 1))
    [ "${tries}" -le 10 ] || return 1
    sleep 1
  done
}

# one_at_a_time <count> — the log is <count> pairs of start and end of one pid.
one_at_a_time() {
  awk -v count="$1" '
    NR % 2 == 1 { if ($1 != "start") bad = 1; pid = $2 }
    NR % 2 == 0 { if ($1 != "end" || $2 != pid) bad = 1 }
    END { exit (bad || NR != 2 * count) ? 1 : 0 }' "${log}"
}

# three_holders <name> — starts three at once and checks they ran in turn.
three_holders() {
  waiting=""
  for n in 1 2 3; do
    hold "${n}" 1
    waiting="${waiting} $!"
  done
  status=0
  for pid in ${waiting}; do
    wait "${pid}" || status=1
  done
  if [ "${status}" -ne 0 ]; then
    fail "$1" "a holder exited non-zero"
  elif ! one_at_a_time 3; then
    fail "$1" "two holders ran at once, or one did not run"
  elif [ -e "${lock}" ]; then
    fail "$1" "the lock was left behind"
  else
    echo "ok   $1"
  fi
}

reset
three_holders "three runs at once go one after the other"

reset
dead="$(sh -c 'echo $$')"
mkdir -p "${lock}"
: >"${lock}/owner.${dead}"
three_holders "a dead holder's lock is taken over by one waiter at a time"

name="a lock with no holder is taken over"
reset
mkdir -p "${lock}"
hold 1 0
if ! wait "$!"; then
  fail "${name}" "the holder exited non-zero"
elif ! one_at_a_time 1; then
  fail "${name}" "the holder did not run"
else
  echo "ok   ${name}"
fi

name="a waiter gives up at its timeout and leaves the lock"
reset
hold 1 4
first="$!"
if ! await_start; then
  fail "${name}" "the first holder never took the lock"
else
  hold 2 0 SIGNET_ELIXIR_LOCK_TIMEOUT=1
  if wait "$!"; then
    fail "${name}" "the waiter exited zero while the lock was held"
  elif ! grep -q "gave up after 1s.*holder pid ${first}" "${work}/out.2"; then
    fail "${name}" "the waiter did not say it gave up on pid ${first}"
  elif [ ! -e "${lock}/owner.${first}" ]; then
    fail "${name}" "the waiter removed the holder's lock"
  elif ! wait "${first}" || ! one_at_a_time 1; then
    fail "${name}" "the first holder did not finish alone"
  else
    echo "ok   ${name}"
  fi
fi

name="TERM releases the lock and stops the script"
reset
hold 1 2
first="$!"
if ! await_start; then
  fail "${name}" "the holder never took the lock"
else
  kill -TERM "${first}"
  status=0
  wait "${first}" || status=$?
  if [ "${status}" -ne 143 ]; then
    fail "${name}" "expected exit 143, got ${status}"
  elif grep -q '^end ' "${log}"; then
    fail "${name}" "the script went on after TERM"
  elif [ -e "${lock}" ]; then
    fail "${name}" "the lock was left behind"
  else
    echo "ok   ${name}"
  fi
fi

name="a timeout that is not a number is refused"
reset
hold 1 0 SIGNET_ELIXIR_LOCK_TIMEOUT=soon
if wait "$!"; then
  fail "${name}" "the holder exited zero"
elif grep -q '^start ' "${log}"; then
  fail "${name}" "the holder ran"
else
  echo "ok   ${name}"
fi

if [ "${failures}" -gt 0 ]; then
  echo "test-elixir-lock.sh: ${failures} failed" >&2
  exit 1
fi
echo "test-elixir-lock.sh: all passed"
