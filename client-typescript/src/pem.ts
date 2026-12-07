// DER to PEM conversion of what the SPIFFE Workload API hands out.
import { parseCertificateBundle, type X509SVID } from "spiffe";

/** An SVID, its key, and its trust bundle in the PEM form TLS takes. */
export interface SVIDPem {
  certificate: Buffer;
  privateKey: Buffer;
  caCertificate: Buffer;
}

/** Converts an SVID from the Workload API's DER to PEM. */
export function svidToPem(svid: X509SVID): SVIDPem {
  return {
    certificate: Buffer.from(parseCertificateBundle(svid.x509Svid).toString("pem-chain")),
    privateKey: Buffer.from(derToPem(svid.x509SvidKey, "PRIVATE KEY")),
    caCertificate: Buffer.from(parseCertificateBundle(svid.bundle).toString("pem-chain")),
  };
}

/** Converts a DER-encoded blob into PEM text with the given block label. */
export function derToPem(der: Uint8Array, label: string): string {
  const base64 = Buffer.from(der).toString("base64");
  const lines: string[] = [];
  for (let i = 0; i < base64.length; i += 64) {
    lines.push(base64.slice(i, i + 64));
  }
  return `-----BEGIN ${label}-----\n${lines.join("\n")}\n-----END ${label}-----\n`;
}
