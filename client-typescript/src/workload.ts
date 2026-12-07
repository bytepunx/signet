// Workload access to signet over SPIFFE mTLS, mirroring the Go client's
// DialWorkload (client.go). A dialed client moves to each new SVID the Workload
// API sends (x509source.ts, rotating-channel.ts) and uses no certificate that
// has expired. The Node SPIFFE ecosystem has no equivalent of go-spiffe's
// X509Source or its trust-domain authorization, so both are written here; see
// the "SPIFFE workload access" section of ../README.md.
//
// Dialing retries by itself while the Workload API reports "no identity issued"
// (identity-retry.ts, bytepunx/signet-clients#33).
//
// signet's server also accepts a workload's own SPIFFE identity for part of
// GitOpsService (SyncBundle, PatchServiceConfig, GetSOPSPublicKey;
// bytepunx/signet#23, #38, #78): dialWorkloadGitOps dials it, and
// examples/gitops-workload demonstrates it.
import type { PeerCertificate } from "node:tls";
import { type ChannelCredentials, type Client, type ClientOptions, credentials as grpcCredentials } from "@grpc/grpc-js";
import { GitOpsServiceClient } from "./gen/admin/v1/admin.js";
import { SecretsServiceClient } from "./gen/signet/v1/secrets.js";
import { errMessage } from "./errors.js";
import { RotatingChannel } from "./rotating-channel.js";
import { workloadApiStream } from "./workload-api.js";
import { X509Source } from "./x509source.js";

export {
  isNoIdentityIssuedErr,
  retryUntilIdentityIssued,
  workloadDialBackoffMs,
  workloadDialMaxAttempts,
} from "./identity-retry.js";
export { derToPem } from "./pem.js";

/**
 * Matches @grpc/grpc-js's VerifyOptions.checkServerIdentity signature. Not
 * imported directly because grpc-js does not re-export the
 * CheckServerIdentityCallback type name from its package root — only the
 * containing VerifyOptions interface, which structurally accepts this type.
 */
export type CheckServerIdentityCallback = (hostname: string, cert: PeerCertificate) => Error | undefined;

export interface DialWorkloadOptions {
  /** signet workload gRPC address, e.g. "signet.internal:8443". */
  address: string;
  /**
   * SPIFFE Workload API socket, e.g. "unix:///run/spire/sockets/agent.sock".
   * Defaults to the SPIFFE_ENDPOINT_SOCKET environment variable if omitted.
   */
  workloadSocket?: string;
  /**
   * Trust domain the signet server's presented SPIFFE ID must belong to
   * (e.g. "example.org", with or without a "spiffe://" prefix). Connections
   * presenting an identity from any other trust domain are rejected.
   */
  trustDomain: string;
  channelOptions?: Partial<ClientOptions>;
  /**
   * Told why SVID rotation is failing: the Workload API stream ended or failed,
   * sent an update that cannot be used, or the SVID expired with no new one. The
   * last good SVID is used until it expires, never after. Must not throw.
   */
  onError?: (err: Error) => void;
}

export interface WorkloadClientConnection<C extends Client> {
  client: C;
  /** Closes the gRPC channel and stops following the Workload API, as client.close() does. Idempotent. */
  close(): void;
}

export type WorkloadConnection = WorkloadClientConnection<SecretsServiceClient>;
export type WorkloadGitOpsConnection = WorkloadClientConnection<GitOpsServiceClient>;

/**
 * dialWorkloadClient connects any generated gRPC client to opts.address as this
 * workload's SPIFFE identity, accepting only a server in trustDomain. Each new
 * SVID takes new calls as it arrives. No call is sent or carried once either
 * end's certificate has expired: a call or stream still running then fails with
 * UNAVAILABLE, and while there is no unexpired SVID so does every new one.
 * channelOptions apply; a channelOverride or channelFactoryOverride in them is
 * ignored, since the connection's channel is what rotates.
 */
