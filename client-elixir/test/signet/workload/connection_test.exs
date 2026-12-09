defmodule Signet.Workload.ConnectionTest do
  use ExUnit.Case, async: true

  alias Signet.FakeSignetServer, as: Server
  alias Signet.FakeWorkloadAPI, as: Fake
  alias Signet.Spiffe.X509Source
  alias Signet.TestCerts
  alias Signet.V1.{GetSecretRequest, GetSecretResponse}
  alias Signet.V1.SecretsService.Stub
  alias Signet.Workload

  @moduletag :capture_log

  @client_id "spiffe://example.org/ns/default/sa/app"

  setup do
    ca = TestCerts.ca()
    server = start_supervised!({Server, {ca, self()}})
    {:ok, ca: ca, address: Server.address(server)}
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

  defp get_secret(channel) do
    request = %GetSecretRequest{namespace: "default", service: "app", name: "api-key"}
    Stub.get_secret(channel, request, timeout: 2_000)
  end

  # I-0046, as the client stands: the test that fixes it turns the assertion on
  # the channel round.
  test "a channel stops serving at its SVID's expiry, though the source holds the next",
       %{ca: ca, address: address} do
    first = svid(ca, 4)
    second = svid(ca, 120)
    {channel, source, workload} = connect(address, first)
    assert {:ok, %GetSecretResponse{value: "s3cret"}} = get_secret(channel)

    send(workload, {:rotate, Fake.response(@client_id, second)})
    expired = first.cert
    assert_receive {:signet_expired, ^expired}, 10_000
    assert X509Source.current(source).cert_chain == [second.cert]

    assert {:error, %GRPC.RPCError{}} = get_secret(channel)
    # gun reconnects by itself, with the expired SVID it was opened with.
    assert_receive {:signet_refused, {:tls_alert, {:certificate_expired, _}}}, 10_000
    renewed = second.cert
    refute_received {:signet_connected, ^renewed}

    {fresh, fresh_source, _} = connect(address, second)
    assert {:ok, %GetSecretResponse{value: "s3cret"}} = get_secret(fresh)
    assert_receive {:signet_connected, ^renewed}

    :ok = Workload.disconnect(fresh, fresh_source)
    :ok = Workload.disconnect(channel, source)
  end
end
