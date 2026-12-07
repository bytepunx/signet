// X509Source against an in-memory Workload API, then workloadApiStream against
// real Unix sockets.
import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { mkdtemp, rm } from "node:fs/promises";
import { createServer, type ServerHttp2Session, type ServerHttp2Stream } from "node:http2";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { type TestContext, test } from "node:test";
import { promisify } from "node:util";
import { X509SVIDResponse } from "spiffe";
import { AsyncMailbox } from "./async-mailbox.js";
import { startFakeWorkloadAPI, TestCA, type TestSVID, until } from "./fake-workload-api.js";
import { isNoIdentityIssuedErr } from "./identity-retry.js";
import { svidToPem } from "./pem.js";
import { workloadApiStream, type X509SVIDStream, type X509SVIDUpdate } from "./workload-api.js";
import { type Identity, X509Source } from "./x509source.js";

const spiffeId = "spiffe://example.org/ns/default/sa/app";

/** An in-memory Workload API: each call to stream is one the test feeds. */
function memoryWorkloadAPI(initial: X509SVIDUpdate | Error) {
  const streams: { mailbox: AsyncMailbox<X509SVIDUpdate>; signal: AbortSignal }[] = [];
  let next = initial;
  const stream: X509SVIDStream = async function* (signal) {
    const mailbox = new AsyncMailbox<X509SVIDUpdate>();
    streams.push({ mailbox, signal });
    signal.addEventListener("abort", () => mailbox.pushTerminal({ kind: "done" }), { once: true });
    if (next instanceof Error) {
      mailbox.pushTerminal({ kind: "error", error: next });
    } else {
      mailbox.pushValue(next);
    }
    for (;;) {
      const item = await mailbox.next();
      if (item.kind === "error") throw item.error;
      if (item.kind === "done") return;
      yield item.value;
    }
  };
  const last = () => streams[streams.length - 1].mailbox;
  return {
    stream,
    streams,
    /** What a stream opened from now on delivers first. */
    answerWith: (update: X509SVIDUpdate | Error) => {
      next = update;
    },
    push: (update: X509SVIDUpdate) => last().pushValue(update),
    fail: (error: Error) => last().pushTerminal({ kind: "error", error }),
    end: () => last().pushTerminal({ kind: "done" }),
  };
}

/** Records every wait and ends it at once, or holds it until release() when held. */
function fakeSleep(held = false) {
  const waited: number[] = [];
  const signals: AbortSignal[] = [];
  const pending: (() => void)[] = [];
  return {
    waited,
    signals,
    release: () => pending.shift()?.(),
    sleep: (ms: number, signal: AbortSignal) => {
      waited.push(ms);
      signals.push(signal);
      return new Promise<void>((resolve, reject) => {
        signal.addEventListener("abort", () => reject(new Error("aborted")), { once: true });
        if (held) pending.push(resolve);
        else resolve();
      });
    },
  };
}

function updateOf(svid: TestSVID): X509SVIDUpdate {
  return { svids: [svid] };
}

/** The certificate and trust bundle source currently provides. */
function current(source: X509Source) {
  return {
    certificate: source.current?.certificate.toString(),
    caCertificate: source.current?.caCertificate.toString(),
  };
}

const certificateOf = (svid: TestSVID) => svidToPem(svid).certificate.toString();

async function twoSVIDs() {
  const ca = await TestCA.create();
  return { ca, first: await ca.issue(spiffeId), second: await ca.issue(spiffeId) };
}

test("a rotation pushed on the stream reaches every listener, until it stops listening", async (t) => {
  const { first, second } = await twoSVIDs();
  const api = memoryWorkloadAPI(updateOf(first));
  const source = await X509Source.open(api.stream);
  t.after(() => source.close());
  const heard: Identity[] = [];
  const others: Identity[] = [];
  const stop = source.onChange((identity) => heard.push(identity));
  source.onChange((identity) => others.push(identity));

  api.push(updateOf(second));
  await until("the rotated SVID", () => heard.length === 1);
  assert.equal(heard[0].certificate.toString(), certificateOf(second));
  assert.equal(heard[0].notAfter.getTime(), second.notAfter.getTime());
  assert.equal(current(source).certificate, certificateOf(second));
  assert.equal(current(source).caCertificate, svidToPem(second).caCertificate.toString());

  stop();
  api.push(updateOf(first));
  await until("the next update", () => others.length === 2);
  assert.equal(heard.length, 1);
});

test("the same SVID sent again is not a change", async (t) => {
  const { first, second } = await twoSVIDs();
  const api = memoryWorkloadAPI(updateOf(first));
  const source = await X509Source.open(api.stream);
  t.after(() => source.close());
  const heard: string[] = [];
  source.onChange((identity) => heard.push(identity.certificate.toString()));

  api.push(updateOf(first));
  api.push(updateOf(second));
  await until("the rotated SVID", () => heard.length > 0);

  assert.deepEqual(heard, [certificateOf(second)]);
});

