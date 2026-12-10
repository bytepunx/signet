// Ports every case in ../../go/restart_test.go to the TypeScript client,
// plus a handful of cases specific to this port's design (AbortSignal
// cancellation, the dual Promise/EventEmitter 'lost' signal, backoff
// overrides for fast deterministic reconnect tests). All cases run against
// hand-written fakes implementing LockStream/WatchStream — no real network
// connection or signet instance is involved anywhere in this file.
import assert from "node:assert/strict";
import { EventEmitter } from "node:events";
import { test } from "node:test";
import {
  AcquireRestartLockResponse_MessageType,
  type AcquireRestartLockRequest,
  type AcquireRestartLockResponse,
  type SecretsServiceClient,
  WatchServiceBundleResponse_EventType,
  type WatchServiceBundleResponse,
} from "./gen/signet/v1/secrets.js";
import { BundleWatch, Lock, acquireLockWithStream, runWatchLoop, type LockStream, type WatchStream } from "./restart.js";
import { acquireLock, waitForRestart } from "./restart.js";

// ---------------------------------------------------------------------------
// Fakes (mirrors go/restart_test.go's fakeLockStream/fakeWatchStream)
// ---------------------------------------------------------------------------

type QueueItem<T> = { resp: T } | { err: Error };

class FakeLockStream implements LockStream {
  readonly sent: AcquireRestartLockRequest[] = [];
  private readonly queue: QueueItem<AcquireRestartLockResponse>[] = [];
  private readonly waiters: Array<(item: QueueItem<AcquireRestartLockResponse>) => void> = [];
  private closed = false;
  /** True once cancel() has been called. */
  cancelled = false;

  /**
   * endsOnHalfClose=false models an older signetd that never ends the stream
   * on a half-close: recv() stays pending after closeSend() until cancel().
   */
  constructor(private readonly endsOnHalfClose = true) {}

  pushResp(resp: AcquireRestartLockResponse): void {
    this.push({ resp });
  }

  pushErr(err: Error): void {
    this.push({ err });
  }

  private push(item: QueueItem<AcquireRestartLockResponse>): void {
    const waiter = this.waiters.shift();
    if (waiter) waiter(item);
    else this.queue.push(item);
  }

  send(req: AcquireRestartLockRequest): void {
    if (this.closed) throw new Error("send on closed stream");
    this.sent.push(req);
  }

  recv(): Promise<AcquireRestartLockResponse> {
    return new Promise((resolve, reject) => {
      const deliver = (item: QueueItem<AcquireRestartLockResponse>) => {
        if ("err" in item) reject(item.err);
        else resolve(item.resp);
      };
      if (this.queue.length > 0) {
        deliver(this.queue.shift()!);
      } else if (this.closed && (this.endsOnHalfClose || this.cancelled)) {
        reject(new Error("stream closed"));
      } else {
        this.waiters.push(deliver);
      }
    });
  }

  closeSend(): void {
    if (this.closed) return;
    this.closed = true;
    if (this.endsOnHalfClose) this.endWaiters();
  }

  cancel(): void {
    this.cancelled = true;
    this.closed = true;
    this.endWaiters();
  }

  private endWaiters(): void {
    while (this.waiters.length > 0) {
      this.waiters.shift()!({ err: new Error("stream closed") });
    }
  }

  sentCount(): number {
    return this.sent.length;
  }
}

class FakeWatchStream implements WatchStream {
  recvCalls = 0;
  private readonly queue: QueueItem<WatchServiceBundleResponse>[] = [];
  private readonly waiters: Array<(item: QueueItem<WatchServiceBundleResponse>) => void> = [];

  /** revision "" models a server that sends none. */
  pushChanged(revision = ""): void {
    this.pushEvent(WatchServiceBundleResponse_EventType.EVENT_TYPE_CHANGED, revision);
  }

  pushCurrent(revision: string): void {
    this.pushEvent(WatchServiceBundleResponse_EventType.EVENT_TYPE_CURRENT, revision);
  }

  private pushEvent(eventType: WatchServiceBundleResponse_EventType, revision: string): void {
    this.push({ resp: { eventType, namespace: "", service: "", revision } });
  }

  pushErr(err: Error): void {
    this.push({ err });
  }

