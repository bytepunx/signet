// SVID rotation and expiry on dialed workload clients, against a fake Workload
// API on a Unix socket and an mTLS server that requires an in-date client
// certificate (see fake-workload-api.ts). Real sockets and handshakes; no SPIRE
// instance. Certificates expire to the whole second, and the client stops using
// one a second early, so a short life here is four seconds.
import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { type TestContext, test } from "node:test";
import { promisify } from "node:util";
import {
  type Client,
  connectivityState,
  credentials as grpcCredentials,
  InterceptingCall,
  Channel,
  status,
} from "@grpc/grpc-js";
import {
  forceNewHandshake,
  getSecret,
  getSopsPublicKey,
  startFakeWorkloadAPI,
  startMtlsServer,
  TestCA,
  type TestSVID,
  until,
  waitUntilExpired,
} from "./fake-workload-api.js";
import { SecretsServiceClient } from "./gen/signet/v1/secrets.js";
import { svidToPem } from "./pem.js";
import { acquireLockWithStream, lockStreamFromGrpc } from "./restart.js";
import {
  authorizeTrustDomainMember,
  dialWorkload,
  dialWorkloadGitOps,
  type DialWorkloadOptions,
} from "./workload.js";

const trustDomain = "example.org";
const clientId = `spiffe://${trustDomain}/ns/default/sa/app`;
const serverId = `spiffe://${trustDomain}/ns/default/sa/signet`;
const shortLifeMs = 4000;
const expired = { code: status.UNAVAILABLE, details: /^signet: SVID expired/ };

/** A signet stand-in and a Workload API holding the client's SVID. */
async function setUp(t: TestContext, ttl: { client?: number; server?: number } = {}) {
  const ca = await TestCA.create();
  const serverSVID = await ca.issue(serverId, ttl.server);
  const server = await startMtlsServer(ca, serverSVID);
  t.after(() => server.stop());
  const svid = await ca.issue(clientId, ttl.client);
  const workloadApi = await startFakeWorkloadAPI(svid);
  t.after(() => workloadApi.stop());
  const errors: Error[] = [];
  const opts: DialWorkloadOptions = {
    address: server.address,
    workloadSocket: workloadApi.socket,
    trustDomain,
    onError: (err) => errors.push(err),
  };
  return { ca, server, serverSVID, svid, workloadApi, opts, errors };
}

async function dialed(t: TestContext, opts: DialWorkloadOptions): Promise<SecretsServiceClient> {
  const { client, close } = await dialWorkload(opts);
  t.after(close);
  return client;
}

/** Calls until one is made on a connection presenting svid, so that its arrival is observed. */
async function untilPresented(
  server: { handshakes: readonly { clientSerial: string }[] },
  svid: TestSVID,
  call: () => Promise<unknown>,
) {
  const deadline = Date.now() + 5000;
  while (server.handshakes.at(-1)?.clientSerial !== svid.serial) {
    assert.ok(Date.now() < deadline, "the new SVID was never presented");
    await call();
  }
}

/** Checks that something just cut off was cut before svid's expiry, not at or after it. */
function assertBefore(svid: TestSVID) {
  assert.ok(Date.now() < svid.notAfter.getTime(), `still running at ${svid.notAfter.toISOString()}`);
}

test("credentials holding one SVID are refused at the first handshake after it expires", async (t) => {
  const { server, svid } = await setUp(t, { client: shortLifeMs });
  // What dialWorkload held before S-0044: static credentials from one SVID.
  const pem = svidToPem(svid);
  const client = new SecretsServiceClient(
    server.address,
    grpcCredentials.createSsl(pem.caCertificate, pem.privateKey, pem.certificate, {
      checkServerIdentity: authorizeTrustDomainMember(trustDomain),
    }),
  );
  t.after(() => client.close());
  await getSecret(client);

  await waitUntilExpired(svid);
  // The established connection goes on carrying calls on the expired SVID.
  await getSecret(client);
  await forceNewHandshake(server, client);
  await assert.rejects(getSecret(client), { code: status.UNAVAILABLE });
  assert.equal(server.handshakes.at(-1)?.refused, "CERT_HAS_EXPIRED");
});

