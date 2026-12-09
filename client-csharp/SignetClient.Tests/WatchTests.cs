using System.Threading.Channels;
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
