// Test fixtures for the SPIFFE workload path: a CA that issues short-lived
// SVIDs, a SPIFFE Workload API served on a real Unix socket by grpc-js with
// `spiffe`'s message types, and an mTLS signet stand-in that requires a client
// certificate and can drop its connections to force a new handshake.
// Imported by tests only.
import { mkdtemp, rm } from "node:fs/promises";
import { constants, X509Certificate } from "node:crypto";
import type { AddressInfo } from "node:net";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { setTimeout as delay } from "node:timers/promises";
import { createServer as createTlsServer, type TLSSocket } from "node:tls";
import {
  type Client,
  connectivityState,
  Metadata,
  Server,
  ServerCredentials,
  type ServerDuplexStream,
  type ServerUnaryCall,
  type ServerWritableStream,
  type ServiceError,
  status,
} from "@grpc/grpc-js";
import { Crypto } from "@peculiar/webcrypto";
import * as x509 from "@peculiar/x509";
import { type X509SVID, X509SVIDRequest, X509SVIDResponse } from "spiffe";
import { GitOpsServiceService, type GitOpsServiceClient, type GetSOPSPublicKeyResponse } from "./gen/admin/v1/admin.js";
import {
  AcquireRestartLockResponse_MessageType,
  type AcquireRestartLockRequest,
  type AcquireRestartLockResponse,
  SecretsServiceService,
  type SecretsServiceClient,
  type GetSecretRequest,
  type GetSecretResponse,
} from "./gen/signet/v1/secrets.js";
import { derToPem } from "./pem.js";

const webcrypto = new Crypto();
x509.cryptoProvider.set(webcrypto);

const keyAlgorithm = { name: "ECDSA", namedCurve: "P-256" };
const signingAlgorithm = { name: "ECDSA", hash: "SHA-256" };
const hourMs = 3_600_000;

/** An SVID as the Workload API hands it out, with what its certificate carries. */
export interface TestSVID extends X509SVID {
  notAfter: Date;
  /** Serial number as TLS reports it. */
  serial: string;
}

/** A throwaway CA that issues SVIDs for one trust domain. */
export class TestCA {
  private serial = 1;

  private constructor(
    private readonly cert: x509.X509Certificate,
    private readonly keys: Awaited<ReturnType<typeof generateKeys>>,
  ) {}

  static async create(): Promise<TestCA> {
    const keys = await generateKeys();
    const cert = await x509.X509CertificateGenerator.createSelfSigned({
      serialNumber: "01",
      name: "CN=signet-test-ca",
      notBefore: new Date(Date.now() - hourMs),
      notAfter: new Date(Date.now() + hourMs),
      signingAlgorithm,
      keys,
      extensions: [
        new x509.BasicConstraintsExtension(true, undefined, true),
        new x509.KeyUsagesExtension(x509.KeyUsageFlags.keyCertSign | x509.KeyUsageFlags.cRLSign, true),
      ],
    });
    return new TestCA(cert, keys);
  }

  /** The CA certificate as PEM. */
  get pem(): string {
    return derToPem(new Uint8Array(this.cert.rawData), "CERTIFICATE");
  }

  /** Issues an SVID that expires ttlMs from now, rounded down to a whole second. */
  async issue(spiffeId: string, ttlMs: number = hourMs): Promise<TestSVID> {
    const keys = await generateKeys();
    const cert = await x509.X509CertificateGenerator.create({
      serialNumber: (++this.serial).toString(16).padStart(2, "0"),
      subject: "CN=signet-test-svid",
      issuer: this.cert.subject,
      notBefore: new Date(Date.now() - hourMs),
      notAfter: new Date(Date.now() + ttlMs),
      signingAlgorithm,
      publicKey: keys.publicKey,
      signingKey: this.keys.privateKey,
      extensions: [
        new x509.BasicConstraintsExtension(false, undefined, true),
        new x509.KeyUsagesExtension(x509.KeyUsageFlags.digitalSignature, true),
        new x509.ExtendedKeyUsageExtension([x509.ExtendedKeyUsage.serverAuth, x509.ExtendedKeyUsage.clientAuth]),
        new x509.SubjectAlternativeNameExtension([{ type: "url", value: spiffeId }]),
      ],
    });
    return {
      spiffeId,
      x509Svid: new Uint8Array(cert.rawData),
      x509SvidKey: new Uint8Array(await webcrypto.subtle.exportKey("pkcs8", keys.privateKey)),
      bundle: new Uint8Array(this.cert.rawData),
      hint: "",
      notAfter: cert.notAfter,
      serial: new X509Certificate(Buffer.from(cert.rawData)).serialNumber,
    };
  }
}

function generateKeys() {
  return webcrypto.subtle.generateKey(keyAlgorithm, true, ["sign", "verify"]);
}

