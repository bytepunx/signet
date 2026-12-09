using System.Net;
using System.Net.Security;
using System.Net.Sockets;
using System.Security.Authentication;
using System.Security.Cryptography.X509Certificates;
using Spiffe.Bundle.X509;
using Spiffe.Id;
using Spiffe.Ssl;
using Spiffe.Svid.X509;
using Spiffe.WorkloadApi;

namespace Signet;

/// <summary>
/// Bounds each workload connection by the certificates on both ends (ADR-0009): the connection
/// ends one second before the first of the client SVID's and the server's verified chain's
/// certificates expires, and no handshake is made with an expired SVID.
/// </summary>
internal static class ConnectionExpiry
{
    /// <summary>How long before the first expiry a connection ends.</summary>
    internal static readonly TimeSpan Margin = TimeSpan.FromSeconds(1);

    /// <summary>The earliest <c>NotAfter</c>, in UTC, of <paramref name="certificates"/>.</summary>
    internal static DateTime FirstExpiry(IEnumerable<X509Certificate2> certificates) =>
        certificates.Min(c => c.NotAfter.ToUniversalTime());

    /// <summary>The UTC time a connection ends: the earlier of the two expiries, less <see cref="Margin"/>.</summary>
    internal static DateTime Deadline(DateTime clientExpiry, DateTime serverExpiry) =>
        (clientExpiry < serverExpiry ? clientExpiry : serverExpiry) - Margin;

    /// <summary>
    /// Builds the server's chain from <paramref name="leaf"/> through <paramref name="presented"/>
    /// to one of <paramref name="authorities"/>, and gives the first <c>NotAfter</c> of its
    /// certificates, the trust anchor included. False when no valid chain exists, as when a
    /// certificate has expired.
    /// </summary>
    internal static bool TryServerExpiry(
        X509Certificate2 leaf,
        IEnumerable<X509Certificate2> presented,
        IEnumerable<X509Certificate2> authorities,
        out DateTime serverExpiry)
    {
        using var chain = new X509Chain();
        chain.ChainPolicy.TrustMode = X509ChainTrustMode.CustomRootTrust;
        chain.ChainPolicy.RevocationMode = X509RevocationMode.NoCheck;
        foreach (var authority in authorities)
        {
            chain.ChainPolicy.CustomTrustStore.Add(authority);
        }

        foreach (var certificate in presented)
        {
            chain.ChainPolicy.ExtraStore.Add(certificate);
        }

        if (!chain.Build(leaf))
        {
            serverExpiry = default;
            return false;
        }

        serverExpiry = FirstExpiry(chain.ChainElements.Select(e => e.Certificate));
        return true;
    }

    /// <summary>
    /// A handler whose connections are made by <see cref="ConnectAsync"/>. Its channel must be
    /// made for an <c>http://</c> address: the TLS is done under the handler, which layers none
    /// of its own.
    /// </summary>
    internal static SocketsHttpHandler CreateHandler(IX509Source source, TrustDomain trustDomain) =>
        new() { ConnectCallback = (context, ct) => ConnectAsync(context.DnsEndPoint, source, trustDomain, ct) };

    /// <summary>
    /// Connects to <paramref name="endpoint"/>, does the mutual TLS handshake with the source's
    /// current SVID, and returns the connection as a stream that ends at its deadline. Every
    /// failure is an <see cref="IOException"/>, which Grpc.Net.Client turns into <c>UNAVAILABLE</c>.
    /// </summary>
    internal static async ValueTask<Stream> ConnectAsync(
        DnsEndPoint endpoint, IX509Source source, TrustDomain trustDomain, CancellationToken cancellationToken)
    {
        var svid = source.GetX509Svid();
        var clientExpiry = FirstExpiry(svid.Certificates.Cast<X509Certificate2>());
        if (DateTime.UtcNow >= clientExpiry)
        {
            throw new IOException($"the SVID expired at {clientExpiry:O}; no handshake made");
        }

        var options = SpiffeSslConfig.GetMtlsClientOptions(
            new PinnedSvidSource(svid, source), Authorizers.AuthorizeMemberOf(trustDomain));
        var libraryCheck = options.RemoteCertificateValidationCallback!;
        DateTime? serverExpiry = null;
        options.RemoteCertificateValidationCallback = (sender, certificate, chain, errors) =>
        {
            if (certificate is null || chain is null || !libraryCheck(sender, certificate, chain, errors))
            {
                return false;
            }

            var leaf = certificate as X509Certificate2 ?? new X509Certificate2(certificate);
            var presented = chain.ChainElements.Select(e => e.Certificate).Skip(1)
                .Concat(chain.ChainPolicy.ExtraStore.Cast<X509Certificate2>());
            var authorities = source.GetX509Bundle(trustDomain).X509Authorities.Cast<X509Certificate2>();
            if (!TryServerExpiry(leaf, presented, authorities, out var expiry))
            {
                return false;
            }

            serverExpiry = expiry;
            return true;
        };
        options.ApplicationProtocols = new List<SslApplicationProtocol> { SslApplicationProtocol.Http2 };
        options.TargetHost = endpoint.Host;

        var socket = new Socket(SocketType.Stream, ProtocolType.Tcp) { NoDelay = true };
        SslStream? ssl = null;
        try
        {
            await socket.ConnectAsync(endpoint, cancellationToken).ConfigureAwait(false);
            ssl = new SslStream(new NetworkStream(socket, ownsSocket: true));
            try
            {
                await ssl.AuthenticateAsClientAsync(options, cancellationToken).ConfigureAwait(false);
            }
            catch (AuthenticationException ex)
            {
                throw new IOException($"TLS handshake with {endpoint.Host}:{endpoint.Port} failed: {ex.Message}", ex);
            }

            var deadline = Deadline(clientExpiry, serverExpiry ?? throw new IOException("no server chain was verified"));
            if (DateTime.UtcNow >= deadline)
            {
                throw new IOException($"the connection would end at {deadline:O}, which is past; no call made");
            }

            return new ExpiringStream(ssl, deadline, () => DateTime.UtcNow);
        }
        catch
        {
            if (ssl is not null)
            {
                await ssl.DisposeAsync().ConfigureAwait(false);
            }
            else
            {
                socket.Dispose();
            }

            throw;
        }
    }