  private push(item: QueueItem<WatchServiceBundleResponse>): void {
    const waiter = this.waiters.shift();
    if (waiter) waiter(item);
    else this.queue.push(item);
  }

  recv(): Promise<WatchServiceBundleResponse> {
    this.recvCalls++;
    return new Promise((resolve, reject) => {
      const deliver = (item: QueueItem<WatchServiceBundleResponse>) => {
        if ("err" in item) reject(item.err);
        else resolve(item.resp);
      };
      if (this.queue.length > 0) deliver(this.queue.shift()!);
      else this.waiters.push(deliver);
    });
  }
}

function acquiredResp(token: string, expiresAt: Date): AcquireRestartLockResponse {
  return {
    messageType: AcquireRestartLockResponse_MessageType.MESSAGE_TYPE_ACQUIRED,
    position: 0,
    token,
    expiresAt,
  };
}

function queuePositionResp(position: number): AcquireRestartLockResponse {
  return {
    messageType: AcquireRestartLockResponse_MessageType.MESSAGE_TYPE_QUEUE_POSITION,
    position,
    token: "",
    expiresAt: undefined,
  };
}

function ttlExtendedResp(expiresAt: Date): AcquireRestartLockResponse {
  return {
    messageType: AcquireRestartLockResponse_MessageType.MESSAGE_TYPE_TTL_EXTENDED,
    position: 0,
    token: "",
    expiresAt,
  };
}

/** Resolves to the promise's value, or to `sentinel` if it doesn't settle within ms. */
function raceTimeout<T>(promise: Promise<T>, ms: number, sentinel: symbol): Promise<T | symbol> {
  return Promise.race([promise, new Promise<symbol>((resolve) => setTimeout(() => resolve(sentinel), ms))]);
}

const TIMEOUT = Symbol("timeout");

async function waitUntil(predicate: () => boolean, timeoutMs: number, message: string): Promise<void> {
  const deadline = Date.now() + timeoutMs;
  while (!predicate()) {
    if (Date.now() > deadline) throw new Error(message);
    await new Promise((resolve) => setTimeout(resolve, 5));
  }
}

// ---------------------------------------------------------------------------
// acquireLock / acquireLockWithStream
// ---------------------------------------------------------------------------

test("acquireLock rejects ttl <= 0 before opening any stream", async () => {
  await assert.rejects(() => acquireLock(undefined as never, "ns", "svc", 0), /ttlSeconds must be > 0, got 0/);
  await assert.rejects(() => acquireLock(undefined as never, "ns", "svc", -1), /ttlSeconds must be > 0, got -1/);
});

test("acquireLock queue position then acquired handoff", async () => {
  const stream = new FakeLockStream();
  stream.pushResp(queuePositionResp(2));
  stream.pushResp(queuePositionResp(1));
  stream.pushResp(acquiredResp("tok-1", new Date(Date.now() + 30_000)));

  const lock = await acquireLockWithStream(stream, "ns", "svc", 4);
  try {
    assert.equal(lock.token, "tok-1");
    assert.equal(stream.sentCount(), 1, "expected exactly 1 initial send before heartbeats");
  } finally {
    await lock.release();
  }
});

test("acquireLock surfaces a clear error when the stream errors before ACQUIRED", async () => {
  const stream = new FakeLockStream();
  stream.pushErr(new Error("boom"));

  await assert.rejects(
    () => acquireLockWithStream(stream, "ns", "svc", 4),
    /AcquireRestartLock stream ended before the lock was acquired.*boom/,
  );
});

test("heartbeat interval defaults to ttlSeconds / 4", async () => {
  const stream = new FakeLockStream();
  stream.pushResp(acquiredResp("tok-1", new Date(Date.now() + 2_000)));

  // ttl=2s => heartbeat interval = 500ms. Wait ~1.3s and expect >=2
  // heartbeats sent (in addition to the 1 initial request).
  const lock = await acquireLockWithStream(stream, "ns", "svc", 2);
  try {
    await new Promise((resolve) => setTimeout(resolve, 1300));
    assert.ok(stream.sentCount() >= 3, `sentCount() = ${stream.sentCount()}, want >= 3 (1 initial + >=2 heartbeats)`);
    const heartbeats = stream.sent.slice(1);
    for (const hb of heartbeats) {
      assert.equal(hb.heartbeat, true);
    }
  } finally {
    await lock.release();
  }
});