async function rotates<C extends Client>(
  t: TestContext,
  dial: (opts: DialWorkloadOptions) => Promise<{ client: C; close(): void }>,
  call: (client: C) => Promise<unknown>,
) {
  const { ca, server, svid, workloadApi, opts } = await setUp(t, { client: shortLifeMs });
  const { client, close } = await dial(opts);
  t.after(close);
  await call(client);

  const next = await ca.issue(clientId);
  workloadApi.push(next);
  // Nothing drops the connection: the client leaves it of its own accord.
  await until("the first connection to close", () => server.connections() === 0, 1000);
  await call(client);
  await waitUntilExpired(svid);
  await call(client);

  assert.deepEqual(
    server.handshakes.map(({ clientSerial, refused }) => ({ clientSerial, refused })),
    [
      { clientSerial: svid.serial, refused: undefined },
      { clientSerial: next.serial, refused: undefined },
    ],
  );
  assert.ok(server.handshakes.every((handshake) => !handshake.resumed));
}

test("dialWorkload moves to a new SVID as it arrives and works on after the first expires", (t) =>
  rotates(t, dialWorkload, (client) => getSecret(client)));

test("dialWorkloadGitOps moves to a new SVID as it arrives and works on after the first expires", (t) =>
  rotates(t, dialWorkloadGitOps, getSopsPublicKey));

test("a call in flight survives a rotation and is cut off before the old SVID expires", async (t) => {
  const { ca, server, svid, workloadApi, opts } = await setUp(t, { client: shortLifeMs });
  const client = await dialed(t, opts);
  const held = assert.rejects(getSecret(client, "hold"), expired);
  await until("the held call", () => server.held() === 1);

  const next = await ca.issue(clientId);
  workloadApi.push(next);
  await untilPresented(server, next, () => getSecret(client));
  assert.equal(server.held(), 1, "the call on the old connection goes on");
  assert.equal(server.connections(), 2);

  await held;
  assertBefore(svid);
  await until("the old connection to close", () => server.connections() === 1);
  assert.equal(server.held(), 0);
  await getSecret(client);
  assert.equal(server.handshakes.length, 2);
});

test("a call in flight across a rotation completes, and its connection then closes", async (t) => {
  const { ca, server, workloadApi, opts } = await setUp(t);
  const client = await dialed(t, opts);
  const held = getSecret(client, "hold");
  await until("the held call", () => server.held() === 1);
  const next = await ca.issue(clientId);
  workloadApi.push(next);
  await untilPresented(server, next, () => getSecret(client));

  server.release();

  await held;
  await until("the old connection to close", () => server.connections() === 1, 1000);
});

test("no call fails while the SVID rotates under load", async (t) => {
  const { ca, server, workloadApi, opts } = await setUp(t);
  const client = await dialed(t, opts);
  const calls: Promise<unknown>[] = [];
  let next = await ca.issue(clientId);
  for (let rotation = 0; rotation < 4; rotation++) {
    for (let i = 0; i < 25; i++) calls.push(getSecret(client));
    next = await ca.issue(clientId);
    workloadApi.push(next);
    for (let i = 0; i < 25; i++) {
      calls.push(getSecret(client));
      await new Promise((resolve) => setImmediate(resolve));
    }
  }

  await Promise.all(calls);

  await untilPresented(server, next, () => getSecret(client));
  await until("the replaced connections to close", () => server.connections() === 1);
});

