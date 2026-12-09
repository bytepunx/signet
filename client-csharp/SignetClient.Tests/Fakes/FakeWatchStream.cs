using System.Threading.Channels;
using Signet;

namespace SignetClient.Tests.Fakes;

/// <summary>
/// Hand-written fake satisfying <see cref="IWatchStream"/>. Mirrors go/restart_test.go's
/// <c>fakeWatchStream</c>, including exposing a receive-call counter so tests can deterministically
/// wait for a scripted batch of responses to be fully drained before asserting on coalescing.
/// </summary>
internal sealed class FakeWatchStream : IWatchStream
{
    private readonly Channel<(Signet.V1.WatchServiceBundleResponse? Resp, Exception? Err)> _responses;
    private int _receiveCalls;
    private int _pushed;

    internal FakeWatchStream(int capacity = 16)
    {
        _responses = Channel.CreateBounded<(Signet.V1.WatchServiceBundleResponse?, Exception?)>(capacity);
    }

    internal void PushChanged(string revision = "") =>
        PushEvent(Signet.V1.WatchServiceBundleResponse.Types.EventType.Changed, revision);

    internal void PushCurrent(string revision) =>
        PushEvent(Signet.V1.WatchServiceBundleResponse.Types.EventType.Current, revision);

    internal void PushError(Exception error) => Push((null, error));

    internal int ReceiveCalls => Volatile.Read(ref _receiveCalls);

    /// <summary>True once everything pushed has been handled and the next receive is waiting.</summary>
    internal bool Drained => ReceiveCalls > _pushed;

    private void PushEvent(Signet.V1.WatchServiceBundleResponse.Types.EventType type, string revision) =>
        Push((new Signet.V1.WatchServiceBundleResponse { EventType = type, Revision = revision }, null));

    private void Push((Signet.V1.WatchServiceBundleResponse? Resp, Exception? Err) item)
    {
        if (!_responses.Writer.TryWrite(item))
        {
            throw new InvalidOperationException("FakeWatchStream is full: raise its capacity");
        }

        _pushed++;
    }

    public async Task<Signet.V1.WatchServiceBundleResponse> ReceiveAsync(CancellationToken cancellationToken = default)
    {
        Interlocked.Increment(ref _receiveCalls);

        (Signet.V1.WatchServiceBundleResponse? Resp, Exception? Err) item;
        try
        {
            item = await _responses.Reader.ReadAsync(cancellationToken).ConfigureAwait(false);
        }
        catch (ChannelClosedException)
        {
            throw new StreamClosedException("stream closed");
        }

        if (item.Err is not null)
        {
            throw item.Err;
        }

        return item.Resp!;
    }
}