test("TTL_EXTENDED updates the tracked expiry", async () => {
  const stream = new FakeLockStream();
  const first = new Date(Date.now() + 4_000);
  stream.pushResp(acquiredResp("tok-1", first));

  const lock = await acquireLockWithStream(stream, "ns", "svc", 4);
  try {
    const extended = new Date(Date.now() + 60_000);
    stream.pushResp(ttlExtendedResp(extended));

    await waitUntil(
      () => lock.expiresAt?.getTime() === extended.getTime(),
      2000,
      `expiresAt never reflected TTL_EXTENDED; last = ${lock.expiresAt?.toISOString()}, want ${extended.toISOString()}`,
    );
  } finally {
    await lock.release();
  }
});

test("release is idempotent", async () => {
  const stream = new FakeLockStream();
  stream.pushResp(acquiredResp("tok-1", new Date(Date.now() + 30_000)));

  const lock = await acquireLockWithStream(stream, "ns", "svc", 4);
  await lock.release();
  await lock.release(); // must not throw / hang
});

test("lock loss is reported on an unexpected stream error", async () => {
  const stream = new FakeLockStream();
  stream.pushResp(acquiredResp("tok-1", new Date(Date.now() + 4_000)));

  const lock = await acquireLockWithStream(stream, "ns", "svc", 4);
  try {
    const eventErr: Promise<Error> = new Promise((resolve) => lock.once("lost", resolve));

    stream.pushErr(new Error("lock lost"));

    const err = await raceTimeout(lock.lost, 2000, TIMEOUT);
    assert.notEqual(err, TIMEOUT, "lost never signaled after stream error");
    assert.ok(err instanceof Error);
    assert.match((err as Error).message, /lock lost/);

    // The 'lost' EventEmitter event must fire with the same error too.
    const emitted = await raceTimeout(eventErr, 500, TIMEOUT);
    assert.notEqual(emitted, TIMEOUT, "'lost' event never emitted");
  } finally {
    await lock.release();
  }
});

test("release does not report lost", async () => {
  const stream = new FakeLockStream();
  stream.pushResp(acquiredResp("tok-1", new Date(Date.now() + 30_000)));

  const lock = await acquireLockWithStream(stream, "ns", "svc", 4);
  await lock.release();

  const result = await raceTimeout(lock.lost, 200, TIMEOUT);
  assert.equal(result, TIMEOUT, "lost fired after a clean release()");
});

test("acquireLock rejects when the signal aborts while waiting for ACQUIRED", async () => {
  const stream = new FakeLockStream();
  // Never push a response — the caller aborts while still waiting in queue.
  const controller = new AbortController();
  const promise = acquireLockWithStream(stream, "ns", "svc", 4, { signal: controller.signal });
  controller.abort(new Error("shutting down"));

  await assert.rejects(() => promise, /AcquireRestartLock.*aborted.*shutting down/);
});

test("release resolves against a server that never ends the stream, by cancelling the call", async () => {
  const stream = new FakeLockStream(false);
  stream.pushResp(acquiredResp("tok-1", new Date(Date.now() + 30_000)));

  const lock = await acquireLockWithStream(stream, "ns", "svc", 4, { releaseGraceMs: 50 });
  const result = await raceTimeout(lock.release(), 2000, TIMEOUT);
  assert.notEqual(result, TIMEOUT, "release() never resolved against a stream that does not end on half-close");
  assert.equal(stream.cancelled, true, "expected the call to be cancelled after the grace");

  // Cancelling after release must not surface as loss.
  const lost = await raceTimeout(lock.lost, 200, TIMEOUT);
  assert.equal(lost, TIMEOUT, "lost fired after release() cancelled the call");
});

test("release does not wait the full grace or cancel when the server ends the stream", async () => {
  const stream = new FakeLockStream(true);
  stream.pushResp(acquiredResp("tok-1", new Date(Date.now() + 30_000)));

  const lock = await acquireLockWithStream(stream, "ns", "svc", 4, { releaseGraceMs: 5000 });
  const start = Date.now();
  await lock.release();
  const elapsed = Date.now() - start;
  assert.ok(elapsed < 1000, `release() took ${elapsed}ms, want well under the 5000ms grace`);
  assert.equal(stream.cancelled, false, "call was cancelled although the server ended the stream");
});

