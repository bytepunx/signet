defmodule SignetClient.MixProject do
  use Mix.Project

  # The release workflow sets SIGNET_CLIENT_VERSION from the client-elixir/vX.Y.Z tag;
  # no commit bumps the version. A project that fetched the package has no such
  # variable, so the version comes from the hex_metadata.config Hex writes beside
  # this file: without it Mix rejects the dependency as 0.0.0-dev.
  @hex_metadata Path.join(__DIR__, "hex_metadata.config")
  @published (case :file.consult(@hex_metadata) do
                {:ok, terms} -> Map.new(terms)["version"]
                {:error, _} -> nil
              end)
  @version System.get_env("SIGNET_CLIENT_VERSION", @published || "0.0.0-dev")
  @source_url "https://github.com/bytepunx/signet"

  def project do
    [
      app: :signet_client,
      version: @version,
      elixir: "~> 1.19",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description:
        "Elixir client for signet: SPIFFE mTLS workload access and bearer-token admin access",
      package: package(),
      docs: [main: "readme", extras: ["README.md"], source_ref: "client-elixir/v#{@version}"]
    ]
  end

  def application do
    [extra_applications: [:logger, :ssl, :public_key, :crypto]]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      # gRPC client. 1.0 split the old :grpc package into a client (:grpc, on
      # :grpc_core) and a server (:grpc_server); this library only ever calls.
      {:grpc, "~> 1.1.0"},
      # The HTTP/2 transport :grpc drives by default, and the only one of its
      # two adapters whose Unix-socket support (:gun.open_unix/2) the SPIFFE
      # Workload API dial depends on. :grpc lists it optional, so it is
      # pinned here.
      {:gun, "~> 2.7.0"},
      # Floor for the advisories fixed in cowlib 2.22 (EEF-CVE-2026-43966 and
      # EEF-CVE-2026-113431), so a later mix deps.update never resolves below
      # it. :gun pulls cowlib in; this only raises its lower bound.
      {:cowlib, ">= 2.22.0"},
      # Runtime for the stubs protoc-gen-elixir generates into lib/gen, and the
      # Google well-known types (Struct, Value, Timestamp) signet-proto imports.
      {:protobuf, "~> 0.17.1"},
      {:ex_doc, "~> 0.40", only: :dev, runtime: false}
    ]
  end

  defp package do
    [
      name: "signet_client",
      licenses: ["Apache-2.0"],
      links: %{"GitHub" => @source_url},
      files: ~w(lib proto buf.gen.yaml buf.gen.spiffe.yaml mix.exs README.md)
    ]
  end
end
