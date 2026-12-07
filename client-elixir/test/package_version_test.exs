defmodule SignetClient.PackageVersionTest do
  use ExUnit.Case, async: true

  # A project that depends on the Hex package compiles its mix.exs with no
  # SIGNET_CLIENT_VERSION, beside the hex_metadata.config Hex writes there.

  @mix_exs Path.expand("../mix.exs", __DIR__)
  @print_version """
  Mix.start()
  Code.require_file("mix.exs")
  IO.write(Mix.Project.config()[:version])
  """

  setup do
    dir = Path.join(System.tmp_dir!(), "signet-package-#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)
    File.cp!(@mix_exs, Path.join(dir, "mix.exs"))
    %{dir: dir}
  end

  # Runs in its own VM, so loading mix.exs does not redefine the project under test.
  defp version(dir, env) do
    {out, 0} = System.cmd("elixir", ["-e", @print_version], cd: dir, env: env)
    out
  end

  test "a fetched package reports the version it was published as", %{dir: dir} do
    File.write!(Path.join(dir, "hex_metadata.config"), ~s({<<"version">>,<<"1.2.3">>}.\n))

    assert version(dir, [{"SIGNET_CLIENT_VERSION", nil}]) == "1.2.3"
  end

  test "the release's variable wins, and a checkout has the placeholder", %{dir: dir} do
    assert version(dir, [{"SIGNET_CLIENT_VERSION", "2.0.0"}]) == "2.0.0"
    assert version(dir, [{"SIGNET_CLIENT_VERSION", nil}]) == "0.0.0-dev"
  end
end