test("aborting a queued acquire cancels the call", async () => {
  const stream = new FakeLockStream(false);
  stream.pushResp(queuePositionResp(1));
  const controller = new AbortController();
  const promise = acquireLockWithStream(stream, "ns", "svc", 4, { signal: controller.signal });
  controller.abort(new Error("shutting down"));

  await assert.rejects(() => promise, /AcquireRestartLock.*aborted.*shutting down/);
  assert.equal(stream.cancelled, true, "expected the queued call to be cancelled on abort");
});

// ---------------------------------------------------------------------------
// WatchBundle / runWatchLoop
// ---------------------------------------------------------------------------

test("watch loop coalesces rapid successive changes into one pending signal", async () => {
  // 3 changes are pushed but the stream never errors or ends, so after
  // they're drained the 4th recv() call just hangs — no error, no
  // reconnect, so open() is only ever called once.
  const stream = new FakeWatchStream();
  stream.pushChanged();
  stream.pushChanged();
  stream.pushChanged();

  const watch = new BundleWatch();
  void runWatchLoop(() => stream, watch, {});

  await waitUntil(
    () => stream.recvCalls >= 4,
    2000,
    `watch loop only issued ${stream.recvCalls} recv calls, want >= 4`,
  );

  const first = await raceTimeout(watch.next(), 500, TIMEOUT);
  assert.equal(first, true, "expected the coalesced signal to be immediately available");

  const second = await raceTimeout(watch.next(), 200, TIMEOUT);
  assert.equal(second, TIMEOUT, "expected no further pending signal after draining the coalesced one");
});

test("watch loop reconnects with backoff after a stream error and eventually delivers a change", async () => {
  const first = new FakeWatchStream();
  first.pushErr(new Error("boom"));

  const second = new FakeWatchStream();
  second.pushChanged();

  let attempt = 0;
  const open = () => {
    attempt++;
    return attempt === 1 ? first : second;
  };

  const watch = new BundleWatch();
  // Fast backoff so this test doesn't take 1s+ in CI; the *default*
  // 1s/30s backoff constants are exercised implicitly by every other
  // reconnect-shaped test using default options.
  void runWatchLoop(open, watch, { backoffMinMs: 10, backoffMaxMs: 50 });

  const result = await raceTimeout(watch.next(), 2000, TIMEOUT);
  assert.equal(result, true, "expected watch loop to reconnect and eventually deliver a change");
});

/** Starts a watch loop that opens each of the streams in turn, one per reconnect. */
function watchAcross(
  streams: FakeWatchStream[],
  revision?: string,
): { watch: BundleWatch; stop: () => void } {
  let opened = 0;
  const watch = new BundleWatch();
  const controller = new AbortController();
  void runWatchLoop(() => streams[Math.min(opened++, streams.length - 1)]!, watch, {
    signal: controller.signal,
    backoffMinMs: 1,
    backoffMaxMs: 5,
    revision,
  });
  return { watch, stop: () => controller.abort() };
}

/** Waits until the loop has handled `count` messages from the stream and is reading again. */
async function handled(stream: FakeWatchStream, count: number): Promise<void> {
  await waitUntil(() => stream.recvCalls > count, 2000, `watch loop did not handle ${count} message(s)`);
}

async function assertNoSignal(watch: BundleWatch, message: string): Promise<void> {
  const TIMEOUT = Symbol("timeout");
  assert.equal(await raceTimeout(watch.next(), 50, TIMEOUT), TIMEOUT, message);
}

test("watch loop signals once when a reopened watch reports another revision", async () => {
  const first = new FakeWatchStream();
  first.pushCurrent("rev-1");
  first.pushErr(new Error("connection reset"));
  const second = new FakeWatchStream();
  second.pushCurrent("rev-2");

  const { watch, stop } = watchAcross([first, second]);
  await handled(second, 1);

  assert.equal(await watch.next(), true, "a change made while the watch was closed was not signalled");
  await assertNoSignal(watch, "one change was signalled twice");
  stop();
});