/** Resolves once svid's certificate is past its expiry. */
export async function waitUntilExpired(svid: TestSVID): Promise<void> {
  // X.509 validity has one-second granularity, so allow a whole second past it.
  await delay(Math.max(0, svid.notAfter.getTime() + 1100 - Date.now()));
}

/** Polls until condition holds, failing with what was awaited after timeoutMs. */
export async function until(what: string, condition: () => boolean, timeoutMs = 5000): Promise<void> {
  const deadline = Date.now() + timeoutMs;
  while (!condition()) {
    if (Date.now() > deadline) {
      throw new Error(`timed out after ${timeoutMs}ms waiting for ${what}`);
    }
    await delay(10);
  }
}

export interface FakeWorkloadAPI {
  /** Workload API address, "unix:///...". */
  readonly socket: string;
  /** Makes svid the current identity and sends it on every open stream. */
  push(svid: X509SVID): void;
  /** Ends every open FetchX509SVID stream, as a restarting agent does. */
  endStreams(): void;
  /** FetchX509SVID streams neither ended nor cancelled. */
  openStreams(): number;
  /** FetchX509SVID streams ever opened. */
  streamsOpened(): number;
  stop(): Promise<void>;
}

const workloadApiService = {
  fetchX509SVID: {
    path: "/SpiffeWorkloadAPI/FetchX509SVID",
    requestStream: false,
    responseStream: true,
    requestSerialize: (value: X509SVIDRequest): Buffer => Buffer.from(X509SVIDRequest.toBinary(value)),
    requestDeserialize: (value: Buffer): X509SVIDRequest => X509SVIDRequest.fromBinary(value),
    responseSerialize: (value: X509SVIDResponse): Buffer => Buffer.from(X509SVIDResponse.toBinary(value)),
    responseDeserialize: (value: Buffer): X509SVIDResponse => X509SVIDResponse.fromBinary(value),
  },
};

/** Serves FetchX509SVID on a Unix socket, sending initial as soon as a stream opens. */
export async function startFakeWorkloadAPI(initial: X509SVID): Promise<FakeWorkloadAPI> {
  const dir = await mkdtemp(join(tmpdir(), "signet-wl-"));
  const socket = `unix://${join(dir, "agent.sock")}`;
  const streams = new Set<ServerWritableStream<X509SVIDRequest, X509SVIDResponse>>();
  let current = initial;
  let opened = 0;

  const response = (svid: X509SVID): X509SVIDResponse => ({ svids: [svid], crl: [], federatedBundles: {} });
  const server = new Server();
  server.addService(workloadApiService, {
    fetchX509SVID: (call: ServerWritableStream<X509SVIDRequest, X509SVIDResponse>) => {
      if (call.metadata.get("workload.spiffe.io")[0] !== "true") {
        call.emit("error", { code: status.INVALID_ARGUMENT, details: "security header missing from request" });
        return;
      }
      opened++;
      streams.add(call);
      call.on("cancelled", () => streams.delete(call));
      call.write(response(current));
    },
  });
  await new Promise<void>((resolve, reject) => {
    server.bindAsync(socket, ServerCredentials.createInsecure(), (err) => (err ? reject(err) : resolve()));
  });

  return {
    socket,
    push: (svid) => {
      current = svid;
      for (const call of streams) call.write(response(svid));
    },
    endStreams: () => {
      for (const call of streams) call.end();
      streams.clear();
    },
    openStreams: () => streams.size,
    streamsOpened: () => opened,
    stop: async () => {
      server.forceShutdown();
      await rm(dir, { recursive: true, force: true });
    },
  };
}

/** What the mTLS server saw of one TLS handshake. */
export interface Handshake {
  /** Why the client certificate was refused, e.g. "CERT_HAS_EXPIRED"; undefined if accepted. */
  refused?: string;
  /** True if TLS session resumption skipped certificate verification. */
  resumed: boolean;
  /** Serial number of the client certificate presented. */
  clientSerial: string;
  /** Serial number of the certificate the server presented. */
  serverSerial: string;
}

export interface MtlsServer {
  /** "localhost:port". */
  readonly address: string;
  readonly handshakes: readonly Handshake[];
  /** Accepted connections still open. */
  connections(): number;
  /** Calls to the secret named "hold" still unanswered and not cancelled. */
  held(): number;
  /** Answers every held call. */
  release(): void;
  /** Messages received on AcquireRestartLock streams. */
  lockMessages(): number;
  /** Presents identity on handshakes from now on. */
  setIdentity(identity: TestSVID): void;
  /** Destroys every live connection, so that a client must handshake again. */
  dropConnections(): void;
  stop(): void;
}

/**
 * Serves SecretsService.GetSecret and AcquireRestartLock and
 * GitOpsService.GetSOPSPublicKey over TLS, accepting only clients whose
 * certificate ca signed and which is in date. TLS is terminated here rather than
 * by grpc-js so that each handshake can be observed.
 */