test("an SVID is not handed out once it has expired", async (t) => {
  const ca = await TestCA.create();
  const short = await ca.issue(spiffeId, 3000);
  const api = memoryWorkloadAPI(updateOf(short));
  const source = await X509Source.open(api.stream);
  t.after(() => source.close());
  assert.equal(current(source).certificate, certificateOf(short));

  await until("the SVID to be withdrawn", () => source.current === undefined);

  assert.ok(Date.now() < short.notAfter.getTime(), "withdrawn before it expires, not after");
});

test("an unusable or expired update keeps the last good SVID and the stream, and is reported", async (t) => {
  const { ca, first, second } = await twoSVIDs();
  const api = memoryWorkloadAPI(updateOf(first));
  const errors: Error[] = [];
  const source = await X509Source.open(api.stream, { onError: (err) => errors.push(err) });
  t.after(() => source.close());

  const unusable: X509SVIDUpdate[] = [
    { svids: [] },
    updateOf({ ...second, bundle: new Uint8Array() }),
    updateOf({ ...second, x509Svid: new Uint8Array([1, 2, 3]) }),
    updateOf({ ...second, x509SvidKey: first.x509SvidKey }),
    updateOf(await ca.issue(spiffeId, -1000)),
  ];
  for (const update of unusable) api.push(update);
  await until("every unusable update to be reported", () => errors.length === unusable.length);
  assert.match(errors[4].message, /SVID that expired at /);
  assert.equal(current(source).certificate, certificateOf(first));

  api.push(updateOf(second));
  await until("the next good SVID", () => current(source).certificate === certificateOf(second));
  assert.equal(api.streams.length, 1);
});

test("a failed or ended stream is opened again, backing off until one delivers an SVID", async (t) => {
  const { first, second } = await twoSVIDs();
  const api = memoryWorkloadAPI(updateOf(first));
  const { sleep, waited, release } = fakeSleep(true);
  const errors: Error[] = [];
  const source = await X509Source.open(api.stream, { sleep, onError: (err) => errors.push(err) });
  t.after(() => source.close());

  api.answerWith(new Error("agent restarting"));
  api.fail(new Error("connection lost"));
  for (let retry = 1; retry <= 5; retry++) {
    await until(`wait ${retry}`, () => waited.length === retry);
    assert.equal(current(source).certificate, certificateOf(first), "the last SVID stays in use meanwhile");
    if (retry === 5) api.answerWith(updateOf(second));
    release();
  }
  await until("the SVID of the new stream", () => current(source).certificate === certificateOf(second));
  assert.deepEqual(waited, [1000, 2000, 4000, 8000, 8000]);
  assert.equal(errors[0].message, "connection lost");

  api.end();
  await until("a wait after the stream ended", () => waited.length === 6);
  assert.equal(waited[5], 1000, "a good response resets the backoff");
  release();
  await until("another stream", () => api.streams.length === 7);
});

test("close ends the stream", async () => {
  const { first } = await twoSVIDs();
  const api = memoryWorkloadAPI(updateOf(first));
  const errors: Error[] = [];
  const source = await X509Source.open(api.stream, { onError: (err) => errors.push(err) });

  source.close();
  source.close();

  assert.equal(api.streams[0].signal.aborted, true);
  await new Promise((resolve) => setImmediate(resolve));
  assert.equal(api.streams.length, 1);
  assert.deepEqual(errors, []);
});

test("close cancels a pending retry", async () => {
  const { first } = await twoSVIDs();
  const api = memoryWorkloadAPI(updateOf(first));
  const { sleep, waited, signals } = fakeSleep(true);
  const source = await X509Source.open(api.stream, { sleep });
  api.fail(new Error("connection lost"));
  await until("the retry wait", () => waited.length === 1);

  source.close();

  assert.equal(signals[0].aborted, true);
  await new Promise((resolve) => setImmediate(resolve));
  assert.equal(api.streams.length, 1);
  assert.equal(waited.length, 1);
});

test("open retries \"no identity issued\" and rejects any other failure", async (t) => {
  const { first } = await twoSVIDs();
  const noIdentity = Object.assign(new Error("no identity issued"), { code: "PERMISSION_DENIED" });
  const api = memoryWorkloadAPI(noIdentity);
  const { sleep, waited } = fakeSleep();
  const source = await X509Source.open(api.stream, {
    sleep: (ms, signal) => {
      api.answerWith(updateOf(first));
      return sleep(ms, signal);
    },
  });
  t.after(() => source.close());
  assert.deepEqual(waited, [1000]);

  const refused = memoryWorkloadAPI(new Error("connection refused"));
  await assert.rejects(X509Source.open(refused.stream), /connection refused/);
  assert.equal(refused.streams[0].signal.aborted, true);

  const empty = memoryWorkloadAPI({ svids: [] });
  await assert.rejects(X509Source.open(empty.stream), /contained no SVIDs/);
});

