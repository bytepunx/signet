// The SPIFFE Workload API's FetchX509SVID stream, read with node:http2 rather
// than the `spiffe` client (ADR-0002): `spiffe` runs on grpc-js, which keeps the
// process alive for as long as any call is open, with no way to opt out, so a
// stream held for a connection's whole life would stop every short-lived script
// from exiting. `spiffe` still supplies the messages.
import { connect as connectHttp2, type IncomingHttpHeaders } from "node:http2";
import { connect as connectSocket, type NetConnectOpts } from "node:net";
import { status } from "@grpc/grpc-js";
import { type X509SVID, X509SVIDResponse } from "spiffe";

/** One message of the FetchX509SVID stream: the workload's SVIDs, the default one first. */
export interface X509SVIDUpdate {
  svids: X509SVID[];
}

/** Opens one FetchX509SVID stream, which ends when signal aborts. */
export type X509SVIDStream = (signal: AbortSignal) => AsyncIterable<X509SVIDUpdate>;

/**
 * Reads FetchX509SVID from the Workload API at endpoint ("unix:///path" or
 * "tcp://host:port", by default SPIFFE_ENDPOINT_SOCKET) without keeping the
 * process alive. A failed call rejects with the gRPC status name in `code`.
 */
export function workloadApiStream(endpoint = process.env.SPIFFE_ENDPOINT_SOCKET): X509SVIDStream {
  if (!endpoint) {
    throw new Error("SPIFFE_ENDPOINT_SOCKET environment variable is not set");
  }
  const target = connectOptions(endpoint);
  return (signal) => fetchX509SVID(target, signal);
}

function connectOptions(endpoint: string): NetConnectOpts {
  if (endpoint.startsWith("unix:")) {
    return { path: endpoint.slice("unix:".length).replace(/^\/\/(?=\/)/, "") };
  }
  const { hostname, port } = new URL(`tcp://${endpoint.replace(/^(tcp|dns):\/*/, "")}`);
  if (port === "") {
    throw new Error(`SPIFFE workload API endpoint "${endpoint}" has no port`);
  }
  return { host: hostname.replace(/^\[|\]$/g, ""), port: Number(port) };
}

async function* fetchX509SVID(target: NetConnectOpts, signal: AbortSignal): AsyncGenerator<X509SVIDUpdate> {
  if (signal.aborted) return;
  const session = connectHttp2("http://localhost", { createConnection: () => connectSocket(target) });
  const cancel = () => session.destroy();
  signal.addEventListener("abort", cancel, { once: true });
  let connectionError: Error | undefined;
  try {
    session.on("error", (err) => (connectionError = err));
    session.unref();

    const stream = session.request({
      ":method": "POST",
      ":path": "/SpiffeWorkloadAPI/FetchX509SVID",
      "content-type": "application/grpc",
      te: "trailers",
      "workload.spiffe.io": "true",
    });
    let result: { code: number; detail: string } | undefined;
    const readStatus = (headers: IncomingHttpHeaders) => {
      if (headers["grpc-status"] !== undefined) {
        result = { code: Number(headers["grpc-status"]), detail: String(headers["grpc-message"] ?? "") };
      }
    };
    stream.on("response", readStatus);
    stream.on("trailers", readStatus);
    // The request message has no fields: an uncompressed gRPC frame of length 0.
    stream.end(Buffer.alloc(5));

    // gRPC frames each message with a compression flag and a 4-byte length.
    let buffered: Buffer = Buffer.alloc(0);
    for await (const chunk of stream) {
      buffered = Buffer.concat([buffered, chunk as Buffer]);
      while (buffered.length >= 5 && buffered.length >= 5 + buffered.readUInt32BE(1)) {
        const end = 5 + buffered.readUInt32BE(1);
        if (buffered[0] !== 0) {
          throw new Error("workload API sent a compressed message, which was not asked for");
        }
        yield X509SVIDResponse.fromBinary(buffered.subarray(5, end));
        buffered = buffered.subarray(end);
      }
    }

    if (!result) {
      throw new Error("workload API ended the stream without a gRPC status");
    }
    if (result.code !== status.OK) {
      const code = status[result.code];
      throw Object.assign(new Error(`${code}: ${result.detail}`), { code });
    }
  } catch (err) {
    throw connectionError ?? err;
  } finally {
    signal.removeEventListener("abort", cancel);
    session.destroy();
  }
}
