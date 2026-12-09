defmodule Signet.Workload.ConnectionTest do
  use ExUnit.Case, async: true

  alias Signet.FakeSignetServer, as: Server
  alias Signet.FakeWorkloadAPI, as: Fake
  alias Signet.Restart
  alias Signet.Spiffe.X509Source
  alias Signet.TestCerts
  alias Signet.V1.{GetSecretRequest, GetSecretResponse, WatchServiceBundleRequest}
  alias Signet.V1.SecretsService.Stub
  alias Signet.Workload

  @moduletag :capture_log

  @client_id "spiffe://example.org/ns/default/sa/app"
  # A short-lived SVID: its life must outlast a connect on a loaded host. The
  # client closes its connection a second ahead of the expiry, so a test has 11 s
  # from issuing the SVID to the close.
  @short 12

  setup do
    ca = TestCerts.ca()
    server = start_supervised!({Server, {ca, self()}})
    {:ok, ca: ca, server: server, address: Server.address(server)}
  end

  # An SVID of the workload that expires `seconds` from now.
  defp svid(ca, seconds) do
    names = [{:uniformResourceIdentifier, String.to_charlist(@client_id)}]
    TestCerts.issue(ca, names, expires_in: seconds)
  end

  # A channel whose source holds `first`, and the process that rotates it.
  defp connect(address, first) do
    socket = "unix:///tmp/#{System.unique_integer([:positive])}.sock"
    stream = Fake.rotating(Fake.response(@client_id, first), self())
    :ok = Fake.start(socket, [{:ok, stream}], self())
    {:ok, channel, source} = Workload.connect(address, socket, "example.org", api: Fake)
    assert_receive {:workload_stream, workload}
    {channel, source, workload}
  end

  defp rotate(workload, svid), do: send(workload, {:rotate, Fake.response(@client_id, svid)})

  defp get_secret(channel) do
    request = %GetSecretRequest{namespace: "default", service: "app", name: "api-key"}
    Stub.get_secret(channel, request)
  end

  # Calls until one is served on a connection presenting `cert`: the channel
  # takes a new SVID once its connection is up, not as the source receives it.
  defp served_with(channel, cert, attempts \\ 200) do
    assert {:ok, %GetSecretResponse{value: "s3cret"}} = get_secret(channel)

    receive do
      {:signet_call, "GetSecret", ^cert} ->
        :ok

      {:signet_call, "GetSecret", _other} when attempts > 0 ->
        Process.sleep(25)
        served_with(channel, cert, attempts - 1)
    end
  end

  # Calls, each served with `cert`, until one of them dials again. A call made
  # while the failing dial is still under way starts none.
  defp assert_dialed_again(channel, cert, attempts \\ 100) do
    served_with(channel, cert)

    receive do
      {:signet_refused, _} -> :ok
    after
      100 ->
        assert attempts > 0, "no call dialed again"
        assert_dialed_again(channel, cert, attempts - 1)
    end
  end

  # Until grpc's restarted connection process has handed the channel a new one.
  defp assert_restarted(channel, before, attempts \\ 400) do
    case GRPC.Client.Connection.pick_channel(channel) do
      {:ok, %{adapter_payload: %{conn_pid: rotation}}} when rotation != before ->
        :ok

      _ ->
        assert attempts > 0, "the channel was not connected again"
        Process.sleep(25)
        assert_restarted(channel, before, attempts - 1)
    end
  end

  defp sleep_past(%{cert: cert}) do
    left = DateTime.diff(TestCerts.not_after(cert), DateTime.utc_now(), :millisecond)
    Process.sleep(max(left, 0) + 100)
  end

  defp assert_unavailable(result) do
    assert {:error, %GRPC.RPCError{status: status}} = result
    assert status == GRPC.Status.unavailable()
  end

  # A server that never closes a connection for its own certificate's expiry, in
  # `ca`'s trust domain, and a channel to it with an SVID that outlasts the test.
  defp connect_server(ca, server_opts) do
    server = start_supervised!({Server, {ca, self(), server_opts}}, id: :expiring)
    svid = svid(ca, 120)
    {channel, source, _workload} = connect(Server.address(server), svid)
    {server, channel, source, svid}
  end

  # A bundle watch, read in a task that returns what it was given.
  defp watch(channel) do
    test = self()

    Task.async(fn ->
      request = %WatchServiceBundleRequest{namespace: "default", service: "app"}
      {:ok, responses} = Stub.watch_service_bundle(channel, request)

      Enum.map(responses, fn response ->
        with {:ok, _changed} <- response, do: send(test, :watched)
        response
      end)
    end)
  end

  # Holds a watch across the expiry of the server's certificate, or of its trust
  # anchor, with the SVID valid throughout: the watch ends UNAVAILABLE after the
  # one change it was given, and no later change reaches it.
  defp assert_watch_ends(server, channel, svid) do
    served_with(channel, svid.cert)
    task = watch(channel)
    assert_receive {:signet_watching, _}
    Server.change_bundle(server)
    assert_receive :watched

    assert [{:ok, _changed}, error] = Task.await(task, 10_000)
    assert_unavailable(error)
    Server.change_bundle(server)
    refute_receive :watched, 300
  end

  test "a watch held across the server certificate's expiry ends UNAVAILABLE and a later call reaches a new certificate",
       %{ca: ca} do
    {server, channel, source, svid} = connect_server(ca, expires_in: 4)
    expiring = Server.certificate(server)

    assert_watch_ends(server, channel, svid)
    # Ended ahead of the expiry, with the SVID's own connection still valid.
    assert DateTime.compare(DateTime.utc_now(), TestCerts.not_after(expiring)) == :lt

    # The certificate has expired, which TLS finds once the second after its
    # notAfter begins: the new handshake fails and no call crosses.
    sleep_past(%{cert: expiring})
    Process.sleep(1_000)
    assert_unavailable(get_secret(channel))
    assert_receive {:signet_refused, _}
    refute_received {:signet_call, "GetSecret", _}

    :ok = Server.renew(server)
    served_with(channel, svid.cert)
    :ok = Workload.disconnect(channel, source)
  end

  test "a watch held across the expiry of the server's trust anchor ends UNAVAILABLE",
       _context do
    ca = TestCerts.ca(expires_in: 4)
    {server, channel, source, svid} = connect_server(ca, [])

    assert_watch_ends(server, channel, svid)

    # A connection made now would end at once: none is made, and no call crosses.
    sleep_past(ca)
    assert_unavailable(get_secret(channel))
    refute_received {:signet_call, "GetSecret", _}
    :ok = Workload.disconnect(channel, source)
  end

  test "a channel serves past its first SVID's expiry, with the next one",
       %{ca: ca, address: address} do
    first = svid(ca, @short)
    second = svid(ca, 120)
    {channel, source, workload} = connect(address, first)
    served_with(channel, first.cert)

    rotate(workload, second)
    served_with(channel, second.cert)
    sleep_past(first)

    assert X509Source.current(source).cert_chain == [second.cert]
    served_with(channel, second.cert)
    # Nothing tried the expired SVID again.
    refute_received {:signet_refused, _}
    :ok = Workload.disconnect(channel, source)
  end

  test "a connection is closed ahead of its SVID's expiry", %{ca: ca, address: address} do
    first = svid(ca, @short)
    {channel, source, _workload} = connect(address, first)

    cert = first.cert
    assert_receive {:signet_closed, ^cert}, 25_000
    refute_received {:signet_expired, ^cert}
    :ok = Workload.disconnect(channel, source)
  end

  test "a bundle watch is opened again after the expiry and reports a later change",
       %{ca: ca, server: server, address: address} do
    first = svid(ca, @short)
    second = svid(ca, 120)
    {channel, source, workload} = connect(address, first)
    {:ok, watcher} = Restart.watch_bundle(channel, "default", "app")
    old = first.cert
    assert_receive {:signet_watching, ^old}

    rotate(workload, second)
    new = second.cert
    assert_receive {:signet_watching, ^new}, 25_000
    Server.change_bundle(server)

    assert :ok = Restart.next_change(watcher, 5_000)
    GenServer.stop(watcher)
    :ok = Workload.disconnect(channel, source)
  end

  test "a restart lock is lost at the expiry and can be taken again on the channel",
       %{ca: ca, address: address} do
    first = svid(ca, @short)
    second = svid(ca, 120)
    {channel, source, workload} = connect(address, first)
    {:ok, lock} = Restart.acquire_lock(channel, "default", "app", 60_000)
    rotate(workload, second)

    assert_receive {:lock_lost, ^lock, %GRPC.RPCError{status: status}}, 25_000
    assert status == GRPC.Status.unavailable()

    assert {:ok, again} = Restart.acquire_lock(channel, "default", "app", 60_000)
    new = second.cert
    assert_receive {:signet_call, "AcquireRestartLock", ^new}
    :ok = Restart.release(again)
    assert_receive {:signet_released, ^new}
    :ok = Workload.disconnect(channel, source)
  end

  test "a stream whose connection the server drops ends UNAVAILABLE, and the next call reconnects",
       %{ca: ca, server: server, address: address} do
    first = svid(ca, 120)
    {channel, source, _workload} = connect(address, first)
    test = self()

    task =
      Task.async(fn ->
        request = %WatchServiceBundleRequest{namespace: "default", service: "app"}
        {:ok, responses} = Stub.watch_service_bundle(channel, request)

        Enum.map(responses, fn response ->
          send(test, :watched)
          response
        end)
      end)

    assert_receive {:signet_watching, _}
    Server.change_bundle(server)
    assert_receive :watched
    Server.drop(server)

    assert [{:ok, _changed}, error] = Task.await(task, 10_000)
    assert_unavailable(error)
    served_with(channel, first.cert)
    :ok = Workload.disconnect(channel, source)
  end

  test "with the Workload API silent past the expiry, calls fail and nothing is dialed",
       %{ca: ca, address: address} do
    first = svid(ca, @short)
    {channel, source, workload} = connect(address, first)
    served_with(channel, first.cert)
    assert_receive {:signet_connected, _}
    sleep_past(first)

    assert_unavailable(get_secret(channel))
    assert_unavailable(Restart.acquire_lock(channel, "default", "app", 60_000))
    refute_receive {:signet_connected, _}, 500
    refute_received {:signet_refused, _}

    second = svid(ca, 120)
    rotate(workload, second)
    new = second.cert
    assert_receive {:signet_connected, ^new}
    served_with(channel, new)
    :ok = Workload.disconnect(channel, source)
  end

  test "a failed connection for a new SVID keeps the old one and a later call tries again",
       %{ca: ca, address: address} do
    first = svid(ca, 120)
    {channel, source, workload} = connect(address, first)
    served_with(channel, first.cert)

    # A bundle that does not hold the server's root: the handshake fails.
    rotate(workload, %{svid(ca, 121) | cacerts: [TestCerts.ca().cert]})
    assert_receive {:signet_refused, _}

    assert_dialed_again(channel, first.cert)
    :ok = Workload.disconnect(channel, source)
  end

  test "disconnect closes the connection of every SVID", %{ca: ca, address: address} do
    first = svid(ca, 120)
    second = svid(ca, 121)
    {channel, source, workload} = connect(address, first)
    rotate(workload, second)
    served_with(channel, second.cert)

    :ok = Workload.disconnect(channel, source)

    {old, new} = {first.cert, second.cert}
    assert_receive {:signet_closed, ^old}
    assert_receive {:signet_closed, ^new}
    assert_unavailable(get_secret(channel))
  end

  test "a source that stops closes the connections and refuses calls",
       %{ca: ca, address: address} do
    first = svid(ca, 120)
    {channel, source, _workload} = connect(address, first)

    X509Source.stop(source)

    cert = first.cert
    assert_receive {:signet_closed, ^cert}
    assert_unavailable(get_secret(channel))
    GRPC.Stub.disconnect(channel)
  end

  test "nothing outlives the gRPC connection process of the channel",
       %{ca: ca, address: address} do
    first = svid(ca, 120)
    {channel, source, _workload} = connect(address, first)

    {:ok, %{adapter_payload: %{conn_pid: rotation}}} =
      GRPC.Client.Connection.pick_channel(channel)

    monitor = Process.monitor(rotation)

    [{connection, _}] =
      Registry.lookup(GRPC.Client.Registry, {GRPC.Client.Connection, channel.ref})

    Process.exit(connection, :kill)

    cert = first.cert
    assert_receive {:signet_connected, ^cert}
    assert_receive {:DOWN, ^monitor, :process, ^rotation, _}
    assert_receive {:signet_closed, ^cert}

    # grpc restarts the process, which connects anew: the channel serves again.
    assert_restarted(channel, rotation)
    served_with(channel, cert)
    :ok = Workload.disconnect(channel, source)
  end
end