/** An HTTP/2 server on a Unix socket, standing in where the gRPC fake cannot misbehave. */
async function serveHttp2(t: TestContext, onStream: (stream: ServerHttp2Stream) => void): Promise<string> {
  const dir = await mkdtemp(join(tmpdir(), "signet-h2-"));
  const path = join(dir, "agent.sock");
  const sessions = new Set<ServerHttp2Session>();
  const server = createServer();
  server.on("session", (session) => sessions.add(session));
  server.on("stream", (stream) => {
    stream.on("error", () => {});
    onStream(stream as ServerHttp2Stream);
  });
  await new Promise<void>((resolve) => server.listen(path, resolve));
  t.after(async () => {
    server.close();
    for (const session of sessions) session.destroy();
    await rm(dir, { recursive: true, force: true });
  });
  return `unix://${path}`;
}

function grpcFrame(update: X509SVIDUpdate): Buffer {
  const message = X509SVIDResponse.toBinary({ svids: update.svids, crl: [], federatedBundles: {} });
  const header = Buffer.alloc(5);
  header.writeUInt32BE(message.length, 1);
  return Buffer.concat([header, message]);
}

test("workloadApiStream follows rotations and a restarted stream, and close cancels it", async (t) => {
  const { first, second } = await twoSVIDs();
  const api = await startFakeWorkloadAPI(first);
  t.after(() => api.stop());
  const source = await X509Source.open(workloadApiStream(api.socket), { sleep: async () => {} });
  t.after(() => source.close());

  api.push(second);
  await until("the rotated SVID", () => current(source).certificate === certificateOf(second));

  api.endStreams();
  await until("a new stream", () => api.streamsOpened() === 2);
  api.push(first);
  await until("an SVID on the new stream", () => current(source).certificate === certificateOf(first));

  source.close();
  await until("the stream to be cancelled", () => api.openStreams() === 0);
});

test("workloadApiStream reassembles a message split across frames", async (t) => {
  const { first } = await twoSVIDs();
  const socket = await serveHttp2(t, (stream) => {
    const frame = grpcFrame(updateOf(first));
    stream.respond({ ":status": 200, "content-type": "application/grpc" });
    stream.write(frame.subarray(0, 3));
    setTimeout(() => stream.write(frame.subarray(3)), 20);
  });
  const source = await X509Source.open(workloadApiStream(socket));
  t.after(() => source.close());
  assert.equal(current(source).certificate, certificateOf(first));
});

test("workloadApiStream rejects a gRPC failure with its status name as the code", async (t) => {
  const socket = await serveHttp2(t, (stream) => {
    stream.respond(
      { ":status": 200, "content-type": "application/grpc", "grpc-status": "7", "grpc-message": "no identity issued" },
      { endStream: true },
    );
  });
  const updates = workloadApiStream(socket)(new AbortController().signal)[Symbol.asyncIterator]();
  await assert.rejects(updates.next(), (err: Error) => {
    assert.ok(isNoIdentityIssuedErr(err));
    assert.match(err.message, /no identity issued/);
    return true;
  });
});

test("workloadApiStream reports why the socket could not be reached", async () => {
  const updates = workloadApiStream("unix:///nonexistent/agent.sock")(new AbortController().signal);
  await assert.rejects(updates[Symbol.asyncIterator]().next(), /ENOENT/);
});

test("workloadApiStream needs an endpoint it can connect to", () => {
  const original = process.env.SPIFFE_ENDPOINT_SOCKET;
  delete process.env.SPIFFE_ENDPOINT_SOCKET;
  try {
    assert.throws(() => workloadApiStream(), /SPIFFE_ENDPOINT_SOCKET environment variable is not set/);
    assert.throws(() => workloadApiStream("tcp://127.0.0.1"), /has no port/);
  } finally {
    if (original !== undefined) process.env.SPIFFE_ENDPOINT_SOCKET = original;
  }
});

test("a process waits for the first SVID, then can exit with the source still open", async (t) => {
  const { first } = await twoSVIDs();
  const socket = await serveHttp2(t, (stream) => {
    stream.respond({ ":status": 200, "content-type": "application/grpc" });
    // Late enough that only the keep-alive of open() holds the process.
    setTimeout(() => stream.write(grpcFrame(updateOf(first))), 200);
  });
  const script = `
    const { X509Source } = await import(process.argv[1]);
    const { workloadApiStream } = await import(process.argv[3]);
    await X509Source.open(workloadApiStream(process.argv[2]));
    console.log("opened");
  `;
  const module = new URL("./x509source.js", import.meta.url).href;
  const reader = new URL("./workload-api.js", import.meta.url).href;

  // Rejects if the child is still running at the timeout, or exits non-zero.
  const { stdout } = await promisify(execFile)(
    process.execPath,
    ["--input-type=module", "-e", script, module, socket, reader],
    { timeout: 10_000 },
  );

  assert.equal(stdout.trim(), "opened");
});