    /// <summary>A source that gives one SVID, so that the handshake and its deadline agree on it.</summary>
    private sealed class PinnedSvidSource(X509Svid svid, IX509Source inner) : IX509Source
    {
        public X509Svid GetX509Svid() => svid;

        public X509Bundle GetX509Bundle(TrustDomain trustDomain) => inner.GetX509Bundle(trustDomain);

        public void Dispose()
        {
        }
    }
}

/// <summary>
/// A connection that closes at its deadline: a timer closes it, and each read and write checks
/// the wall clock, for a host that was suspended or whose clock was set forward. Nothing read
/// at or after the deadline is delivered, and nothing is written.
/// </summary>
internal sealed class ExpiringStream : Stream
{
    private static readonly TimeSpan MaxWait = TimeSpan.FromDays(1);

    private readonly Stream _inner;
    private readonly DateTime _deadline;
    private readonly Func<DateTime> _utcNow;
    private readonly Timer _timer;

    internal ExpiringStream(Stream inner, DateTime deadline, Func<DateTime> utcNow)
    {
        _inner = inner;
        _deadline = deadline;
        _utcNow = utcNow;
        _timer = new Timer(_ => Arm(), null, Timeout.InfiniteTimeSpan, Timeout.InfiniteTimeSpan);
        Arm();
    }

    private bool Expired => _utcNow() >= _deadline;

    // Closes the connection at the deadline. The wait is capped, as a Timer takes at most about
    // 49 days, and the timer re-arms itself until the deadline.
    private void Arm()
    {
        var remaining = _deadline - _utcNow();
        if (remaining <= TimeSpan.Zero)
        {
            _inner.Dispose();
            return;
        }

        try
        {
            _timer.Change(remaining < MaxWait ? remaining : MaxWait, Timeout.InfiniteTimeSpan);
        }
        catch (ObjectDisposedException)
        {
        }
    }

    private void ThrowIfExpired()
    {
        if (Expired)
        {
            _inner.Dispose();
            throw new IOException($"a certificate on this connection expires at {_deadline + ConnectionExpiry.Margin:O}");
        }
    }

    public override async ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken cancellationToken = default)
    {
        ThrowIfExpired();
        var n = await _inner.ReadAsync(buffer, cancellationToken).ConfigureAwait(false);
        if (n > 0)
        {
            ThrowIfExpired();
        }

        return n;
    }

    public override async ValueTask WriteAsync(ReadOnlyMemory<byte> buffer, CancellationToken cancellationToken = default)
    {
        ThrowIfExpired();
        await _inner.WriteAsync(buffer, cancellationToken).ConfigureAwait(false);
    }

    public override int Read(byte[] buffer, int offset, int count)
    {
        ThrowIfExpired();
        var n = _inner.Read(buffer, offset, count);
        if (n > 0)
        {
            ThrowIfExpired();
        }

        return n;
    }

    public override void Write(byte[] buffer, int offset, int count)
    {
        ThrowIfExpired();
        _inner.Write(buffer, offset, count);
    }

    public override void Flush() => _inner.Flush();

    public override Task FlushAsync(CancellationToken cancellationToken) => _inner.FlushAsync(cancellationToken);

    public override bool CanRead => _inner.CanRead;

    public override bool CanWrite => _inner.CanWrite;

    public override bool CanSeek => false;

    public override long Length => throw new NotSupportedException();

    public override long Position
    {
        get => throw new NotSupportedException();
        set => throw new NotSupportedException();
    }

    public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();

    public override void SetLength(long value) => throw new NotSupportedException();

    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            _timer.Dispose();
            _inner.Dispose();
        }

        base.Dispose(disposing);
    }

    public override async ValueTask DisposeAsync()
    {
        await _timer.DisposeAsync().ConfigureAwait(false);
        await _inner.DisposeAsync().ConfigureAwait(false);
    }
}
