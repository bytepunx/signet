defmodule Signet.FakeSignetServer do
  @moduledoc """
  A stand-in for signet's workload listener on loopback: gRPC over HTTP/2 over
  mutual TLS, closing each connection when the client certificate on it expires,
  as signet does (ADR-0004). A handshake with an expired certificate is refused.
  Its own certificate may expire (`:expires_in`) and be replaced (`renew/2`), and
  it never closes a connection for that: a client that carries on past the
  expiry is the client's fault.
  It speaks just enough HTTP/2, framed with cowlib, to serve `GetSecret`,
  `WatchServiceBundle`, and `AcquireRestartLock`, which it grants at once.

  The test process is told what happens, with the client certificate's DER:

    * `{:signet_connected, cert}` - a handshake completed
    * `{:signet_refused, reason}` - a handshake failed
    * `{:signet_expired, cert}` - the server closed a connection at expiry
    * `{:signet_closed, cert}` - the client closed a connection
    * `{:signet_call, method, cert}` - a call or stream arrived
    * `{:signet_watching, cert}` - a bundle watch is registered
    * `{:signet_released, cert}` - a lock stream was closed by the client
  """

  use GenServer

  alias Signet.TestCerts

  alias Signet.V1.{
    AcquireRestartLockRequest,
    AcquireRestartLockResponse,
    GetSecretResponse,
    WatchServiceBundleResponse
  }

  @server_id ~c"spiffe://example.org/ns/default/sa/signet"
  @preface "PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n"
  @response_headers [{":status", "200"}, {"content-type", "application/grpc+proto"}]

  @doc """
  Starts a server whose certificate `ca` signs and that trusts only `ca`'s
  clients, reporting to `test`. With `:expires_in`, the certificate's validity
  ends that many seconds from now. Start it with `start_supervised!/1`.
  """
  def start_link({ca, test}), do: start_link({ca, test, []})
  def start_link({ca, test, opts}), do: GenServer.start_link(__MODULE__, {ca, test, opts})

  @doc "The DER of the certificate presented now."
  def certificate(server), do: GenServer.call(server, :identity).cert

  @doc """
  Presents a new certificate, valid for `:expires_in` seconds if given, on every
  handshake from now on.
  """
  def renew(server, opts \\ []), do: GenServer.call(server, {:renew, opts})

  @doc "The address to connect to."
  def address(server), do: GenServer.call(server, :address)

  @doc "Sends a bundle change on every open watch."
  def change_bundle(server), do: GenServer.cast(server, :change_bundle)

  @doc "Closes every open connection, as a restart of signet would."
  def drop(server), do: GenServer.cast(server, :drop)

  @impl true
  def init({ca, test, opts}) do
    identity = issue(ca, opts)

    {:ok, listener} =
      :ssl.listen(0,
        cert: identity.cert,
        key: identity.key,
        cacerts: [ca.cert],
        verify: :verify_peer,
        fail_if_no_peer_cert: true,
        alpn_preferred_protocols: ["h2"],
        ip: {127, 0, 0, 1},
        mode: :binary,
        active: false
      )

    {:ok, {_ip, port}} = :ssl.sockname(listener)
    server = self()
    spawn_link(fn -> accept(listener, server, test) end)
    {:ok, %{address: "127.0.0.1:#{port}", ca: ca, identity: identity, connections: [], watchers: []}}
  end

  defp issue(ca, opts),
    do: TestCerts.issue(ca, [{:uniformResourceIdentifier, @server_id}], opts)

  @impl true
  def handle_call(:address, _from, state), do: {:reply, state.address, state}
  def handle_call(:identity, _from, state), do: {:reply, state.identity, state}

  def handle_call({:renew, opts}, _from, state),
    do: {:reply, :ok, %{state | identity: issue(state.ca, opts)}}

  @impl true
  def handle_cast({:serving, connection}, state),
    do: {:noreply, %{state | connections: [connection | state.connections]}}

  def handle_cast({:watching, connection}, state),
    do: {:noreply, %{state | watchers: Enum.uniq([connection | state.watchers])}}

  def handle_cast(:drop, state) do
    Enum.each(state.connections, &send(&1, :drop))
    {:noreply, %{state | connections: [], watchers: []}}
  end

  def handle_cast(:change_bundle, state) do
    Enum.each(state.watchers, &send(&1, :change_bundle))
    {:noreply, state}
  end

  defp accept(listener, server, test) do
    with {:ok, transport} <- :ssl.transport_accept(listener) do
      connection =
        spawn_link(fn ->
          receive do: (:go -> handshake(transport, server, test))
        end)

      :ok = :ssl.controlling_process(transport, connection)
      send(connection, :go)
      accept(listener, server, test)
    end
  end

  defp handshake(transport, server, test) do
    # The certificate current when the connection arrives, not when listening began.
    identity = GenServer.call(server, :identity)

    case :ssl.handshake(transport, [cert: identity.cert, key: identity.key], 5_000) do
      {:ok, socket} -> serve(socket, server, test)
      {:error, reason} -> send(test, {:signet_refused, reason})
    end
  end

  defp serve(socket, server, test) do
    {:ok, cert} = :ssl.peercert(socket)
    GenServer.cast(server, {:serving, self()})
    send(test, {:signet_connected, cert})
    left = DateTime.diff(TestCerts.not_after(cert), DateTime.utc_now(), :millisecond)
    Process.send_after(self(), :expired, max(left, 0))
    _ = :ssl.send(socket, :cow_http2.settings(%{}))
    :ok = :ssl.setopts(socket, active: true)

    loop(%{
      socket: socket,
      cert: cert,
      server: server,
      test: test,
      buffer: <<>>,
      preface: false,
      decode: :cow_hpack.init(),
      encode: :cow_hpack.init(),
      streams: %{}
    })
  end

  defp loop(%{socket: socket} = state) do
    receive do
      {:ssl, ^socket, data} ->
        loop(read(%{state | buffer: state.buffer <> data}))

      {:ssl_closed, ^socket} ->
        send(state.test, {:signet_closed, state.cert})

      {:ssl_error, ^socket, _reason} ->
        send(state.test, {:signet_closed, state.cert})

      :drop ->
        :ssl.close(socket)

      :expired ->
        _ = :ssl.close(socket)
        send(state.test, {:signet_expired, state.cert})

      :change_bundle ->
        loop(notify_watches(state))
    end
  end

  defp read(%{preface: false, buffer: <<@preface, rest::binary>>} = state),
    do: read(%{state | preface: true, buffer: rest})

  defp read(%{preface: false} = state), do: state

  defp read(state) do
    case :cow_http2.parse(state.buffer) do
      {:ok, frame, rest} -> read(frame(frame, %{state | buffer: rest}))
      :more -> state
    end
  end

  defp frame({:settings, _}, state), do: write(state, :cow_http2.settings_ack())
  defp frame({:ping, opaque}, state), do: write(state, :cow_http2.ping_ack(opaque))

  defp frame({:headers, id, _fin, :head_fin, block}, state) do
    {headers, decode} = :cow_hpack.decode(block, state.decode)
    {_, path} = List.keyfind(headers, ":path", 0)
    method = path |> String.split("/") |> List.last()
    send(state.test, {:signet_call, method, state.cert})
    stream = %{method: method, body: <<>>, headers_sent: false}
    %{state | decode: decode, streams: Map.put(state.streams, id, stream)}
  end

  # The fifth element is the frame's length for flow control, padding included.
  defp frame({:data, id, fin, data, _length}, state) do
    case state.streams do
      %{^id => stream} ->
        state = messages(state, id, %{stream | body: stream.body <> data})
        if fin == :fin, do: half_closed(state, id), else: state

      _ ->
        state
    end
  end

  defp frame({:rst_stream, id, _reason}, state),
    do: %{state | streams: Map.delete(state.streams, id)}

  defp frame(_other, state), do: state

  # Answers each whole gRPC message the stream has received.
  defp messages(state, id, %{body: <<0, size::32, message::binary-size(size), rest::binary>>} = s) do
    state = %{state | streams: Map.put(state.streams, id, %{s | body: rest})}
    state = message(state, id, s.method, message)
    messages(state, id, state.streams[id])
  end

  defp messages(state, id, stream), do: %{state | streams: Map.put(state.streams, id, stream)}

  defp message(state, id, "GetSecret", _request) do
    state
    |> reply(id, %GetSecretResponse{value: "s3cret", version: 1})
    |> trailers(id)
  end

  defp message(state, _id, "WatchServiceBundle", _request) do
    GenServer.cast(state.server, {:watching, self()})
    send(state.test, {:signet_watching, state.cert})
    state
  end

  defp message(state, id, "AcquireRestartLock", request) do
    type =
      if Protobuf.decode(request, AcquireRestartLockRequest).heartbeat,
        do: :MESSAGE_TYPE_TTL_EXTENDED,
        else: :MESSAGE_TYPE_ACQUIRED

    reply(state, id, %AcquireRestartLockResponse{message_type: type, token: "token"})
  end

  defp half_closed(%{streams: streams} = state, id) do
    case streams do
      %{^id => %{method: "AcquireRestartLock"}} ->
        send(state.test, {:signet_released, state.cert})
        trailers(state, id)

      _ ->
        state
    end
  end

  defp notify_watches(state) do
    for {id, %{method: "WatchServiceBundle"}} <- state.streams, reduce: state do
      state -> reply(state, id, %WatchServiceBundleResponse{event_type: :EVENT_TYPE_CHANGED})
    end
  end

  # Response headers go out with a stream's first message, as grpc-go sends them.
  defp reply(state, id, response) do
    state =
      if state.streams[id].headers_sent do
        state
      else
        state = headers(state, id, :nofin, @response_headers)
        put_in(state.streams[id].headers_sent, true)
      end

    payload = Protobuf.encode(response)
    write(state, :cow_http2.data(id, :nofin, [<<0, byte_size(payload)::32>>, payload]))
  end

  defp trailers(state, id) do
    state = headers(state, id, :fin, [{"grpc-status", "0"}])
    %{state | streams: Map.delete(state.streams, id)}
  end

  defp headers(state, id, fin, headers) do
    {block, encode} = :cow_hpack.encode(headers, state.encode)
    write(%{state | encode: encode}, :cow_http2.headers(id, fin, block))
  end

  defp write(state, data) do
    _ = :ssl.send(state.socket, data)
    state
  end
end