export async function startMtlsServer(ca: TestCA, identity: TestSVID): Promise<MtlsServer> {
  const held = new Set<() => void>();
  let lockMessages = 0;
  const secret: GetSecretResponse = { value: new Uint8Array([42]), version: 1 };
  const grpcServer = new Server();
  grpcServer.addService(SecretsServiceService, {
    getSecret: (
      call: ServerUnaryCall<GetSecretRequest, GetSecretResponse>,
      callback: (err: null, response: GetSecretResponse) => void,
    ) => {
      if (call.request.name !== "hold") {
        callback(null, secret);
        return;
      }
      const answer = () => {
        held.delete(answer);
        callback(null, secret);
      };
      held.add(answer);
      call.on("cancelled", () => held.delete(answer));
    },
    acquireRestartLock: (call: ServerDuplexStream<AcquireRestartLockRequest, AcquireRestartLockResponse>) => {
      call.on("data", () => {
        lockMessages++;
        call.write({
          messageType: AcquireRestartLockResponse_MessageType.MESSAGE_TYPE_ACQUIRED,
          position: 0,
          token: "test",
          expiresAt: undefined,
        });
      });
      call.on("error", () => {});
    },
  });
  grpcServer.addService(GitOpsServiceService, {
    getSopsPublicKey: (_call: unknown, callback: (err: null, response: GetSOPSPublicKeyResponse) => void) =>
      callback(null, { publicKey: "age1test", fingerprint: "test", createdAt: "", environment: "" }),
  });
  const injector = grpcServer.createConnectionInjector(ServerCredentials.createInsecure());

  const secureContext = (identity: TestSVID) => ({
    ca: ca.pem,
    cert: derToPem(identity.x509Svid, "CERTIFICATE"),
    key: derToPem(identity.x509SvidKey, "PRIVATE KEY"),
    secureOptions: constants.SSL_OP_NO_TICKET,
  });
  let presented = identity;
  const handshakes: Handshake[] = [];
  const sockets = new Set<TLSSocket>();
  const tlsServer = createTlsServer(
    {
      ...secureContext(identity),
      requestCert: true,
      // Refused below, where the reason can be recorded; Node's own rejection is silent.
      rejectUnauthorized: false,
      ALPNProtocols: ["h2"],
    },
    (socket) => {
      socket.on("error", () => {});
      const refused = socket.authorized ? undefined : String(socket.authorizationError);
      handshakes.push({
        refused,
        resumed: socket.isSessionReused(),
        clientSerial: socket.getPeerCertificate().serialNumber,
        serverSerial: presented.serial,
      });
      if (refused !== undefined) {
        socket.destroy();
        return;
      }
      sockets.add(socket);
      socket.on("close", () => sockets.delete(socket));
      injector.injectConnection(socket);
    },
  );
  await new Promise<void>((resolve) => tlsServer.listen(0, "localhost", resolve));

  const dropConnections = () => {
    for (const socket of sockets) socket.destroy();
  };
  return {
    address: `localhost:${(tlsServer.address() as AddressInfo).port}`,
    handshakes,
    connections: () => sockets.size,
    held: () => held.size,
    release: () => {
      for (const answer of held) answer();
    },
    lockMessages: () => lockMessages,
    setIdentity: (identity) => {
      presented = identity;
      tlsServer.setSecureContext(secureContext(identity));
    },
    dropConnections,
    stop: () => {
      tlsServer.close();
      dropConnections();
      grpcServer.forceShutdown();
    },
  };
}

/**
 * Drops the server's connections and waits until client has noticed, so that
 * its next call handshakes again rather than failing on the dying connection.
 */
export async function forceNewHandshake(server: MtlsServer, client: Client): Promise<void> {
  server.dropConnections();
  await until("the client to notice the dropped connection", () => {
    return client.getChannel().getConnectivityState(false) !== connectivityState.READY;
  });
}

/** One GetSecret call, rejecting with the gRPC ServiceError; the secret "hold" is not answered until released. */
export function getSecret(client: SecretsServiceClient, name = "token"): Promise<GetSecretResponse> {
  return new Promise((resolve, reject) => {
    client.getSecret(
      { namespace: "default", service: "app", name },
      new Metadata(),
      { deadline: Date.now() + 15_000 },
      (err: ServiceError | null, response: GetSecretResponse) => (err ? reject(err) : resolve(response)),
    );
  });
}

/** One GetSOPSPublicKey call, rejecting with the gRPC ServiceError. */
export function getSopsPublicKey(client: GitOpsServiceClient): Promise<GetSOPSPublicKeyResponse> {
  return new Promise((resolve, reject) => {
    client.getSopsPublicKey(
      { environment: "" },
      new Metadata(),
      { deadline: Date.now() + 5000 },
      (err: ServiceError | null, response: GetSOPSPublicKeyResponse) => (err ? reject(err) : resolve(response)),
    );
  });
}
