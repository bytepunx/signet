using System.Threading.Channels;
using Grpc.Core;
using Signet;
using SignetClient.Tests.Fakes;
using Xunit;

namespace SignetClient.Tests;

/// <summary>Ports every case from go/restart_test.go's watch-loop coverage.</summary>
public class WatchTests
{
    [Fact]
    public async Task WatchLoop_CoalescesRapidChanges()
    {
        // 3 changes are pushed but the response channel is never closed, so after they're
        // drained the 4th Receive call just blocks — no error, no reconnect, so open() is only
        // ever called once.
        var stream = new FakeWatchStream();
        stream.PushChanged();
        stream.PushChanged();
        stream.PushChanged();

        var channel = Channel.CreateBounded<bool>(new BoundedChannelOptions(1)
        {
            FullMode = BoundedChannelFullMode.DropWrite,
        });

        using var cts = new CancellationTokenSource();
        _ = Restart.WatchLoopAsync(channel.Writer, _ => Task.FromResult<IWatchStream>(stream), cts.Token);

        // Wait until the loop has actually drained all 3 pushed events (the 4th Receive call is
        // the one that blocks) before checking coalescing — otherwise this is racy: consuming
        // the first signal before all 3 are processed just frees the buffer for a legitimately
        // new one.
        var deadline = DateTime.UtcNow.AddSeconds(2);
        while (stream.ReceiveCalls < 4 && DateTime.UtcNow < deadline)
        {
            await Task.Delay(5);
        }

        Assert.True(stream.ReceiveCalls >= 4, $"only issued {stream.ReceiveCalls} Receive calls, want >= 4");
        Assert.True(channel.Reader.TryPeek(out _), "expected exactly 1 coalesced pending signal");

        Assert.True(channel.Reader.TryRead(out _));
        Assert.False(channel.Reader.TryRead(out _), "expected no further pending signal after draining the coalesced one");

        cts.Cancel();
    }

    [Fact]
    public async Task WatchLoop_ReconnectsAfterStreamError()
    {
        var first = new FakeWatchStream();
        first.PushError(new InvalidOperationException("boom"));

        var second = new FakeWatchStream();
        second.PushChanged();

        var attempt = 0;
        var gate = new object();

        var channel = Channel.CreateBounded<bool>(new BoundedChannelOptions(1)
        {
            FullMode = BoundedChannelFullMode.DropWrite,
        });

        using var cts = new CancellationTokenSource(TimeSpan.FromSeconds(5));
        _ = Restart.WatchLoopAsync(
            channel.Writer,
            _ =>
            {
                IWatchStream chosen;
                lock (gate)
                {
                    attempt++;
                    chosen = attempt == 1 ? first : second;
                }

                return Task.FromResult(chosen);
            },
            cts.Token);

        var read = await channel.Reader.WaitToReadAsync(cts.Token);
        Assert.True(read, "expected the watch loop to reconnect and eventually deliver a change");
    }

    [Fact]
    public async Task WatchLoop_SignalsChangeMadeWhileTheStreamWasClosed()
    {
        var first = Dropped(s => s.PushCurrent("r1"));
        var second = new FakeWatchStream();
        second.PushCurrent("r2");

        Assert.Equal(1, await CountSignalsAsync(first, second));
    }

    [Fact]
    public async Task WatchLoop_DoesNotSignalTheFirstCurrent()
    {
        var stream = new FakeWatchStream();
        stream.PushCurrent("r1");

        Assert.Equal(0, await CountSignalsAsync(stream));
    }

    [Fact]
    public async Task WatchLoop_DoesNotSignalReopenWithTheSameRevision()
    {
        var first = Dropped(s => s.PushCurrent("r1"));
        var second = new FakeWatchStream();
        second.PushCurrent("r1");

        Assert.Equal(0, await CountSignalsAsync(first, second));
    }

    [Fact]
    public async Task WatchLoop_DoesNotSignalAgainForARevisionAChangeCarried()
    {
        var first = Dropped(s =>
        {
            s.PushCurrent("r1");
            s.PushChanged("r2");
        });
        var second = new FakeWatchStream();
        second.PushCurrent("r2");

        // The one signal is the CHANGED itself.
        Assert.Equal(1, await CountSignalsAsync(first, second));
    }

