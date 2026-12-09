defmodule Signet.Workload.Connection do
  @moduledoc """
  The gRPC client adapter under a workload channel, so that the channel the
  caller holds follows the SVID's rotation.

  Each call and stream is sent on the connection `Signet.Workload.Rotation`
  holds for the current SVID, through `GRPC.Client.Adapters.Gun`, and stays on
  that connection until it ends. A call that cannot be sent, or whose
  connection is lost or closed, fails with `UNAVAILABLE`.
  """

  @behaviour GRPC.Client.Adapter

  alias GRPC.Client.Adapters.Gun
  alias Signet.Workload.Rotation

  @transport_statuses [GRPC.Status.internal(), GRPC.Status.unknown()]
  # How Gun names a stream whose connection went away, rather than a stream the
  # server reset.
  @lost_stream ["{:closed", ":closed", "{:badstate", ":closing"]

  @impl true
  def connect(channel, opts) do
    case Rotation.start(channel, opts) do
      {:ok, rotation} -> {:ok, %{channel | adapter_payload: %{conn_pid: rotation}}}
      {:error, reason} -> {:error, reason}
    end
  end

  @impl true
  def disconnect(%{adapter_payload: %{conn_pid: rotation}} = channel) when is_pid(rotation) do
    :ok = Rotation.stop(rotation)
    {:ok, %{channel | adapter_payload: %{conn_pid: nil}}}
  end

  def disconnect(channel), do: {:ok, channel}

  @impl true
  def send_request(stream, message, opts), do: open(stream, &Gun.send_request(&1, message, opts))

  @impl true
  def send_headers(stream, opts), do: open(stream, &Gun.send_headers(&1, opts))

  # Raises on a stream that can carry nothing, as the Gun adapter does.
  @impl true
  def send_data(%{payload: %{refused: error}}, _message, _opts), do: raise(error)

  def send_data(%{payload: %{route: route}} = stream, message, opts) do
    if past?(route) do
      expire(stream.channel)
      raise unavailable("the SVID of the stream's connection has expired")
    end

    carried(stream, &Gun.send_data(&1, message, opts))
  catch
    :exit, _reason -> raise unavailable("the stream's connection is closed")
  end

  # Ending or cancelling a stream whose connection is gone has nothing to do.
  @impl true
  def end_stream(%{payload: %{refused: _}} = stream), do: stream

  def end_stream(stream) do
    carried(stream, &Gun.end_stream/1)
  catch
    :exit, _reason -> stream
  end

  @impl true
  def cancel(%{payload: %{refused: _}}), do: :ok

  def cancel(%{payload: %{route: route}} = stream) do
    Gun.cancel(%{stream | channel: route.channel})
  catch
    :exit, _reason -> :ok
  end

  @impl true
  def receive_data(%{payload: %{refused: error}}, _opts), do: {:error, error}

  def receive_data(%{payload: %{route: route}, server_stream: server_stream} = stream, opts) do
    case Gun.receive_data(%{stream | channel: route.channel}, opts) do
      {:ok, responses} when server_stream ->
        {:ok, Stream.map(responses, &translate(&1, route))}

      {:ok, responses, headers} when server_stream ->
        {:ok, Stream.map(responses, &translate(&1, route)), headers}

      result ->
        translate(result, route)
    end
  end

  # Opens a call on the current connection and pins the stream to it.
  defp open(stream, send) do
    case route(stream.channel) do
      {:ok, route} ->
        stream = put(stream, :route, route)

        try do
          carried(stream, send)
        catch
          :exit, _reason ->
            put(stream, :refused, unavailable("the connection closed as the call was sent"))
        end

      {:error, reason} ->
        put(stream, :refused, unavailable(reason))
    end
  end

  # Runs a Gun adapter function on the stream as its connection's channel has it.
  defp carried(%{channel: channel, payload: %{route: route}} = stream, fun) do
    %{fun.(%{stream | channel: route.channel}) | channel: channel}
  end

  defp put(stream, key, value),
    do: %{stream | payload: Map.put(stream.payload || %{}, key, value)}

  defp route(%{adapter_payload: %{conn_pid: rotation}}) when is_pid(rotation),
    do: Rotation.route(rotation)

  defp route(_channel), do: {:error, "the workload channel is closed"}

  defp expire(%{adapter_payload: %{conn_pid: rotation}}) when is_pid(rotation),
    do: Rotation.expire(rotation)

  defp expire(_channel), do: :ok

  defp past?(route), do: DateTime.compare(DateTime.utc_now(), route.deadline) != :lt

  defp translate({:error, %GRPC.RPCError{} = error}, route) do
    if lost?(error, route),
      do: {:error, unavailable("connection lost: #{error.message}")},
      else: {:error, error}
  end

  defp translate(result, _route), do: result

  # Gun reports a lost connection as INTERNAL or UNKNOWN with these messages.
  defp lost?(%{status: status, message: ":connection_error: " <> _}, _route)
       when status in @transport_statuses,
       do: true

  defp lost?(%{status: status, message: ":stream_error: " <> reason}, route)
       when status in @transport_statuses,
       do: String.starts_with?(reason, @lost_stream) or past?(route)

  defp lost?(_error, _route), do: false

  defp unavailable(message), do: GRPC.RPCError.exception(GRPC.Status.unavailable(), message)
end
