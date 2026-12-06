#!/usr/bin/env sh
# Sourced, not run: the lock that serializes the Elixir client's scripts in one
# worktree. They fetch and build into client-elixir/deps, _build/, and lib/gen/
# on the host, so two runs at once corrupt them (I-0012).
#
#   cd "$(dirname "$0")/.."
#   . scripts/elixir-lock.sh
#   elixir_lock_acquire
#
# The lock is the directory .flai-cache/locks/client-elixir under the working
# directory, which the caller has made its repository root, so worktrees do not
# wait for each other. The holder is the file owner.<pid> inside it. A mkdir
# lock rather than flock, which macOS does not ship.
#
# elixir_lock_acquire waits for a holder that is alive and takes the lock over
# from one that is not. It installs EXIT, INT, TERM, and HUP traps that release
# the lock, replacing any the caller had.
#
# SIGNET_ELIXIR_LOCK_TIMEOUT=3600  seconds to wait before giving up

# Releases the lock when this process holds it; otherwise does nothing.
elixir_lock_release() {
  if [ -n "${elixir_lock_dir:-}" ] && rm "${elixir_lock_dir}/owner.$$" 2>/dev/null; then
    rmdir "${elixir_lock_dir}" 2>/dev/null || true
  fi
}

# Waits for the lock and takes it; returns non-zero when it cannot.
elixir_lock_acquire() {
  elixir_lock_timeout="${SIGNET_ELIXIR_LOCK_TIMEOUT:-3600}"
  case "${elixir_lock_timeout}" in
    *[!0-9]*)
      echo "elixir-lock.sh: SIGNET_ELIXIR_LOCK_TIMEOUT is '${elixir_lock_timeout}'; set it to a whole number of seconds" >&2
      return 2
      ;;
  esac
  elixir_lock_dir="$(pwd)/.flai-cache/locks/client-elixir"
  if ! mkdir -p "${elixir_lock_dir%/*}"; then
    echo "elixir-lock.sh: could not make ${elixir_lock_dir%/*}; make it writable and run again" >&2
    return 1
  fi

  trap elixir_lock_release EXIT
  trap 'exit 129' HUP
  trap 'exit 130' INT
  trap 'exit 143' TERM

  elixir_lock_waited=0
  elixir_lock_ownerless=0
  elixir_lock_announced=0
  while :; do
    if mkdir "${elixir_lock_dir}" 2>/dev/null; then
      # Fails only when a waiter removed the still empty directory: try again.
      if touch "${elixir_lock_dir}/owner.$$" 2>/dev/null; then
        return 0
      fi
    fi

    elixir_lock_holder=""
    for elixir_lock_file in "${elixir_lock_dir}"/owner.*; do
      if [ -e "${elixir_lock_file}" ]; then
        elixir_lock_holder="${elixir_lock_file##*/owner.}"
      fi
    done

    if [ -n "${elixir_lock_holder}" ]; then
      elixir_lock_ownerless=0
      # Only the waiter whose rm succeeds removes the directory, so no waiter
      # can remove the lock another one has just taken.
      if ! kill -0 "${elixir_lock_holder}" 2>/dev/null &&
        rm "${elixir_lock_dir}/owner.${elixir_lock_holder}" 2>/dev/null; then
        echo "elixir-lock.sh: pid ${elixir_lock_holder} is no longer running; taking over its lock" >&2
        rmdir "${elixir_lock_dir}" 2>/dev/null || true
        continue
      fi
    else
      # A holder that died between mkdir and touch leaves an empty directory.
      # rmdir removes it only while it is still empty.
      elixir_lock_ownerless=$((elixir_lock_ownerless + 1))
      if [ "${elixir_lock_ownerless}" -ge 5 ]; then
        elixir_lock_ownerless=0
        if rmdir "${elixir_lock_dir}" 2>/dev/null; then
          echo "elixir-lock.sh: removed a lock that named no holder" >&2
          continue
        fi
      fi
    fi

    if [ "${elixir_lock_waited}" -ge "${elixir_lock_timeout}" ]; then
      echo "elixir-lock.sh: gave up after ${elixir_lock_timeout}s waiting for ${elixir_lock_dir} (holder pid ${elixir_lock_holder:-unknown}); let that run end or stop it, then run again, or raise SIGNET_ELIXIR_LOCK_TIMEOUT; remove the directory only when no Elixir script runs" >&2
      return 1
    fi
    if [ "${elixir_lock_announced}" -eq 0 ] && [ -n "${elixir_lock_holder}" ]; then
      elixir_lock_announced=1
      echo "elixir-lock.sh: waiting for pid ${elixir_lock_holder}, which runs an Elixir script in this worktree (up to ${elixir_lock_timeout}s)"
    fi
    sleep 1
    elixir_lock_waited=$((elixir_lock_waited + 1))
  done
}
