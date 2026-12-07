// SVID expiry on a long-lived channel, against a fake Workload API read by the
// real `spiffe` client and an mTLS server that requires an in-date client
// certificate (see fake-workload-api.ts). Real sockets and handshakes; no
// SPIRE instance.
import assert from "node:assert/strict";
import { test } from "node:test";
import { status } from "@grpc/grpc-js";
import {
  forceNewHandshake,
  getSecret,
  startFakeWorkloadAPI,
  startMtlsServer,
  TestCA,
  waitUntilExpired,
} from "./fake-workload-api.js";
import { SecretsServiceClient } from "./gen/signet/v1/secrets.js";
import { workloadChannelCredentials } from "./workload.js";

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

  // The credentials dialWorkload held before it rotated: credentialsFromSVID
  // over the one SVID read from the Workload API.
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
