defmodule Signet.Workload.Rotation do
  @moduledoc """
  The connections under one workload channel: one for each SVID, because Gun
  reconnects with the TLS options it was opened with.

  The process subscribes to the `Signet.Spiffe.X509Source`. For each new
  identity it opens a connection, and routes new calls to it once it is up.
  The connections before it take no new calls. Each is closed a second before
  its SVID expires, or the first certificate of the server's chain does,
  whichever is earlier, failing the streams still on it. The server's chain is
  read in each handshake, and its trust anchor, which Erlang `ssl` does not
  show, is the certificate of the bundle that issued it, so a connection made
  later takes the server's certificate and the SVID current then. A server
  certificate that has expired fails the handshake, and a call that needs one
  fails with `UNAVAILABLE`. Until a new connection is
  up, and if opening it fails, the previous one is used while its SVID lasts,
  and a later call tries again. With no unexpired SVID, or with the source
  gone, nothing is dialed and every call is refused.

  Gun's own reconnection is off (`retry: 0`), so a dial is one attempt: when
  the server drops a connection, the next call opens another.

  It stops, closing every connection, when the channel is disconnected or the
  process that opened it exits.
  """

  use GenServer

  alias GRPC.Client.Adapters.Gun
  alias Signet.Spiffe.{X509Context, X509Source}
  alias Signet.Workload

  require Logger

  # How long before its SVID's expiry a connection is closed, in seconds.
  @margin_s 1
  # The longest sleep between looks at the wall clock, which a suspended host or
  # a clock set forward moves past a timer.
  @tick_ms 1_000

  @typedoc "Where a call goes: a connection's channel, and when it stops being usable."
  @type route :: %{channel: GRPC.Channel.t(), deadline: DateTime.t()}

  @typedoc """
  Options for `start/2`.

    * `:source` - the `Signet.Spiffe.X509Source` to follow
    * `:trust_domain` - the server's trust domain
    * `:gun` - options for the Gun adapter; `:retry` is always `0`
  """
  @type option :: {:source, pid()} | {:trust_domain, String.t()} | {:gun, keyword()}

  @doc """
  Opens the first connection to `channel`'s host with the source's identity.
  The caller owns the process: it stops when the caller exits.
  """
  @spec start(GRPC.Channel.t(), [option()]) :: {:ok, pid()} | {:error, term()}
  def start(channel, opts), do: GenServer.start(__MODULE__, {channel, opts, self()})

  @doc "The connection a new call goes on, or why there is none."
  @spec route(pid()) :: {:ok, route()} | {:error, String.t()}
  def route(rotation) do
    # A dial is bounded by Gun's own timeout, so the wait for one needs none.
    GenServer.call(rotation, :route, :infinity)
  catch
    :exit, _reason -> {:error, "the workload channel is closed"}
  end

  @doc "Closes the connections whose time has passed, without waiting for the timer."
  @spec expire(pid()) :: :ok
  def expire(rotation), do: GenServer.cast(rotation, :expire)

  @doc "Closes every connection and stops."
  @spec stop(pid()) :: :ok
  def stop(rotation) do
    GenServer.stop(rotation)
  catch
    :exit, _reason -> :ok
  end

  @impl true
  def init({channel, opts, owner}) do
    Process.flag(:trap_exit, true)
    source = Keyword.fetch!(opts, :source)
    source_ref = Process.monitor(source)
    :ok = X509Source.subscribe(source)

    state = %{
      channel: channel,
      source: source,
      source_ref: source_ref,
      owner_ref: Process.monitor(owner),
      trust_domain: Keyword.fetch!(opts, :trust_domain),
      gun: opts |> Keyword.get(:gun, []) |> Keyword.put(:retry, 0),
      identity: X509Source.current(source),
      current: nil,
      retired: [],
      dialing: nil,
      waiting: [],
      failure: nil,
      timer: nil
    }

    with true <- usable?(state.identity),
         {:ok, ssl_opts} <- Workload.tls_opts(state.identity, state.trust_domain),
         {:ok, connection} <-
           dial(state.channel, ssl_opts, state.gun, state.identity, state.trust_domain) do
      {:ok, state |> adopt(connection) |> arm()}
    else
      false -> {:stop, "no unexpired X.509-SVID from the SPIFFE workload API"}
      {:error, reason} -> {:stop, reason}
    end
  end

  @impl true
  def handle_call(:route, from, state) do
    state = state |> sweep() |> drop_lost() |> maybe_dial()

    cond do
      state.current -> {:reply, {:ok, route_of(state.current)}, arm(state)}
      state.dialing -> {:noreply, arm(%{state | waiting: [from | state.waiting]})}
      true -> {:reply, {:error, refusal(state)}, arm(state)}
    end
  end

  @impl true
  def handle_cast(:expire, state), do: {:noreply, state |> sweep() |> arm()}

  @impl true
  def handle_info({:x509_context, source, identity}, %{source: source} = state) do
    {:noreply, %{state | identity: identity, failure: nil} |> sweep() |> maybe_dial() |> arm()}
  end

  def handle_info({:dialed, dialer, result}, %{dialing: {dialer, ref, material}} = state) do
    Process.demonitor(ref, [:flush])
    state = %{state | dialing: nil}

    state =
      case result do
        # The source stopped while this was being dialed.
        {:ok, connection} when is_nil(state.source) ->
          close(connection)
          state

        # A newer identity than the one dialed is dialed next. The same one is
        # not, even if this connection is already gone: the next call does.
        {:ok, connection} ->
          state |> adopt(connection) |> sweep() |> dial_newer(material)

        {:error, reason} ->
          failed(state, material, reason)
      end

    # Linked by now, so the dialer no longer needs to close it if this exits.
    send(dialer, :adopted)
    {:noreply, state |> answer() |> arm()}
  end

  def handle_info({:DOWN, ref, :process, _, reason}, %{dialing: {_, ref, material}} = state) do
    state = failed(%{state | dialing: nil}, material, reason)
    {:noreply, state |> answer() |> arm()}
  end

  def handle_info({:DOWN, ref, :process, _, _}, %{source_ref: ref} = state) do
    state = close_all(%{state | source: nil, identity: nil})
    {:noreply, state |> answer() |> arm()}
  end

  def handle_info({:DOWN, ref, :process, _, _}, %{owner_ref: ref} = state),
    do: {:stop, :normal, state}

  def handle_info({:DOWN, ref, :process, _, _}, %{current: %{gun_ref: ref}} = state),
    do: {:noreply, state |> retire() |> arm()}

  # A connection process ended on its own: the next call opens another.
  def handle_info({:EXIT, pid, _reason}, state) do
    {lost, retired} = Enum.split_with(state.retired, &(&1.pid == pid))
    state = %{state | retired: retired}

    {lost, state} =
      case state.current do
        %{pid: ^pid} = current -> {[current | lost], %{state | current: nil}}
        _ -> {lost, state}
      end

    Enum.each(lost, &close/1)
    {:noreply, arm(state)}
  end

  def handle_info(:tick, state), do: {:noreply, state |> sweep() |> arm()}

  def handle_info(_other, state), do: {:noreply, state}

  @impl true
  def terminate(_reason, state) do
    close_all(state)
    :ok
  end

  defp deadline(identity), do: DateTime.add(identity.expires_at, -@margin_s)

  defp deadline(identity, server_expiry),
    do: [deadline(identity), DateTime.add(server_expiry, -@margin_s)] |> Enum.min(DateTime)

  defp usable?(nil), do: false
  defp usable?(identity), do: before?(deadline(identity))

  defp before?(at), do: DateTime.compare(DateTime.utc_now(), at) == :lt

  # What of an identity goes into a connection's TLS options.
  defp material(identity, trust_domain),
    do: {identity.cert_chain, identity.key, Map.get(identity.bundles, trust_domain)}

  # Starts a connection for the latest identity unless the current one has it,
  # one dial at a time and never in this process, which must keep answering.
  defp maybe_dial(%{dialing: nil, identity: identity} = state) do
    with true <- usable?(identity),
         material = material(identity, state.trust_domain),
         false <- match?(%{material: ^material}, state.current) do
      case Workload.tls_opts(identity, state.trust_domain) do
        {:ok, ssl_opts} -> start_dial(state, ssl_opts, material)
        {:error, reason} -> failed(state, material, reason)
      end
    else
      _ -> state
    end
  end

  defp maybe_dial(state), do: state

  defp dial_newer(state, dialed) do
    if usable?(state.identity) and material(state.identity, state.trust_domain) != dialed,
      do: maybe_dial(state),
      else: state
  end

  defp start_dial(state, ssl_opts, material) do
    %{channel: channel, gun: gun, identity: identity, trust_domain: trust_domain} = state
    rotation = self()

    {dialer, ref} =
      spawn_monitor(fn ->
        rotation_ref = Process.monitor(rotation)
        result = dial(channel, ssl_opts, gun, identity, trust_domain)
        send(rotation, {:dialed, self(), result})

        receive do
          :adopted -> :ok
          {:DOWN, ^rotation_ref, :process, _, _} -> with {:ok, made} <- result, do: close(made)
        end
      end)

    %{state | dialing: {dialer, ref, material}}
  end

  # The Gun process is read from the connection process's state: closing it is
  # the only way to drop the socket while streams are open, and its exit is the
  # only sign that the server dropped the connection.
  #
  # The connection ends a second before the earlier of the SVID's expiry and the
  # expiry of the server's chain. `ssl` shows the certificates of that chain to
  # the `verify_fun` alone, so each is sent here as it is checked, and Gun's
  # `await_up` returns, with the handshake made, only after they were.
  defp dial(channel, ssl_opts, gun, identity, trust_domain) do
    seen = make_ref()
    ssl_opts = ssl_opts |> report_chain(seen, self()) |> Keyword.put(:reuse_sessions, false)
    channel = %{channel | adapter: Gun, ref: nil, cred: GRPC.Credential.new(ssl: ssl_opts)}
    connected = Gun.connect(channel, gun)
    presented = presented(seen)
    {_cert_chain, _key, bundle} = material = material(identity, trust_domain)

    with {:ok, %{adapter_payload: %{conn_pid: pid}} = connected} <- connected do
      %{gun_pid: gun_pid} = :sys.get_state(pid)
      connection = %{channel: connected, pid: pid, gun_pid: gun_pid, material: material}

      with {:ok, server_expiry} <- server_expiry(presented, bundle),
           deadline = deadline(identity, server_expiry),
           true <- before?(deadline) do
        {:ok, Map.put(connection, :deadline, deadline)}
      else
        false ->
          close(connection)
          {:error, "the server's certificate expires within #{@margin_s} second"}

        {:error, reason} ->
          close(connection)
          {:error, reason}
      end
    end
  end

  # Wraps the `verify_fun` so that each certificate it accepts is also sent to
  # `dialer`, as `{ref, der}`. `ssl` calls it with each intermediate as
  # `:valid` and the leaf as `:valid_peer`, never with the trust anchor.
  defp report_chain(ssl_opts, ref, dialer) do
    {verify, state} = Keyword.fetch!(ssl_opts, :verify_fun)

    report = fn cert, event, state ->
      with {:valid, _state} = valid when event in [:valid, :valid_peer] <-
             verify.(cert, event, state) do
        send(dialer, {ref, :public_key.pkix_encode(:OTPCertificate, cert, :otp)})
        valid
      end
    end

    Keyword.put(ssl_opts, :verify_fun, {report, state})
  end

  defp presented(ref, acc \\ []) do
    receive do
      {^ref, der} -> presented(ref, [der | acc])
    after
      0 -> acc
    end
  end

  # When the first certificate of the server's chain expires, the trust anchor
  # among them: the latest-expiring certificate of the bundle that issued one
  # of those presented.
  defp server_expiry([], _bundle), do: {:error, "the server presented no certificate"}

  defp server_expiry(presented, bundle) do
    case Enum.filter(bundle, fn anchor -> Enum.any?(presented, &issued?(&1, anchor)) end) do
      [] ->
        {:error, "no certificate in the trust bundle issued the server's certificate"}

      anchors ->
        anchor = anchors |> Enum.map(&X509Context.not_after/1) |> Enum.max(DateTime)
        {:ok, [anchor | Enum.map(presented, &X509Context.not_after/1)] |> Enum.min(DateTime)}
    end
  end

  defp issued?(der, issuer), do: :public_key.pkix_is_issuer(der, issuer)

  defp adopt(state, connection) do
    Process.link(connection.pid)
    connection = Map.put(connection, :gun_ref, Process.monitor(connection.gun_pid))
    %{retire(state) | current: connection, failure: nil}
  end

  # Takes the current connection out of use. It is closed at its deadline, so
  # that responses already received can still be read.
  defp retire(%{current: nil} = state), do: state

  defp retire(state),
    do: %{state | current: nil, retired: [state.current | state.retired]}

  # The server dropped the current connection and its DOWN is not yet read.
  defp drop_lost(%{current: nil} = state), do: state

  defp drop_lost(state) do
    if Process.alive?(state.current.gun_pid), do: state, else: retire(state)
  end

  # Logged once for each identity, however many calls try again. A newer
  # identity than the one that failed is tried at once.
  defp failed(state, material, reason) do
    if is_nil(state.failure) do
      Logger.warning("could not connect to signet with the new svid",
        component: "signet.workload.rotation",
        err: inspect(reason)
      )
    end

    dial_newer(%{state | failure: inspect(reason)}, material)
  end

  # Answers the calls that waited for a connection, if there is an answer now.
  defp answer(%{current: nil, dialing: dialing} = state) when dialing != nil, do: state

  defp answer(state) do
    reply =
      if state.current,
        do: {:ok, route_of(state.current)},
        else: {:error, refusal(state)}

    Enum.each(state.waiting, &GenServer.reply(&1, reply))
    %{state | waiting: []}
  end

  defp route_of(connection), do: Map.take(connection, [:channel, :deadline])

  defp refusal(%{source: nil}), do: "the SPIFFE X.509 source has stopped"

  defp refusal(state) do
    if usable?(state.identity),
      do: "could not connect to signet: #{state.failure}",
      else: "no unexpired X.509-SVID from the SPIFFE workload API"
  end

  # Closes every connection whose deadline has passed.
  defp sweep(state) do
    {live, gone} = Enum.split_with(state.retired, &before?(&1.deadline))
    Enum.each(gone, &close/1)
    state = %{state | retired: live}

    if state.current && not before?(state.current.deadline) do
      close(state.current)
      %{state | current: nil}
    else
      state
    end
  end

  defp close_all(state) do
    Enum.each(connections(state), &close/1)
    %{state | current: nil, retired: []}
  end

  defp connections(%{current: nil, retired: retired}), do: retired
  defp connections(%{current: current, retired: retired}), do: [current | retired]

  # Killing the connection process fails its streams; a graceful shutdown would
  # leave them waiting, and Gun would hold the socket open for them.
  defp close(connection) do
    Process.unlink(connection.pid)
    Process.exit(connection.pid, :kill)
    _ = :gun.close(connection.gun_pid)
    :ok
  end

  defp arm(state) do
    if state.timer, do: Process.cancel_timer(state.timer)

    case connections(state) do
      [] ->
        %{state | timer: nil}

      connections ->
        next = connections |> Enum.map(& &1.deadline) |> Enum.min(DateTime)
        wait = DateTime.diff(next, DateTime.utc_now(), :millisecond) + 1
        %{state | timer: Process.send_after(self(), :tick, wait |> max(0) |> min(@tick_ms))}
    end
  end
end
