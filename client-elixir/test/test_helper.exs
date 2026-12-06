# The integration tier (tests/integration/, tagged :integration) needs the
# real sops binary and is run by scripts/integration-client-elixir.sh with
# --include integration; mix test alone is the behaviour tier.
#
# assert_receive waits 5 s, not ExUnit's default 100 ms, which a loaded host
# overruns (I-0015). A passing assertion returns as soon as its message
# arrives; only a failing one waits this long. Give no assert_receive a shorter
# timeout of its own.
ExUnit.configure(exclude: [:integration], assert_receive_timeout: 5_000)
ExUnit.start()
