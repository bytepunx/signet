defmodule Signet.TestCerts do
  @moduledoc """
  Throwaway certificate chains for behaviour tests: a root per trust domain and
  leaf certificates that carry a SPIFFE URI SAN and nothing else, the shape of
  an X.509-SVID. All keys are P-256, generated on the spot, and every
  signature is SHA-256: `:public_key`'s test data defaults to SHA-1, which
  TLS 1.3 refuses.
  """

  require Record

  Record.defrecordp(
    :tbs,
    :OTPTBSCertificate,
    Record.extract(:OTPTBSCertificate, from_lib: "public_key/include/public_key.hrl")
  )

  @p256 {1, 2, 840, 10045, 3, 1, 7}
  @subject_alt_name {2, 5, 29, 17}

  @doc "A SPIFFE subject alternative name extension for `uris`, plus any other names."
  def san(names) do
    {:Extension, @subject_alt_name, false, names}
  end

  @doc """
  A certificate authority: its self-signed root DER as `:cert` and its `:key`.
  With `:expires_in`, the root's validity ends that many whole seconds from now.
  """
  def ca(opts \\ []) do
    root =
      :public_key.pkix_test_root_cert(~c"signet test root",
        key: {:namedCurve, @p256},
        digest: :sha256
      )

    case Keyword.fetch(opts, :expires_in) do
      {:ok, seconds} -> %{root | cert: expiring(root.cert, root.key, seconds)}
      :error -> root
    end
  end

  @doc """
  A chain whose leaf has the given subject alternative names. Returns the leaf
  DER, its key as `ssl` takes it, and the root DER.
  """
  def chain(names), do: issue(ca(), names)

  @doc """
  `chain/1` under the authority `ca`, so that several leaves share a root. With
  `:expires_in`, the leaf's validity ends that many whole seconds from now.
  """
  def issue(ca, names, opts \\ []) do
    %{server_config: config} =
      :public_key.pkix_test_data(%{
        server_chain: %{
          root: ca,
          intermediates: [],
          peer: [key: {:namedCurve, @p256}, digest: :sha256, extensions: [san(names)]]
        },
        client_chain: %{
          root: ca,
          intermediates: [],
          peer: [key: {:namedCurve, @p256}, digest: :sha256]
        }
      })

    cert =
      case Keyword.fetch(opts, :expires_in) do
        {:ok, seconds} -> expiring(config[:cert], ca.key, seconds)
        :error -> config[:cert]
      end

    %{cert: cert, key: config[:key], cacerts: [ca.cert]}
  end

  @doc "When the validity of the certificate `der`, one of `issue/3`'s, ends."
  def not_after(der) do
    {:OTPCertificate, certificate, _, _} = decode(der)

    {:Validity, _, {:generalTime, time}} = tbs(certificate, :validity)

    <<year::binary-4, month::binary-2, day::binary-2, hour::binary-2, minute::binary-2,
      second::binary-2, "Z">> = to_string(time)

    {:ok, at, 0} = DateTime.from_iso8601("#{year}-#{month}-#{day}T#{hour}:#{minute}:#{second}Z")
    at
  end

  @doc "The leaf of `chain/1` decoded as `ssl` hands it to a `verify_fun`."
  def decode(der), do: :public_key.pkix_decode_cert(der, :otp)

  @doc "A PKCS#8 DER encoding of a P-256 key, as the Workload API sends keys."
  def pkcs8(key) do
    {:ECPrivateKey, ec_der} = key
    ec_key = :public_key.der_decode(:ECPrivateKey, ec_der)
    {:PrivateKeyInfo, der, :not_encrypted} = :public_key.pem_entry_encode(:PrivateKeyInfo, ec_key)
    der
  end

  # `:public_key`'s test data takes whole dates only, so a short validity is
  # written into the certificate afterwards and it is signed again by its issuer.
  defp expiring(der, ca_key, seconds) do
    {:OTPCertificate, certificate, _, _} = decode(der)
    now = DateTime.utc_now(:second)

    validity =
      {:Validity, general_time(DateTime.add(now, -60)), general_time(DateTime.add(now, seconds))}

    :public_key.pkix_sign(tbs(certificate, validity: validity), ca_key)
  end

  defp general_time(at) do
    {:generalTime, at |> Calendar.strftime("%Y%m%d%H%M%SZ") |> String.to_charlist()}
  end
end
