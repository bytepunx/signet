// SVID expiry on a long-lived channel, against a fake Workload API on a Unix
// socket and an mTLS server that requires an in-date client certificate (see
// fake-workload-api.ts). Real sockets and handshakes; no SPIRE instance.
import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { type TestContext, test } from "node:test";
import { promisify } from "node:util";
import { type Client, status } from "@grpc/grpc-js";
import {
  forceNewHandshake,
  getSecret,
  getSopsPublicKey,
  startFakeWorkloadAPI,
  startMtlsServer,
  TestCA,
  until,
  waitUntilExpired,
} from "./fake-workload-api.js";
import { SecretsServiceClient } from "./gen/signet/v1/secrets.js";
import { dialWorkload, dialWorkloadGitOps, type DialWorkloadOptions, workloadChannelCredentials } from "./workload.js";

const trustDomain = "example.org";
const clientId = `spiffe://${trustDomain}/ns/default/sa/app`;
const serverId = `spiffe://${trustDomain}/ns/default/sa/signet`;

test("credentials holding one SVID are refused at the first handshake after it expires", async (t) => {
  const ca = await TestCA.create();
  const server = await startMtlsServer(ca, await ca.issue(serverId));
  t.after(() => server.stop());
  const shortLived = await ca.issue(clientId, 3000);
  const workloadApi = await startFakeWorkloadAPI(shortLived);
  t.after(() => workloadApi.stop());
  const opts = { address: server.address, workloadSocket: workloadApi.socket, trustDomain };

  // workloadChannelCredentials never rotates: it is what dialWorkload held
  // before S-0044, the one SVID read from the Workload API.
  const client = new SecretsServiceClient(server.address, await workloadChannelCredentials(opts));
  t.after(() => client.close());
  await getSecret(client);
  await forceNewHandshake(server, client);
  await getSecret(client);

  // The Workload API rotates, which these credentials never see.
  workloadApi.push(await ca.issue(clientId));
  await waitUntilExpired(shortLived);
  // The established connection outlives the certificate it was made with.
  await getSecret(client);

  await forceNewHandshake(server, client);
  await assert.rejects(getSecret(client), { code: status.UNAVAILABLE });
  assert.equal(server.handshakes.at(-1)?.refused, "CERT_HAS_EXPIRED");

  // The same server and socket accept an in-date SVID.
  const fresh = new SecretsServiceClient(server.address, await workloadChannelCredentials(opts));
  t.after(() => fresh.close());
  await getSecret(fresh);
  assert.equal(server.handshakes.at(-1)?.refused, undefined);
  assert.ok(
    server.handshakes.every((handshake) => !handshake.resumed),
    "a resumed TLS session would skip client certificate verification",
  );
});

/** A signet stand-in and a Workload API whose current SVID lives svidTtlMs. */
async function setUp(t: TestContext, svidTtlMs?: number) {
  const ca = await TestCA.create();
  const server = await startMtlsServer(ca, await ca.issue(serverId));
  t.after(() => server.stop());
  const svid = await ca.issue(clientId, svidTtlMs);
  const workloadApi = await startFakeWorkloadAPI(svid);
  t.after(() => workloadApi.stop());
  const opts: DialWorkloadOptions = { address: server.address, workloadSocket: workloadApi.socket, trustDomain };
  return { ca, server, svid, workloadApi, opts };
}

async function outlivesItsFirstSVID<C extends Client>(
  t: TestContext,
  dial: (opts: DialWorkloadOptions) => Promise<{ client: C; close(): void }>,
  call: (client: C) => Promise<unknown>,
) {
  const { ca, server, svid, workloadApi, opts } = await setUp(t, 3000);
  const connection = await dial(opts);
  t.after(() => connection.close());
  await call(connection.client);

  workloadApi.push(await ca.issue(clientId));
  await waitUntilExpired(svid);
  await forceNewHandshake(server, connection.client);

  await call(connection.client);
  assert.deepEqual(
    server.handshakes.map((handshake) => handshake.refused),
    [undefined, undefined],
  );
}

test("a channel from dialWorkload keeps working after the SVID it was dialed with expires", (t) =>
  outlivesItsFirstSVID(t, dialWorkload, getSecret));

test("a channel from dialWorkloadGitOps keeps working after the SVID it was dialed with expires", (t) =>
  outlivesItsFirstSVID(t, dialWorkloadGitOps, getSopsPublicKey));

test("a channel keeps working, and says why, while the Workload API is down", async (t) => {
  const { server, workloadApi, opts } = await setUp(t);
  const errors: Error[] = [];
  const connection = await dialWorkload({ ...opts, onError: (err) => errors.push(err) });
  t.after(() => connection.close());

  await workloadApi.stop();
  await until("the lost stream to be reported", () => errors.length > 0);
  await getSecret(connection.client);
  await forceNewHandshake(server, connection.client);
  await getSecret(connection.client);
});

test("closing a dialed connection ends its Workload API stream", async (t) => {
  const { workloadApi, opts } = await setUp(t);
  const connection = await dialWorkload(opts);
  assert.equal(workloadApi.openStreams(), 1);

  connection.close();
  connection.close();

  await until("the stream to be cancelled", () => workloadApi.openStreams() === 0);
});

test("a dial that cannot build its client leaves no Workload API stream open", async (t) => {
  const { workloadApi, opts } = await setUp(t);

  await assert.rejects(dialWorkload({ ...opts, address: "" }), /Could not parse target name/);

  await until("the stream to be cancelled", () => workloadApi.openStreams() === 0);
  assert.equal(workloadApi.streamsOpened(), 1);
});

test("workloadChannelCredentials leaves no Workload API stream open", async (t) => {
  const { workloadApi, opts } = await setUp(t);

  await workloadChannelCredentials(opts);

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