    [Fact]
    public async Task WatchLoop_KeepsTheRevisionAfterAChangeWithoutOne()
    {
        var first = Dropped(s =>
        {
            s.PushCurrent("r1");
            s.PushChanged();
        });
        var second = new FakeWatchStream();
        second.PushCurrent("r2");

        // One for the CHANGED, one for the revision that differs from the one still remembered.
        Assert.Equal(2, await CountSignalsAsync(first, second));
    }

    [Fact]
    public async Task WatchLoop_SignalsAFirstCurrentThatDiffersFromTheSeededRevision()
    {
        var stream = new FakeWatchStream();
        stream.PushCurrent("B");

        Assert.Equal(1, await CountSignalsSeededAsync("A", stream));
    }

    [Fact]
    public async Task WatchLoop_DoesNotSignalAFirstCurrentThatMatchesTheSeededRevision()
    {
        var stream = new FakeWatchStream();
        stream.PushCurrent("A");

        Assert.Equal(0, await CountSignalsSeededAsync("A", stream));
    }

    [Fact]
    public async Task WatchLoop_DoesNotSignalTheFirstCurrentWithAnEmptySeed()
    {
        var stream = new FakeWatchStream();
        stream.PushCurrent("B");

        Assert.Equal(0, await CountSignalsSeededAsync("", stream));
    }

    [Fact]
    public async Task WaitForRestart_StopsItsWatchWhenItReturnsTheLock()
    {
        var signet = new FakeSignet();
        signet.Watch.Push(Changed);
        signet.Lock.Push(Acquired);
        using var cts = new CancellationTokenSource(TimeSpan.FromSeconds(10));

        await using var @lock = await Restart.WaitForRestartAsync(
            new Signet.V1.SecretsService.SecretsServiceClient(signet),
            "default", "example", TimeSpan.FromSeconds(30), TimeSpan.Zero, cts.Token);

        Assert.True(signet.WatchToken.IsCancellationRequested, "the bundle watch is still running");
        Assert.False(signet.LockToken.IsCancellationRequested, "the lock call was canceled with the watch");
        Assert.False(@lock.Lost.IsCompleted, "the lock is no longer held");
        Assert.False(cts.IsCancellationRequested, "the caller's token was canceled");
    }

    [Fact]
    public async Task WaitForRestart_StopsItsWatchWhenTheLockIsNotAcquired()
    {
        var signet = new FakeSignet();
        signet.Watch.Push(Changed);
        signet.Lock.End();
        using var cts = new CancellationTokenSource(TimeSpan.FromSeconds(10));

        await Assert.ThrowsAsync<LockAcquisitionException>(() => Restart.WaitForRestartAsync(
            new Signet.V1.SecretsService.SecretsServiceClient(signet),
            "default", "example", TimeSpan.FromSeconds(30), TimeSpan.Zero, cts.Token));

        Assert.True(signet.WatchToken.IsCancellationRequested, "the bundle watch is still running");
        Assert.False(cts.IsCancellationRequested, "the caller's token was canceled");
    }

    private static Signet.V1.WatchServiceBundleResponse Changed => new()
    {
        EventType = Signet.V1.WatchServiceBundleResponse.Types.EventType.Changed,
    };

    private static Signet.V1.AcquireRestartLockResponse Acquired => new()
    {
        MessageType = Signet.V1.AcquireRestartLockResponse.Types.MessageType.Acquired,
        Token = "token",
    };

    /// <summary>
    /// Stands in for signet under the generated client: one watch stream and one lock stream,
    /// recording the token each call was made with.
    /// </summary>
    private sealed class FakeSignet : CallInvoker
    {
        internal FakeResponseStream<Signet.V1.WatchServiceBundleResponse> Watch { get; } = new();

        internal FakeResponseStream<Signet.V1.AcquireRestartLockResponse> Lock { get; } = new();

        internal CancellationToken WatchToken { get; private set; }

        internal CancellationToken LockToken { get; private set; }

        public override AsyncServerStreamingCall<TResponse> AsyncServerStreamingCall<TRequest, TResponse>(
            Method<TRequest, TResponse> method, string? host, CallOptions options, TRequest request)
        {
            WatchToken = options.CancellationToken;
            return new AsyncServerStreamingCall<TResponse>(
                (IAsyncStreamReader<TResponse>)(object)Watch,
                Task.FromResult(new Metadata()), () => Status.DefaultSuccess, () => new Metadata(), () => { });
        }

