defmodule Signet.Restart.WatcherTest do
  use ExUnit.Case, async: true

  alias Signet.FakeRestartStreams, as: Fake
  alias Signet.Restart.Watcher
  alias Signet.V1.WatchServiceBundleRequest

  defp start(script) do
    channel = Fake.start([watch: script], self())
    test = self()
    sleep = fn ms -> send(test, {:slept, ms}) end
    {:ok, watcher} = Watcher.start_link(channel, "ns", "svc", streams: Fake, sleep: sleep)
    {channel, watcher}
  end

  defp slept do
    receive do
      {:slept, ms} -> [ms | slept()]
    after
      0 -> []
    end
  end

  # A stream that yields `items` and then stays open and silent.
  defp then_silent(items) do
    Stream.concat(items, Stream.repeatedly(fn -> Process.sleep(:infinity) end))
  end

  # A stream the test feeds one item at a time with `feed/2`; it reports the
  # reader process consuming it.
  defp feedable(test) do
    Stream.resource(
      fn -> send(test, {:reader, self()}) end,
      fn acc ->
        receive do
          {:item, item} -> {[item], acc}
        end
      end,
      fn _ -> :ok end
    )
  end

  defp feed(reader, item), do: send(reader, {:item, item})

  defp changed(revision \\ ""), do: {:ok, Fake.changed(revision)}
  defp current(revision), do: {:ok, Fake.current(revision)}

  # A watcher on its first of two streams the test feeds.
  defp start_two_streams do
    {_channel, watcher} = start([{:ok, feedable(self())}, {:ok, feedable(self())}])
    assert_receive {:reader, reader}
    {watcher, reader}
  end

  # A watcher started with the `:revision` option, on a stream the test feeds.
  defp start_seeded(revision) do
    channel = Fake.start([watch: [{:ok, feedable(self())}]], self())
    {:ok, watcher} = Watcher.start_link(channel, "ns", "svc", streams: Fake, revision: revision)
    assert_receive {:reader, reader}
    {watcher, reader}
  end

  # Ends the stream the reader is on and waits until it reads the next one.
  defp reopen(reader) do
    feed(reader, {:error, :dropped})
    assert_receive {:reader, ^reader}
  end

  test "watches the namespace and service it was started for" do
    {channel, _watcher} = start([])
    assert_receive {:watch, ^channel, %WatchServiceBundleRequest{namespace: "ns", service: "svc"}}
  end

  test "delivers one message per burst, and the next only once acknowledged" do
    {_channel, watcher} = start([{:ok, feedable(self())}])
    assert_receive {:reader, reader}

    for _ <- 1..3, do: feed(reader, changed())
    assert_receive {:bundle_changed, ^watcher}
    refute_receive {:bundle_changed, _}, 100

    feed(reader, changed())
    refute_receive {:bundle_changed, _}, 100

    :ok = Watcher.acknowledge(watcher)
    feed(reader, changed())
    assert_receive {:bundle_changed, ^watcher}
  end

  test "next_change receives and acknowledges, or times out" do
    {_channel, watcher} = start([{:ok, feedable(self())}])
    assert_receive {:reader, reader}

    assert Watcher.next_change(watcher, 50) == :timeout

    feed(reader, changed())
    assert Watcher.next_change(watcher) == :ok

    feed(reader, changed())
    assert Watcher.next_change(watcher, 1_000) == :ok
  end

  test "reopens after a failed open with backoff 1s then 2s" do
    {_channel, watcher} =
      start([{:error, :boom}, {:error, :boom}, {:ok, then_silent([changed()])}])

    assert_receive {:bundle_changed, ^watcher}
    assert slept() == [1_000, 2_000]
  end

  test "caps the backoff at 30s" do
    errors = List.duplicate({:error, :boom}, 7)
    {_channel, watcher} = start(errors ++ [{:ok, then_silent([changed()])}])
    assert_receive {:bundle_changed, ^watcher}
    assert slept() == [1_000, 2_000, 4_000, 8_000, 16_000, 30_000, 30_000]
  end

  test "resets the backoff after any event, as the Go client does" do
    {channel, watcher} =
      start([
        {:error, :boom},
        {:ok, [changed()]},
        {:error, :boom},
        {:ok, then_silent([changed()])}
      ])

    for _ <- 1..4, do: assert_receive({:watch, ^channel, _})
    assert_receive {:bundle_changed, ^watcher}
    assert slept() == [1_000, 1_000, 2_000]
  end

  test "treats a stream error like an end: sleeps and reopens" do
    {channel, _watcher} = start([{:ok, [{:error, :broken}]}, {:ok, then_silent([])}])
    assert_receive {:watch, ^channel, _}
    assert_receive {:watch, ^channel, _}
    assert slept() == [1_000]
  end

  test "reports a change made while the watch was closed" do
    {watcher, reader} = start_two_streams()
    feed(reader, current("r1"))
    reopen(reader)
    feed(reader, current("r2"))

    assert_receive {:bundle_changed, ^watcher}
    :ok = Watcher.acknowledge(watcher)
    refute_receive {:bundle_changed, _}, 100
  end

  test "does not report the first current revision" do
    {_watcher, reader} = start_two_streams()
    feed(reader, current("r1"))

    refute_receive {:bundle_changed, _}, 100
  end

  test "does not report a reopen with the same revision" do
    {_watcher, reader} = start_two_streams()
    feed(reader, current("r1"))
    reopen(reader)
    feed(reader, current("r1"))

    refute_receive {:bundle_changed, _}, 100
  end

  test "does not report again a revision a change already carried" do
    {watcher, reader} = start_two_streams()
    feed(reader, current("r1"))
    feed(reader, changed("r2"))
    assert_receive {:bundle_changed, ^watcher}
    :ok = Watcher.acknowledge(watcher)

    reopen(reader)
    feed(reader, current("r2"))

    refute_receive {:bundle_changed, _}, 100
  end

  test "keeps the last revision through a change without one" do
    {watcher, reader} = start_two_streams()
    feed(reader, current("r1"))
    feed(reader, changed())
    assert_receive {:bundle_changed, ^watcher}
    :ok = Watcher.acknowledge(watcher)

    reopen(reader)
    feed(reader, current("r2"))

    assert_receive {:bundle_changed, ^watcher}
  end

  test "keeps the revision across a failed open, and the current event resets the backoff" do
    {_channel, watcher} =
      start([
        {:error, :boom},
        {:ok, [current("r1")]},
        {:error, :boom},
        {:ok, then_silent([current("r2")])}
      ])

    assert_receive {:bundle_changed, ^watcher}
    assert slept() == [1_000, 1_000, 2_000]
  end

  test "a seeded revision makes a first current of another revision a change" do
    {watcher, reader} = start_seeded("r1")
    feed(reader, current("r2"))

    assert_receive {:bundle_changed, ^watcher}
    :ok = Watcher.acknowledge(watcher)
    refute_receive {:bundle_changed, _}, 100
  end

  test "a seeded revision makes a first current of the same revision nothing" do
    {_watcher, reader} = start_seeded("r1")
    feed(reader, current("r1"))

    refute_receive {:bundle_changed, _}, 100
  end

  test "an empty or nil seeded revision behaves as none" do
    for revision <- ["", nil] do
      {_watcher, reader} = start_seeded(revision)
      feed(reader, current("r1"))

      refute_receive {:bundle_changed, _}, 100
    end
  end

  test "stop ends the watcher and its reader" do
    {_channel, watcher} = start([{:ok, feedable(self())}])
    assert_receive {:reader, reader}
    ref = Process.monitor(reader)

    :ok = Watcher.stop(watcher)

    assert_receive {:DOWN, ^ref, :process, ^reader, :shutdown}
    refute Process.alive?(watcher)
  end
end
