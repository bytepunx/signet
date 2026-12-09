defmodule Signet.Spiffe.X509SourceTest do
  use ExUnit.Case, async: true

  alias Signet.FakeWorkloadAPI, as: Fake
  alias Signet.Spiffe.{X509Context, X509Source}
  alias Signet.TestCerts
  alias Spiffe.Workload.{X509SVID, X509SVIDResponse}

  defp response(id) do
    %{cert: cert, key: key, cacerts: [root]} =
      TestCerts.chain([{:uniformResourceIdentifier, String.to_charlist(id)}])

    %X509SVIDResponse{
      svids: [
        %X509SVID{
          spiffe_id: id,
          x509_svid: cert,
          x509_svid_key: TestCerts.pkcs8(key),
          bundle: root
        }
      ]
    }
  end

  defp start(script) do
    socket = "unix:///tmp/#{System.unique_integer([:positive])}.sock"
    :ok = Fake.start(socket, script, self())
    test = self()
    sleep = fn ms -> send(test, {:slept, ms}) end
    {socket, X509Source.start_link(socket_path: socket, api: Fake, sleep: sleep)}
  end

  defp slept do
    receive do
      {:slept, ms} -> [ms | slept()]
    after
      0 -> []
    end
  end

  test "holds the first identity without sleeping when it is issued at once" do
    {socket, {:ok, source}} = start([{:ok, [{:ok, response("spiffe://example.org/a")}]}])
    assert %X509Context{spiffe_id: "spiffe://example.org/a"} = X509Source.current(source)
    assert_received {:fetch, ^socket}
    assert slept() == []
    X509Source.stop(source)
  end

  test "retries only no-identity-issued, on the 1s 2s 4s 8s schedule" do
    denied = {:ok, [{:error, Fake.no_identity_issued()}]}

    {_socket, {:ok, source}} =
      start([denied, denied, denied, {:ok, [{:ok, response("spiffe://example.org/b")}]}])

    assert %X509Context{spiffe_id: "spiffe://example.org/b"} = X509Source.current(source)
    assert slept() == [1_000, 2_000, 4_000]
    X509Source.stop(source)
  end

  test "gives up after five attempts naming the last failure" do
    denied = {:ok, [{:error, Fake.no_identity_issued()}]}
    {_socket, result} = start(List.duplicate(denied, 5))
    assert {:error, reason} = result
    assert reason =~ "no identity issued after 5 attempts"
    assert slept() == [1_000, 2_000, 4_000, 8_000]
  end

  test "returns any other failure immediately, unretried" do
    unavailable = GRPC.RPCError.exception(GRPC.Status.unavailable(), "socket missing")

    {_socket, result} =
      start([{:error, unavailable}, {:ok, [{:ok, response("spiffe://example.org/c")}]}])

    assert {:error, ^unavailable} = result
    assert slept() == []
  end

  @app_id "spiffe://example.org/app"

  # A response whose SVID expires `seconds` from now.
  defp expiring(seconds) do
    names = [{:uniformResourceIdentifier, String.to_charlist(@app_id)}]
    Fake.response(@app_id, TestCerts.issue(TestCerts.ca(), names, expires_in: seconds))
  end

  # A source holding `first`, and the process that pushes later responses.
  defp start_rotating(first) do
    {_socket, {:ok, source}} = start([{:ok, Fake.rotating(first, self())}])
    assert_receive {:workload_stream, workload}
    {source, workload}
  end

  test "offers no identity once it has expired" do
    {source, _workload} = start_rotating(expiring(2))
    assert %X509Context{} = X509Source.current(source)
    assert eventually(fn -> X509Source.current(source) == nil end, 400)
    X509Source.stop(source)
  end

  test "fails to start on a first identity that has expired" do
    {_socket, result} = start([{:ok, [{:ok, expiring(-1)}]}])
    assert {:error, reason} = result
    assert reason =~ "the SVID of #{@app_id} expired at "
  end

  @tag :capture_log
  test "refuses an expired update and tells subscribers of the next identity only" do
    {source, workload} = start_rotating(expiring(60))
    :ok = X509Source.subscribe(source)
    :ok = X509Source.subscribe(source)
    held = X509Source.current(source)

    send(workload, {:rotate, expiring(-1)})
    Process.sleep(50)
    assert X509Source.current(source) == held
    refute_received {:x509_context, _, _}

    send(workload, {:rotate, expiring(120)})
    assert_receive {:x509_context, ^source, context}
    assert context == X509Source.current(source)
    assert context.cert_chain != held.cert_chain
    refute_received {:x509_context, _, _}
    X509Source.stop(source)
  end

  test "connect opens no connection when the only SVID has expired" do
    server = start_supervised!({Signet.FakeSignetServer, {TestCerts.ca(), self()}})
    socket = "unix:///tmp/#{System.unique_integer([:positive])}.sock"
    :ok = Fake.start(socket, [{:ok, [{:ok, expiring(-1)}]}], self())
    address = Signet.FakeSignetServer.address(server)

    assert {:error, reason} =
             Signet.Workload.connect(address, socket, "example.org", api: Fake)

    assert reason =~ "expired at "
    refute_receive {:signet_connected, _}, 200
    refute_received {:signet_refused, _}
  end

  test "follows rotations delivered on the stream" do
    first = response("spiffe://example.org/v1")
    second = response("spiffe://example.org/v2")
    {_socket, {:ok, source}} = start([{:ok, [{:ok, first}, {:ok, second}]}, {:ok, []}])

    assert eventually(fn -> X509Source.current(source).spiffe_id == "spiffe://example.org/v2" end)
    X509Source.stop(source)
  end

  defp eventually(check, tries \\ 50) do
    cond do
      check.() -> true
      tries == 0 -> false
      true -> Process.sleep(10) && eventually(check, tries - 1)
    end
  end
end