        public override AsyncDuplexStreamingCall<TRequest, TResponse> AsyncDuplexStreamingCall<TRequest, TResponse>(
            Method<TRequest, TResponse> method, string? host, CallOptions options)
        {
            LockToken = options.CancellationToken;
            return new AsyncDuplexStreamingCall<TRequest, TResponse>(
                new FakeRequestStream<TRequest>(Lock.End),
                (IAsyncStreamReader<TResponse>)(object)Lock,
                Task.FromResult(new Metadata()), () => Status.DefaultSuccess, () => new Metadata(), () => { });
        }

        public override TResponse BlockingUnaryCall<TRequest, TResponse>(
            Method<TRequest, TResponse> method, string? host, CallOptions options, TRequest request) =>
            throw new NotSupportedException();

        public override AsyncUnaryCall<TResponse> AsyncUnaryCall<TRequest, TResponse>(
            Method<TRequest, TResponse> method, string? host, CallOptions options, TRequest request) =>
            throw new NotSupportedException();

        public override AsyncClientStreamingCall<TRequest, TResponse> AsyncClientStreamingCall<TRequest, TResponse>(
            Method<TRequest, TResponse> method, string? host, CallOptions options) =>
            throw new NotSupportedException();
    }

    /// <summary>Delivers what was pushed, then waits until it is ended or its reader gives up.</summary>
    private sealed class FakeResponseStream<T> : IAsyncStreamReader<T>
        where T : class
    {
        private readonly Channel<T> _responses = Channel.CreateUnbounded<T>();
        private T? _current;

        public T Current => _current!;

        internal void Push(T response) => _responses.Writer.TryWrite(response);

        internal void End() => _responses.Writer.TryComplete();

        public async Task<bool> MoveNext(CancellationToken cancellationToken)
        {
            if (!await _responses.Reader.WaitToReadAsync(cancellationToken).ConfigureAwait(false))
            {
                return false;
            }

            _current = await _responses.Reader.ReadAsync(cancellationToken).ConfigureAwait(false);
            return true;
        }
    }

    /// <summary>Accepts every request; <paramref name="onComplete"/> runs on the half-close.</summary>
    private sealed class FakeRequestStream<T>(Action onComplete) : IClientStreamWriter<T>
    {
        public WriteOptions? WriteOptions { get; set; }

        public Task WriteAsync(T message) => Task.CompletedTask;

        public Task WriteAsync(T message, CancellationToken cancellationToken) => Task.CompletedTask;

        public Task CompleteAsync()
        {
            onComplete();
            return Task.CompletedTask;
        }
    }

    /// <summary>A stream that delivers what <paramref name="script"/> pushes, then breaks.</summary>
    private static FakeWatchStream Dropped(Action<FakeWatchStream> script)
    {
        var stream = new FakeWatchStream();
        script(stream);
        stream.PushError(new StreamClosedException("dropped"));
        return stream;
    }

    /// <summary>
    /// Runs the watch loop over <paramref name="streams"/>, one per open, until the last, which
    /// stays open, is drained. Returns the number of signals written, uncoalesced.
    /// </summary>
    private static Task<int> CountSignalsAsync(params FakeWatchStream[] streams) =>
        CountSignalsSeededAsync("", streams);

    /// <summary>As <see cref="CountSignalsAsync"/>, with the watch started from <paramref name="revision"/>.</summary>
    private static async Task<int> CountSignalsSeededAsync(string revision, params FakeWatchStream[] streams)
    {
        var channel = Channel.CreateUnbounded<bool>();
        var opened = 0;

        using var cts = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var loop = Restart.WatchLoopAsync(
            channel.Writer,
            _ => Task.FromResult<IWatchStream>(streams[Math.Min(opened++, streams.Length - 1)]),
            cts.Token,
            revision);

        while (!streams[^1].Drained && !cts.IsCancellationRequested)
        {
            await Task.Delay(5);
        }

        Assert.True(streams[^1].Drained, "the watch loop never drained the last stream");
        cts.Cancel();
        await loop;

        var signals = 0;
        while (channel.Reader.TryRead(out _))
        {
            signals++;
        }

        return signals;
    }
}
