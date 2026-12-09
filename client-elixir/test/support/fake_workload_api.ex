defmodule Signet.FakeWorkloadAPI do
  @moduledoc """
  A `Signet.Spiffe.WorkloadAPI` whose answers a test scripts in advance, one
  per `fetch_x509_svid/1` call, and that reports each call to the test.

  The script is a list of `{:ok, stream}` or `{:error, reason}` values held in
  an Agent registered under the socket path, so the test and the source's
  reader process share it.
  """

  @behaviour Signet.Spiffe.WorkloadAPI

  def start(socket_path, script, test_pid) do
    {:ok, _} =
      Agent.start_link(fn -> %{script: script, test: test_pid} end, name: name(socket_path))

    :ok
  end

  @impl true
  def fetch_x509_svid(socket_path) do
    Agent.get_and_update(name(socket_path), fn
      %{script: [answer | rest], test: test} = state ->
        send(test, {:fetch, socket_path})
        {answer, %{state | script: rest}}

      # Script exhausted: the stream stays open and silent, as a real agent's
      # does between rotations.
      %{test: test} = state ->
        send(test, {:fetch, socket_path})
        {{:ok, Stream.repeatedly(fn -> Process.sleep(:infinity) end)}, state}
    end)
  end

  @doc """
  A stream that yields `first`, reports the process reading it to `test` as
  `{:workload_stream, pid}`, and then yields each response sent to that process
  as `{:rotate, response}`, so a test chooses when the SVID rotates.
  """
  def rotating(first, test) do
    Stream.resource(
      fn ->
        send(test, {:workload_stream, self()})
        first
      end,
      fn
        nil -> receive do: ({:rotate, response} -> {[{:ok, response}], nil})
        response -> {[{:ok, response}], nil}
      end,
      fn _ -> :ok end
    )
  end

  @doc "The response carrying `svid`, from `Signet.TestCerts.issue/3`, as `spiffe_id`."
  def response(spiffe_id, %{cert: cert, key: key, cacerts: [root]}) do
    %Spiffe.Workload.X509SVIDResponse{
      svids: [
        %Spiffe.Workload.X509SVID{
          spiffe_id: spiffe_id,
          x509_svid: cert,
          x509_svid_key: Signet.TestCerts.pkcs8(key),
          bundle: root
        }
      ]
    }
  end

  def no_identity_issued do
    GRPC.RPCError.exception(GRPC.Status.permission_denied(), "no identity issued")
  end

  defp name(socket_path), do: {:global, {__MODULE__, socket_path}}
end