test("with no new SVID, nothing is sent or connected once the SVID expires", async (t) => {
  const { ca, server, svid, workloadApi, opts, errors } = await setUp(t, { client: shortLifeMs });
  const client = await dialed(t, opts);
  await getSecret(client);
  const held = assert.rejects(getSecret(client, "hold"), expired);

  await held;
  assertBefore(svid);
  await until("the connection to close", () => server.connections() === 0);
  await assert.rejects(getSecret(client), expired);
  assert.equal(client.getChannel().getConnectivityState(true), connectivityState.TRANSIENT_FAILURE);
  await assert.rejects(
    new Promise<void>((resolve, reject) =>
      client.waitForReady(Date.now() + 200, (err) => (err ? reject(err) : resolve())),
    ),
    /Failed to connect before the deadline/,
  );
  await waitUntilExpired(svid);
  await assert.rejects(getSecret(client), expired);
  assert.equal(server.handshakes.length, 1, "no handshake after the first");
  assert.equal(errors.filter((err) => /SVID expired at .* no new one/.test(err.message)).length, 1);

  const ready = new Promise<void>((resolve, reject) =>
    client.waitForReady(Date.now() + 5000, (err) => (err ? reject(err) : resolve())),
  );
  const next = await ca.issue(clientId);
  workloadApi.push(next);
  await ready;
  await getSecret(client);
  assert.equal(server.handshakes.at(-1)?.clientSerial, next.serial);
});

test("a write or call made before the expiry timer can fire is not sent", async (t) => {
  const { server, svid, opts } = await setUp(t, { client: shortLifeMs });
  const client = await dialed(t, opts);
  const stream = client.acquireRestartLock();
  const lock = await acquireLockWithStream(lockStreamFromGrpc(stream), "default", "app", 600);
  await getSecret(client);
  const lost = lock.lost;

  // Holds the event loop past the expiry, as a long synchronous task would.
  while (Date.now() < svid.notAfter.getTime()) {}
  stream.write({ namespace: "", service: "", ttlSeconds: 0, heartbeat: true });
  const call = getSecret(client);

  await assert.rejects(call, expired);
  assert.match((await lost).message, /SVID expired/);
  await until("the connection to close", () => server.connections() === 0);
  assert.equal(server.lockMessages(), 1, "the write after the expiry never arrived");
  assert.equal(server.handshakes.length, 1);
});

test("a call an interceptor starts after the expiry fails and is not sent", async (t) => {
  const { server, svid, opts } = await setUp(t, { client: shortLifeMs });
  let release!: () => void;
  const released = new Promise<void>((resolve) => (release = resolve));
  const client = await dialed(t, {
    ...opts,
    channelOptions: {
      interceptors: [
        (options, nextCall) =>
          new InterceptingCall(nextCall(options), {
            start: (metadata, listener, next) => void released.then(() => next(metadata, listener)),
          }),
      ],
    },
  });
  const call = assert.rejects(getSecret(client), expired);

  await waitUntilExpired(svid);
  release();

  await call;
  assert.equal(server.handshakes.length, 0);
});

test("an SVID that arrives already expired is never presented", async (t) => {
  const { ca, server, workloadApi, opts } = await setUp(t);
  workloadApi.push(await ca.issue(clientId, -1000));

  await assert.rejects(
    dialWorkload(opts),
    /^Error: signet: fetch X\.509 SVID from workload API: workload API sent an SVID that expired at /,
  );

  assert.equal(server.handshakes.length, 0);
  await until("the stream to be cancelled", () => workloadApi.openStreams() === 0);
});

test("an expired SVID sent on the stream is refused and the good one kept", async (t) => {
  const { ca, server, svid, workloadApi, opts, errors } = await setUp(t);
  const client = await dialed(t, opts);
  await getSecret(client);

  workloadApi.push(await ca.issue(clientId, -1000));
  await until("the refusal to be reported", () => errors.length > 0);

  assert.match(errors[0].message, /SVID that expired at /);
  await forceNewHandshake(server, client);
  await getSecret(client);
  assert.deepEqual(
    server.handshakes.map((handshake) => handshake.clientSerial),
    [svid.serial, svid.serial],
  );
});

test("a connection is renewed before the server's certificate expires", async (t) => {
  const { ca, server, serverSVID, svid, opts } = await setUp(t, { server: shortLifeMs });
  const client = await dialed(t, opts);
  const held = assert.rejects(getSecret(client, "hold"), {
    code: status.UNAVAILABLE,
    details: /^signet: server certificate expired/,
  });
  await until("the held call", () => server.held() === 1);
  const renewed = await ca.issue(serverId);
  server.setIdentity(renewed);

  await held;
  assertBefore(serverSVID);
  await until("the connection to close", () => server.connections() === 0);
  await getSecret(client);

  assert.deepEqual(
    server.handshakes.map(({ clientSerial, serverSerial }) => ({ clientSerial, serverSerial })),
    [
      { clientSerial: svid.serial, serverSerial: serverSVID.serial },
      { clientSerial: svid.serial, serverSerial: renewed.serial },
    ],
  );
});