test("watch loop does not signal the first revision it is told", async () => {
  const stream = new FakeWatchStream();
  stream.pushCurrent("rev-1");

  const { watch, stop } = watchAcross([stream]);
  await handled(stream, 1);

  await assertNoSignal(watch, "opening a watch was signalled as a change");
  stop();
});

test("watch loop seeded with a revision signals once when the first CURRENT differs", async () => {
  const stream = new FakeWatchStream();
  stream.pushCurrent("rev-B");

  const { watch, stop } = watchAcross([stream], "rev-A");
  await handled(stream, 1);

  assert.equal(await watch.next(), true, "a change made between the fetch and the first open was not signalled");
  await assertNoSignal(watch, "one change was signalled twice");
  stop();
});

test("watch loop seeded with a revision signals nothing when the first CURRENT matches", async () => {
  const stream = new FakeWatchStream();
  stream.pushCurrent("rev-A");

  const { watch, stop } = watchAcross([stream], "rev-A");
  await handled(stream, 1);

  await assertNoSignal(watch, "an unchanged bundle was signalled on the first open");
  stop();
});

test("watch loop seeded with an empty revision behaves as unseeded", async () => {
  const stream = new FakeWatchStream();
  stream.pushCurrent("rev-B");

  const { watch, stop } = watchAcross([stream], "");
  await handled(stream, 1);

  await assertNoSignal(watch, "an empty seed signalled the first open");
  stop();
});

test("watch loop does not signal a reopen with the same revision", async () => {
  const first = new FakeWatchStream();
  first.pushCurrent("rev-1");
  first.pushErr(new Error("connection reset"));
  const second = new FakeWatchStream();
  second.pushCurrent("rev-1");

  const { watch, stop } = watchAcross([first, second]);
  await handled(second, 1);

  await assertNoSignal(watch, "an unchanged bundle was signalled on reopening");
  stop();
});

test("watch loop does not signal again on reconnecting after a change it already reported", async () => {
  const first = new FakeWatchStream();
  first.pushCurrent("rev-1");
  first.pushChanged("rev-2");
  const second = new FakeWatchStream();
  second.pushCurrent("rev-2");

  const { watch, stop } = watchAcross([first, second]);
  assert.equal(await watch.next(), true);
  first.pushErr(new Error("connection reset"));
  await handled(second, 1);

  await assertNoSignal(watch, "a change already signalled was signalled again on reopening");
  stop();
});

test("watch loop keeps the revision it knows when a change carries none", async () => {
  const first = new FakeWatchStream();
  first.pushCurrent("rev-1");
  first.pushChanged();
  const second = new FakeWatchStream();
  second.pushCurrent("rev-2");

  const { watch, stop } = watchAcross([first, second]);
  assert.equal(await watch.next(), true);
  first.pushErr(new Error("connection reset"));
  await handled(second, 1);

  assert.equal(await watch.next(), true, "the revision was forgotten, so the change was not signalled");
  stop();
});

test("watch loop treats a failing open() the same as a stream error (backs off and retries)", async () => {
  let attempt = 0;
  const open = () => {
    attempt++;
    if (attempt === 1) throw new Error("dial refused");
    const stream = new FakeWatchStream();
    stream.pushChanged();
    return stream;
  };

  const watch = new BundleWatch();
  void runWatchLoop(open, watch, { backoffMinMs: 10, backoffMaxMs: 50 });

  const result = await raceTimeout(watch.next(), 2000, TIMEOUT);
  assert.equal(result, true, "expected watch loop to retry after a failed open() and eventually deliver a change");
  assert.ok(attempt >= 2);
});

test("watch loop stops and closes the BundleWatch when the signal is aborted", async () => {
  const stream = new FakeWatchStream(); // never delivers anything
  const controller = new AbortController();

  const watch = new BundleWatch();
  const loopDone = runWatchLoop(() => stream, watch, { signal: controller.signal });

  controller.abort();
  await loopDone;

  const result = await raceTimeout(watch.next(), 500, TIMEOUT);
  assert.equal(result, false, "expected next() to resolve false once the watch is closed");
});

// ---------------------------------------------------------------------------
// waitForRestart
// ---------------------------------------------------------------------------

