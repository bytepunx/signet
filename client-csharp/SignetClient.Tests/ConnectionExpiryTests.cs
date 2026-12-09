using System.Net;
using System.Security.Cryptography;
using System.Security.Cryptography.X509Certificates;
using Grpc.Core;
using Grpc.Net.Client;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Server.Kestrel.Core;
using Microsoft.AspNetCore.Server.Kestrel.Https;
using Microsoft.Extensions.Logging;
using Signet;
using Spiffe.Bundle.X509;
using Spiffe.Id;
using Spiffe.Svid.X509;
using Spiffe.WorkloadApi;
using Xunit;

namespace SignetClient.Tests;

/// <summary>
/// ADR-0009: a workload connection ends one second before either end's certificate expires.
/// The handshake tests run against a Kestrel server in the test process.
/// </summary>
public class ConnectionExpiryTests
{
    private static readonly TrustDomain Domain = TrustDomain.FromString("example.org");

    [Fact]
    public async Task ServerCertificateExpiring_EndsCallsOnTheConnection_AndTheChannelReachesANewCertificate()
    {
        using var pki = new TestPki();
        // The client's SVID outlasts the test, so that only the server's certificate ends the connection.
        var clientSvid = pki.Issue("spiffe://example.org/wl", TimeSpan.FromHours(1));
        await using var server = await TestServer.StartAsync(pki.Ca);
        var serverCert = pki.Issue("spiffe://example.org/signet", TimeSpan.FromSeconds(8));
        server.Certificate = serverCert;
        var serverExpiry = serverCert.NotAfter.ToUniversalTime();

        using var source = new FakeSource(
            new X509Svid(SpiffeId.FromString("spiffe://example.org/wl"), new X509Certificate2Collection(clientSvid), ""),
            new X509Bundle(Domain, new X509Certificate2Collection(new X509Certificate2(pki.Ca.RawData))));
        using var channel = GrpcChannel.ForAddress(
            $"http://127.0.0.1:{server.Port}",
            new GrpcChannelOptions { HttpHandler = ConnectionExpiry.CreateHandler(source, Domain) });
        var invoker = channel.CreateCallInvoker();

        await Echo(invoker);
        Assert.True(DateTime.UtcNow < serverExpiry - TimeSpan.FromSeconds(3), "the first call came too late in the certificate's life");

        // A unary call and a stream, both held across the expiry on the one connection.
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(30));
        var hold = Task.Run(async () =>
        {
            await invoker.AsyncUnaryCall(Method("Hold", MethodType.Unary), null,
                new CallOptions(cancellationToken: deadline.Token), Array.Empty<byte>()).ResponseAsync;
        });
        var delivered = new List<DateTime>();
        var stream = Task.Run(async () =>
        {
            using var call = invoker.AsyncServerStreamingCall(Method("Tick", MethodType.ServerStreaming), null,
                new CallOptions(cancellationToken: deadline.Token), Array.Empty<byte>());
            while (await call.ResponseStream.MoveNext(deadline.Token))
            {
                delivered.Add(DateTime.UtcNow);
            }
        });

        var holdError = await Assert.ThrowsAsync<RpcException>(() => hold);
        var streamError = await Assert.ThrowsAsync<RpcException>(() => stream);
        var failedAt = DateTime.UtcNow;

        Assert.Equal(StatusCode.Unavailable, holdError.StatusCode);
        Assert.Equal(StatusCode.Unavailable, streamError.StatusCode);
        // Cut before the certificate expired, not by something after it.
        Assert.True(failedAt < serverExpiry, $"the calls failed at {failedAt:O}, after the certificate expired at {serverExpiry:O}");
        Assert.NotEmpty(delivered);
        Assert.All(delivered, at => Assert.True(at < serverExpiry, $"a message was delivered at {at:O}, after {serverExpiry:O}"));

        // The server still presents the expired certificate: the channel makes no handshake with it.
        while (DateTime.UtcNow < serverExpiry + TimeSpan.FromMilliseconds(500))
        {
            await Task.Delay(100);
        }