test("a channel keeps working, and says why, while the Workload API is down", async (t) => {
  const { server, workloadApi, opts, errors } = await setUp(t);
  const client = await dialed(t, opts);

  await workloadApi.stop();
  await until("the lost stream to be reported", () => errors.length > 0);

  await getSecret(client);
  await forceNewHandshake(server, client);
  await getSecret(client);
});

test("a caller's channel options apply, and cannot replace the rotating channel", async (t) => {
  const { server, opts } = await setUp(t);
  let intercepted = 0;
  const other = new Channel("localhost:1", grpcCredentials.createInsecure(), {});
  t.after(() => other.close());
  const client = await dialed(t, {
    ...opts,
    channelOptions: {
      channelOverride: other,
      channelFactoryOverride: () => other,
      interceptors: [
        (options, nextCall) => {
          intercepted++;
          return new InterceptingCall(nextCall(options));
        },
      ],
    },
  });

  await getSecret(client);

  assert.equal(intercepted, 1);
  assert.equal(server.handshakes.length, 1);
});

test("closing ends the stream, and a call still running is cut off before the SVID expires", async (t) => {
  const { server, svid, workloadApi, opts } = await setUp(t, { client: shortLifeMs });
  const { client, close } = await dialWorkload(opts);
  const held = assert.rejects(getSecret(client, "hold"), expired);
  await until("the held call", () => server.held() === 1);
  assert.equal(workloadApi.openStreams(), 1);

  close();
  close();

  await until("the stream to be cancelled", () => workloadApi.openStreams() === 0);
  assert.throws(() => client.getSecret({ namespace: "", service: "", name: "" }, () => {}), /shut down/);
  await held;
  assertBefore(svid);
  await until("the connection to close", () => server.connections() === 0);
});

test("closing a client closes its connection and ends its Workload API stream", async (t) => {
  const { server, workloadApi, opts } = await setUp(t);
  const { client } = await dialWorkload(opts);
  await getSecret(client);

  client.close();

  await until("the connection to close", () => server.connections() === 0);
  await until("the stream to be cancelled", () => workloadApi.openStreams() === 0);
});

test("a dial that cannot build its client leaves no Workload API stream open", async (t) => {
  const { workloadApi, opts } = await setUp(t);

  await assert.rejects(dialWorkload({ ...opts, address: "" }), /Could not parse target name/);

  await until("the stream to be cancelled", () => workloadApi.openStreams() === 0);
  assert.equal(workloadApi.streamsOpened(), 1);
});

test("an unreachable Workload API fails the dial with a prefixed message", async () => {
  await assert.rejects(
    dialWorkload({ address: "localhost:1", workloadSocket: "unix:///nonexistent/agent.sock", trustDomain }),
    /^Error: signet: fetch X\.509 SVID from workload API: .*ENOENT/,
  );
});

test("a process that dials, calls, and never closes still exits", async (t) => {
  const { opts } = await setUp(t);
  const script = `
    const { dialWorkload } = await import(process.argv[1]);
    const { getSecret } = await import(process.argv[2]);
    const { client } = await dialWorkload(JSON.parse(process.argv[3]));
    await getSecret(client);
    console.log("called");
  `;
  const modules = ["./workload.js", "./fake-workload-api.js"].map((path) => new URL(path, import.meta.url).href);

  // Rejects if the child is still running at the timeout, or exits non-zero.
  const { stdout } = await promisify(execFile)(
    process.execPath,
    ["--input-type=module", "-e", script, ...modules, JSON.stringify(opts)],
    { timeout: 10_000 },
  );

  assert.equal(stdout.trim(), "called");
});