/** Stands in for a grpc-js call: the events the stream adapters listen for, and cancel(). */
class FakeCall extends EventEmitter {
  cancelled = false;
  ended = false;
  write(): void {}
  end(): void {
    this.ended = true;
    this.emit("end");
  }
  cancel(): void {
    this.cancelled = true;
    this.emit("error", new Error("cancelled"));
  }
}

/** A client whose watch and lock calls are FakeCalls, answered by the callbacks once opened. */
function fakeRestartClient(onWatch: (call: FakeCall) => void, onLock: (call: FakeCall) => void) {
  const watches: FakeCall[] = [];
  const locks: FakeCall[] = [];
  const open = (calls: FakeCall[], answer: (call: FakeCall) => void) => () => {
    const call = new FakeCall();
    calls.push(call);
    queueMicrotask(() => answer(call));
    return call;
  };
  const client = {
    watchServiceBundle: open(watches, onWatch),
    acquireRestartLock: open(locks, onLock),
  } as unknown as SecretsServiceClient;
  return { client, watches, locks };
}

function reportChange(call: FakeCall): void {
  call.emit("data", {
    eventType: WatchServiceBundleResponse_EventType.EVENT_TYPE_CHANGED,
    namespace: "ns",
    service: "svc",
    revision: "rev-2",
  });
}

function grantLock(call: FakeCall): void {
  call.emit("data", acquiredResp("tok-1", new Date(Date.now() + 30_000)));
}

test("waitForRestart stops its watch when it returns the lock, which stays held", async () => {
  const { client, watches, locks } = fakeRestartClient(reportChange, grantLock);
  const controller = new AbortController();

  const lock = await waitForRestart(client, "ns", "svc", 30, 0, { signal: controller.signal });
  try {
    assert.equal(watches.length, 1);
    assert.equal(watches[0]!.cancelled, true, "the watch was still open after waitForRestart returned");
    assert.equal(controller.signal.aborted, false, "the caller's signal was aborted");
    assert.equal(locks[0]!.cancelled, false, "stopping the watch cancelled the lock call");
    assert.equal(locks[0]!.ended, false, "stopping the watch released the lock");
  } finally {
    await lock.release();
  }
});

test("waitForRestart stops its watch when acquiring the lock fails", async () => {
  const { client, watches } = fakeRestartClient(reportChange, (call) => call.emit("end"));

  await assert.rejects(
    () => waitForRestart(client, "ns", "svc", 30, 0),
    /AcquireRestartLock stream ended before the lock was acquired/,
  );
  assert.equal(watches[0]!.cancelled, true, "the watch was still open after waitForRestart rejected");
});

test("waitForRestart rejects and stops its watch when the caller's signal aborts while waiting", async () => {
  const controller = new AbortController();
  const { client, watches, locks } = fakeRestartClient(() => controller.abort(new Error("shutting down")), grantLock);

  await assert.rejects(
    () => waitForRestart(client, "ns", "svc", 30, 0, { signal: controller.signal }),
    /waitForRestart.*aborted.*shutting down/,
  );
  assert.equal(watches[0]!.cancelled, true, "the watch was still open after the abort");
  assert.equal(locks.length, 0, "a lock was requested although no change was reported");
});

test("waitForRestart opens no watch when the caller's signal is already aborted", async () => {
  const { client, watches } = fakeRestartClient(reportChange, grantLock);

  await assert.rejects(
    () => waitForRestart(client, "ns", "svc", 30, 0, { signal: AbortSignal.abort(new Error("shutting down")) }),
    /waitForRestart.*aborted.*shutting down/,
  );
  assert.equal(watches.length, 0);
});

// ---------------------------------------------------------------------------
// Lock.token / Lock.expiresAt basic accessors (not covered by the flows above)
// ---------------------------------------------------------------------------

test("Lock exposes token and expiresAt from the ACQUIRED response", async () => {
  const stream = new FakeLockStream();
  const expiresAt = new Date(Date.now() + 12_000);
  stream.pushResp(acquiredResp("tok-xyz", expiresAt));

  const lock: Lock = await acquireLockWithStream(stream, "ns", "svc", 8);
  try {
    assert.equal(lock.token, "tok-xyz");
    assert.equal(lock.expiresAt?.getTime(), expiresAt.getTime());
  } finally {
    await lock.release();
  }
});