        var refused = await Assert.ThrowsAsync<RpcException>(() => Echo(invoker));
        Assert.Equal(StatusCode.Unavailable, refused.StatusCode);

        // The same channel reaches the server once it presents a new certificate.
        server.Certificate = pki.Issue("spiffe://example.org/signet", TimeSpan.FromHours(1));
        await Echo(invoker);
    }

    [Fact]
    public async Task ExpiredSvid_MakesNoHandshake()
    {
        using var pki = new TestPki();
        var expired = pki.Issue("spiffe://example.org/wl", TimeSpan.FromSeconds(-5), TimeSpan.FromSeconds(-1));
        await using var server = await TestServer.StartAsync(pki.Ca);
        server.Certificate = pki.Issue("spiffe://example.org/signet", TimeSpan.FromHours(1));

        using var source = new FakeSource(
            new X509Svid(SpiffeId.FromString("spiffe://example.org/wl"), new X509Certificate2Collection(expired), ""),
            new X509Bundle(Domain, new X509Certificate2Collection(new X509Certificate2(pki.Ca.RawData))));
        using var channel = GrpcChannel.ForAddress(
            $"http://127.0.0.1:{server.Port}",
            new GrpcChannelOptions { HttpHandler = ConnectionExpiry.CreateHandler(source, Domain) });

        var error = await Assert.ThrowsAsync<RpcException>(() => Echo(channel.CreateCallInvoker()));

        Assert.Equal(StatusCode.Unavailable, error.StatusCode);
        Assert.Equal(0, server.Handshakes);
    }

    [Fact]
    public void Deadline_IsTheEarlierExpiryLessOneSecond()
    {
        var early = new DateTime(2030, 1, 1, 0, 0, 10, DateTimeKind.Utc);
        var late = early.AddHours(1);

        Assert.Equal(early.AddSeconds(-1), ConnectionExpiry.Deadline(early, late));
        Assert.Equal(early.AddSeconds(-1), ConnectionExpiry.Deadline(late, early));
    }

    [Fact]
    public void TryServerExpiry_CountsTheIntermediateAndTheAnchor()
    {
        using var pki = new TestPki();
        using var intermediate = pki.IssueCa("CN=intermediate", TimeSpan.FromMinutes(30));
        using var leaf = pki.IssueFrom(intermediate, "spiffe://example.org/signet", TimeSpan.FromHours(1));
        using var shortAnchor = new TestPki(TimeSpan.FromMinutes(10));
        using var shortLeaf = shortAnchor.Issue("spiffe://example.org/signet", TimeSpan.FromHours(1));

        // The intermediate expires before the leaf.
        Assert.True(ConnectionExpiry.TryServerExpiry(leaf, new[] { intermediate }, new[] { pki.Ca }, out var viaIntermediate));
        Assert.Equal(intermediate.NotAfter.ToUniversalTime(), viaIntermediate);

        // The anchor expires before the leaf.
        Assert.True(ConnectionExpiry.TryServerExpiry(shortLeaf, Array.Empty<X509Certificate2>(), new[] { shortAnchor.Ca }, out var viaAnchor));
        Assert.Equal(shortAnchor.Ca.NotAfter.ToUniversalTime(), viaAnchor);
    }

    [Fact]
    public void TryServerExpiry_ExpiredLeaf_BuildsNoChain()
    {
        using var pki = new TestPki();
        using var leaf = pki.Issue("spiffe://example.org/signet", TimeSpan.FromSeconds(-5), TimeSpan.FromSeconds(-1));

        Assert.False(ConnectionExpiry.TryServerExpiry(leaf, Array.Empty<X509Certificate2>(), new[] { pki.Ca }, out _));
    }

    [Fact]
    public async Task ExpiringStream_PastItsDeadline_DeliversAndSendsNothing()
    {
        var now = new DateTime(2030, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var inner = new MemoryStream(new byte[] { 1, 2, 3 });
        await using var stream = new ExpiringStream(inner, now.AddSeconds(5), () => now);
        var buffer = new byte[3];

        Assert.Equal(3, await stream.ReadAsync(buffer));

        now = now.AddSeconds(5);
        await Assert.ThrowsAsync<IOException>(async () => await stream.ReadAsync(buffer));
        await Assert.ThrowsAsync<IOException>(async () => await stream.WriteAsync(buffer));
        Assert.False(inner.CanRead);
    }

    [Fact]
    public async Task ExpiringStream_ReadThatReturnsAfterTheDeadline_DeliversNothing()
    {
        var now = new DateTime(2030, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var inner = new ClockSettingStream(new byte[] { 1, 2, 3 }, () => now = now.AddSeconds(10));
        await using var stream = new ExpiringStream(inner, now.AddSeconds(5), () => now);

        await Assert.ThrowsAsync<IOException>(async () => await stream.ReadAsync(new byte[3]));
    }

    private static Method<byte[], byte[]> Method(string name, MethodType type) =>
        new(type, "test.Test", name, Marshallers.Create(b => b, b => b), Marshallers.Create(b => b, b => b));

    private static async Task Echo(CallInvoker invoker) =>
        await invoker.AsyncUnaryCall(Method("Echo", MethodType.Unary), null, new CallOptions(), Array.Empty<byte>()).ResponseAsync;

    /// <summary>A stream that moves the clock when it is read, as time passing during the read.</summary>
    private sealed class ClockSettingStream(byte[] data, Action onRead) : MemoryStream(data)
    {
        public override ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken cancellationToken = default)
        {
            onRead();
            return base.ReadAsync(buffer, cancellationToken);
        }
    }

    private sealed class FakeSource(X509Svid svid, X509Bundle bundle) : IX509Source
    {
        public X509Svid GetX509Svid() => svid;

        public X509Bundle GetX509Bundle(TrustDomain trustDomain) => bundle;

        public void Dispose()
        {
        }
    }

    /// <summary>A certificate authority that issues SPIFFE certificates.</summary>
    private sealed class TestPki(TimeSpan? caLife = null) : IDisposable
    {
        public X509Certificate2 Ca { get; } = CreateCa(caLife ?? TimeSpan.FromDays(1));

        private static X509Certificate2 CreateCa(TimeSpan life)
        {
            using var key = ECDsa.Create(ECCurve.NamedCurves.nistP256);
            var request = new CertificateRequest("CN=root", key, HashAlgorithmName.SHA256);
            request.CertificateExtensions.Add(new X509BasicConstraintsExtension(true, false, 0, true));
            request.CertificateExtensions.Add(new X509KeyUsageExtension(X509KeyUsageFlags.KeyCertSign, true));
            var now = DateTimeOffset.UtcNow;
            return request.CreateSelfSigned(now.AddHours(-1), now + life);
        }

        public X509Certificate2 Issue(string uri, TimeSpan life) => Issue(uri, TimeSpan.FromMinutes(-1), life);

        public X509Certificate2 Issue(string uri, TimeSpan from, TimeSpan until) => IssueFrom(Ca, uri, from, until, false);

        public X509Certificate2 IssueFrom(X509Certificate2 issuer, string uri, TimeSpan life) =>
            IssueFrom(issuer, uri, TimeSpan.FromMinutes(-1), life, false);

        public X509Certificate2 IssueCa(string subject, TimeSpan life) => IssueFrom(Ca, subject, TimeSpan.FromMinutes(-1), life, true);

        private static X509Certificate2 IssueFrom(
            X509Certificate2 issuer, string name, TimeSpan from, TimeSpan until, bool isCa)
        {
            using var key = ECDsa.Create(ECCurve.NamedCurves.nistP256);
            var request = new CertificateRequest(isCa ? name : "CN=workload", key, HashAlgorithmName.SHA256);
            request.CertificateExtensions.Add(new X509BasicConstraintsExtension(isCa, false, 0, true));
            request.CertificateExtensions.Add(new X509KeyUsageExtension(
                isCa ? X509KeyUsageFlags.KeyCertSign : X509KeyUsageFlags.DigitalSignature, true));
            if (!isCa)
            {
                var san = new SubjectAlternativeNameBuilder();
                san.AddUri(new Uri(name));
                request.CertificateExtensions.Add(san.Build());
            }

            var now = DateTimeOffset.UtcNow;
            // The generator overload, as the other refuses a certificate that outlives its issuer,
            // which a test of the anchor's expiry needs.
            using var issuerKey = issuer.GetECDsaPrivateKey()!;
            var certificate = request.Create(
                issuer.SubjectName, X509SignatureGenerator.CreateForECDsa(issuerKey), now + from, now + until,
                RandomNumberGenerator.GetBytes(8));
            return new X509Certificate2(certificate.CopyWithPrivateKey(key).Export(X509ContentType.Pfx));
        }

        public void Dispose() => Ca.Dispose();
    }

    /// <summary>
    /// A Kestrel server speaking gRPC over mutual TLS. <c>Echo</c> answers at once, <c>Hold</c>
    /// does not answer, and <c>Tick</c> sends a message every 200 ms.
    /// </summary>
    private sealed class TestServer : IAsyncDisposable
    {
        private readonly WebApplication _app;
        private int _handshakes;

        private TestServer(WebApplication app, int port)
        {
            _app = app;
            Port = port;
        }

        public int Port { get; }

        public int Handshakes => Volatile.Read(ref _handshakes);

        public X509Certificate2? Certificate { get; set; }

        public static async Task<TestServer> StartAsync(X509Certificate2 ca)
        {
            TestServer? self = null;
            var builder = WebApplication.CreateBuilder();
            builder.Logging.ClearProviders();
            builder.WebHost.ConfigureKestrel(k =>
            {
                // The client sends its request scheme as http, as its handler does no TLS of its own.
                k.AllowAlternateSchemes = true;
                k.Listen(IPAddress.Loopback, 0, o =>
                {
                    o.Protocols = HttpProtocols.Http2;
                    o.UseHttps(new HttpsConnectionAdapterOptions
                    {
                        ServerCertificateSelector = (_, _) =>
                        {
                            Interlocked.Increment(ref self!._handshakes);
                            return self.Certificate;
                        },
                        ClientCertificateMode = ClientCertificateMode.RequireCertificate,
                        ClientCertificateValidation = (_, _, _) => true,
                    });
                });
            });
            var app = builder.Build();
            app.Run(Handle);
            await app.StartAsync();
            var port = new Uri(app.Urls.First()).Port;
            self = new TestServer(app, port);
            return self;
        }

        private static async Task Handle(HttpContext context)
        {
            var buffer = new byte[1024];
            while (await context.Request.Body.ReadAsync(buffer) > 0)
            {
            }

            context.Response.ContentType = "application/grpc";
            var empty = new byte[] { 0, 0, 0, 0, 0 };
            var path = context.Request.Path.Value!;
            try
            {
                if (path.EndsWith("/Hold"))
                {
                    await Task.Delay(TimeSpan.FromSeconds(60), context.RequestAborted);
                }
                else if (path.EndsWith("/Tick"))
                {
                    while (true)
                    {
                        await context.Response.Body.WriteAsync(empty, context.RequestAborted);
                        await context.Response.Body.FlushAsync(context.RequestAborted);
                        await Task.Delay(200, context.RequestAborted);
                    }
                }
                else
                {
                    await context.Response.Body.WriteAsync(empty, context.RequestAborted);
                }
            }
            catch (OperationCanceledException)
            {
                return;
            }

            context.Response.AppendTrailer("grpc-status", "0");
        }

        public async ValueTask DisposeAsync()
        {
            await _app.StopAsync();
            await _app.DisposeAsync();
        }
    }
}