export async function dialWorkloadClient<C extends Client>(
  ServiceClient: new (address: string, credentials: ChannelCredentials, options?: Partial<ClientOptions>) => C,
  opts: DialWorkloadOptions,
): Promise<WorkloadClientConnection<C>> {
  const checkServerIdentity = authorizeTrustDomainMember(opts.trustDomain);
  const { channelOverride: _override, channelFactoryOverride: _factory, ...clientOptions } = opts.channelOptions ?? {};
  const source = await openX509Source(opts);
  let channel: RotatingChannel | undefined;
  try {
    channel = new RotatingChannel(opts.address, clientOptions, source, checkServerIdentity, opts.onError);
    // The channel carries the credentials. These go unused, and with no client
    // certificate would be refused by signet if they were not.
    const client = new ServiceClient(opts.address, grpcCredentials.createSsl(), {
      ...clientOptions,
      channelOverride: channel,
    });
    return { client, close: () => client.close() };
  } catch (err) {
    channel?.close();
    source.close();
    throw err;
  }
}

/** dialWorkloadClient for SecretsServiceClient. */
export async function dialWorkload(opts: DialWorkloadOptions): Promise<WorkloadConnection> {
  return dialWorkloadClient(SecretsServiceClient, opts);
}

/**
 * dialWorkloadClient for GitOpsServiceClient. signet's server accepts a
 * workload's own identity for SyncBundle, PatchServiceConfig, and
 * GetSOPSPublicKey (bytepunx/signet#23, #38, #78); writes to another namespace
 * or service need a CreatePolicy grant, and every other GitOpsService or
 * AdminService RPC needs the bearer-token path in client.ts.
 */
export async function dialWorkloadGitOps(opts: DialWorkloadOptions): Promise<WorkloadGitOpsConnection> {
  return dialWorkloadClient(GitOpsServiceClient, opts);
}

/** Opens a source on the Workload API, resolving with its first SVID. */
async function openX509Source(opts: DialWorkloadOptions): Promise<X509Source> {
  let stream;
  try {
    stream = workloadApiStream(opts.workloadSocket);
  } catch (err) {
    throw new Error(`signet: connect to SPIFFE workload API: ${errMessage(err)}`);
  }
  try {
    return await X509Source.open(stream, { onError: opts.onError });
  } catch (err) {
    throw new Error(`signet: fetch X.509 SVID from workload API: ${errMessage(err)}`);
  }
}

/**
 * authorizeTrustDomainMember returns a grpc-js checkServerIdentity callback
 * that accepts a peer certificate only if it presents a SPIFFE ID (a
 * "URI:spiffe://..." subject alternative name) belonging to trustDomain.
 * This is the same policy as go-spiffe's tlsconfig.AuthorizeMemberOf,
 * reimplemented here because no maintained Node SPIFFE library provides it
 * (see the README's SPIFFE gap writeup).
 */
export function authorizeTrustDomainMember(trustDomain: string): CheckServerIdentityCallback {
  const expected = normalizeTrustDomain(trustDomain);
  return (_hostname: string, cert: PeerCertificate): Error | undefined => {
    const spiffeId = extractSpiffeId(cert);
    if (!spiffeId) {
      return new Error(
        `signet: server did not present a SPIFFE ID (no "URI:spiffe://" subject alternative name found); expected trust domain "${expected}"`,
      );
    }
    const presented = trustDomainOf(spiffeId);
    if (presented !== expected) {
      return new Error(
        `signet: server SPIFFE ID "${spiffeId}" belongs to trust domain "${presented}", not the expected trust domain "${expected}"`,
      );
    }
    return undefined;
  };
}

function extractSpiffeId(cert: PeerCertificate): string | undefined {
  const san = cert.subjectaltname;
  if (!san) return undefined;
  for (const part of san.split(/,\s*/)) {
    if (part.startsWith("URI:spiffe://")) {
      return part.slice("URI:".length);
    }
  }
  return undefined;
}

function trustDomainOf(spiffeId: string): string {
  const withoutScheme = spiffeId.slice("spiffe://".length);
  const slashIdx = withoutScheme.indexOf("/");
  return slashIdx === -1 ? withoutScheme : withoutScheme.slice(0, slashIdx);
}

function normalizeTrustDomain(trustDomain: string): string {
  const trimmed = trustDomain.trim();
  if (trimmed === "") {
    throw new Error("signet: trust domain must not be empty");
  }
  const withoutScheme = trimmed.startsWith("spiffe://") ? trimmed.slice("spiffe://".length) : trimmed;
  if (withoutScheme.includes("/")) {
    throw new Error(`signet: invalid trust domain "${trustDomain}": must not contain a path`);
  }
  return withoutScheme;
}
