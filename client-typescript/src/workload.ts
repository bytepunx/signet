// Workload access to signet over SPIFFE mTLS, mirroring the Go client's
// DialWorkload (client.go). dialWorkload and dialWorkloadGitOps present the SVID
// that is current at each TLS handshake: an X509Source (x509source.ts) follows
// the Workload API until the connection is closed. The Node SPIFFE ecosystem has
// no equivalent of go-spiffe's X509Source or its trust-domain authorization, so
// both are written here; see the "SPIFFE workload access" section of
// ../README.md.
//
// Dialing retries by itself while the Workload API reports "no identity issued"
// (identity-retry.ts, bytepunx/signet-clients#33).
//
// signet's server also accepts a workload's own SPIFFE identity for part of
// GitOpsService (SyncBundle, PatchServiceConfig, GetSOPSPublicKey;
// bytepunx/signet#23, #38, #78): dialWorkloadGitOps dials it, and
// examples/gitops-workload demonstrates it.
import type { PeerCertificate } from "node:tls";
import {
  type ChannelCredentials,
  type Client,
  type ClientOptions,
  credentials as grpcCredentials,
  experimental,
} from "@grpc/grpc-js";
import type { X509SVID } from "spiffe";
import { GitOpsServiceClient } from "./gen/admin/v1/admin.js";
import { SecretsServiceClient } from "./gen/signet/v1/secrets.js";
import { errMessage } from "./errors.js";
import { type SVIDPem, svidToPem } from "./pem.js";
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
   * or sent an update that cannot be used. The last good SVID stays in use and
   * the stream is retried. Must not throw.
   */
  onError?: (err: Error) => void;
}

export interface WorkloadConnection {
  client: SecretsServiceClient;
  /** Closes the gRPC channel and stops following the Workload API. Idempotent. */
  close(): void;
}

export interface WorkloadGitOpsConnection {
  client: GitOpsServiceClient;
  /** Closes the gRPC channel and stops following the Workload API. Idempotent. */
  close(): void;
}

/** mTLS ChannelCredentials that follow this workload's SVID until close(). */
export interface WorkloadCredentials {
  credentials: ChannelCredentials;
  /** Stops following the Workload API; the last SVID is what later handshakes present. Idempotent. */
  close(): void;
}

/**
 * rotatingWorkloadChannelCredentials builds mTLS ChannelCredentials as this
 * workload's SPIFFE identity that stay current: each TLS handshake presents the
 * SVID, and trusts the bundle, that the Workload API last sent. The server must
 * present a SPIFFE ID in trustDomain. Use it for a long-lived client of your own,
 * e.g. `new GitOpsServiceClient(opts.address, credentials, opts.channelOptions)`,
 * and call close() when done with that client. An open connection keeps the
 * certificate it was made with. Neither the stream nor its retries keep the
 * process alive once the first SVID has arrived.
 */
export async function rotatingWorkloadChannelCredentials(opts: DialWorkloadOptions): Promise<WorkloadCredentials> {
  const checkServerIdentity = authorizeTrustDomainMember(opts.trustDomain);
  const source = await openX509Source(opts);
  return {
    credentials: experimental.createCertificateProviderChannelCredentials(source, source, { checkServerIdentity }),
    close: () => source.close(),
  };
}

/**
 * workloadChannelCredentials builds mTLS ChannelCredentials from the one SVID
 * the Workload API holds now. They never rotate, so a handshake after that SVID
 * expires is refused: use them only for work shorter than the SVID's life, and
 * rotatingWorkloadChannelCredentials, dialWorkload, or dialWorkloadGitOps for
 * anything long-lived.
 */
export async function workloadChannelCredentials(opts: DialWorkloadOptions): Promise<ChannelCredentials> {
  const checkServerIdentity = authorizeTrustDomainMember(opts.trustDomain);
  const source = await openX509Source(opts);
  source.close();
  return credentialsFromPem(source.current, checkServerIdentity);
}

/**
 * dialWorkload connects a SecretsServiceClient to signet as this workload's
 * SPIFFE identity, accepting only a server in trustDomain. The channel keeps
 * working across SVID rotation until close().
 */
export async function dialWorkload(opts: DialWorkloadOptions): Promise<WorkloadConnection> {
  return dial(SecretsServiceClient, opts);
}

/**
 * dialWorkloadGitOps is dialWorkload for GitOpsServiceClient. signet's server
 * accepts a workload's own identity for SyncBundle, PatchServiceConfig, and
 * GetSOPSPublicKey (bytepunx/signet#23, #38, #78); writes to another namespace
 * or service need a CreatePolicy grant, and every other GitOpsService or
 * AdminService RPC needs the bearer-token path in client.ts.
 */
export async function dialWorkloadGitOps(opts: DialWorkloadOptions): Promise<WorkloadGitOpsConnection> {
  return dial(GitOpsServiceClient, opts);
}

async function dial<C extends Client>(
  ServiceClient: new (address: string, credentials: ChannelCredentials, options?: Partial<ClientOptions>) => C,
  opts: DialWorkloadOptions,
): Promise<{ client: C; close(): void }> {
  const workload = await rotatingWorkloadChannelCredentials(opts);
  try {
    const client = new ServiceClient(opts.address, workload.credentials, opts.channelOptions);
    return {
      client,
      close: () => {
        client.close();
        workload.close();
      },
    };
  } catch (err) {
    workload.close();
    throw err;
  }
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

/** Builds grpc-js mTLS ChannelCredentials from a fetched X509SVID. */
export function credentialsFromSVID(svid: X509SVID, checkServerIdentity: CheckServerIdentityCallback): ChannelCredentials {
  return credentialsFromPem(svidToPem(svid), checkServerIdentity);
}

function credentialsFromPem(pem: SVIDPem, checkServerIdentity: CheckServerIdentityCallback): ChannelCredentials {
  return grpcCredentials.createSsl(pem.caCertificate, pem.privateKey, pem.certificate, { checkServerIdentity });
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
