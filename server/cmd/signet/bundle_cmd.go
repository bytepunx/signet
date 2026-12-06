package main

import (
	"archive/tar"
	"bytes"
	"compress/gzip"
	"fmt"
	"path"
	"strings"

	adminv1 "github.com/bytepunx/signet/server/gen/admin/v1"
	gogit "github.com/go-git/go-git/v5"
	gogitobject "github.com/go-git/go-git/v5/plumbing/object"
	"github.com/spf13/cobra"
)

var (
	flagBundleSecretsPath string
	flagBundleConfigPath  string
)

var bundleCmd = &cobra.Command{
	Use:   "bundle",
	Short: "Manage local repo bundles",
}

var bundlePushCmd = &cobra.Command{
	Use:   "push [path]",
	Short: "Push a local git repo to signet as a bundle of SOPS secrets and plain config",
	Long: `Package a local git repository as a tar.gz archive and push it directly
to signet via the admin API. Secrets are decrypted server-side using
signet's age key, so only SOPS ciphertext ever leaves your machine.

Plain config is pushed the same way: with --config-path, the .yaml files
under that path are stored as service config, laid out as
<config-path>/<namespace>/<service>.yaml. By default no config is pushed.
A push may hold secrets, config, or both; --secrets-path need not exist
when config is found.

path defaults to the current directory.

The repository must be a valid git repo with at least one commit.
Only files tracked by git (present in HEAD) are included.

Examples:
  signet bundle push ./infra-secrets \
    --secrets-path secrets/ \
    --server localhost:8444 \
    --token "$TOKEN"

  signet bundle push ./infra \
    --config-path config/ \
    --server localhost:8444 \
    --token "$TOKEN"`,
	Args: cobra.MaximumNArgs(1),
	RunE: func(cmd *cobra.Command, args []string) error {
		repoPath := "."
		if len(args) == 1 {
			repoPath = args[0]
		}

		ctx := cmd.Context()

		// Open the local git repository.
		repo, err := gogit.PlainOpen(repoPath)
		if err != nil {
			return fmt.Errorf("open git repo at %q: %w", repoPath, err)
		}

		head, err := repo.Head()
		if err != nil {
			return fmt.Errorf("resolve HEAD: %w (repo must have at least one commit)", err)
		}
		headSHA := head.Hash().String()

		commit, err := repo.CommitObject(head.Hash())
		if err != nil {
			return fmt.Errorf("read HEAD commit: %w", err)
		}

		tree, err := commit.Tree()
		if err != nil {
			return fmt.Errorf("read commit tree: %w", err)
		}

		archive, secrets, configs, err := buildBundleArchive(tree, flagBundleSecretsPath, flagBundleConfigPath)
		if err != nil {
			return err
		}

		fmt.Fprintf(cmd.OutOrStdout(), "Bundled %d secret file(s) and %d config file(s) from HEAD %s\n", secrets, configs, headSHA[:12])

		// Stream to signet.
		conn, err := dialAdmin()
		if err != nil {
			return err
		}
		defer conn.Close()

		stream, err := gitopsClient(conn).SyncBundle(ctx)
		if err != nil {
			return fmt.Errorf("open SyncBundle stream: %w", err)
		}

		// Send header.
		if err := stream.Send(&adminv1.SyncBundleChunk{
			Payload: &adminv1.SyncBundleChunk_Header{
				Header: &adminv1.SyncBundleHeader{
					SecretsPath: flagBundleSecretsPath,
					ConfigPath:  flagBundleConfigPath,
					HeadSha:     headSHA,
				},
			},
		}); err != nil {
			return fmt.Errorf("send header: %w", err)
		}

		// Stream archive in 64 KiB chunks.
		const chunkSize = 64 << 10
		data := archive
		for len(data) > 0 {
			n := chunkSize
			if n > len(data) {
				n = len(data)
			}
			if err := stream.Send(&adminv1.SyncBundleChunk{
				Payload: &adminv1.SyncBundleChunk_Data{Data: data[:n]},
			}); err != nil {
				return fmt.Errorf("send chunk: %w", err)
			}
			data = data[n:]
		}

		resp, err := stream.CloseAndRecv()
		if err != nil {
			return fmt.Errorf("SyncBundle: %w", err)
		}

		w := cmd.OutOrStdout()
		fmt.Fprintf(w, "Sync complete (sha: %s)\n", resp.GetSyncSha()[:12])
		fmt.Fprintf(w, "  added:   %d\n", resp.GetSecretsAdded())
		fmt.Fprintf(w, "  updated: %d\n", resp.GetSecretsUpdated())
		fmt.Fprintf(w, "  deleted: %d\n", resp.GetSecretsDeleted())
		fmt.Fprintf(w, "  configs: %d\n", resp.GetConfigsSynced())
		if len(resp.GetErrors()) > 0 {
			fmt.Fprintln(w, "Errors:")
			for _, e := range resp.GetErrors() {
				fmt.Fprintf(w, "  - %s\n", e)
			}
		}
		return nil
	},
}

func init() {
	rootCmd.AddCommand(bundleCmd)
	bundleCmd.AddCommand(bundlePushCmd)

	bundlePushCmd.Flags().StringVar(&flagBundleSecretsPath, "secrets-path", "secrets/",
		"directory prefix within the repo that holds SOPS-encrypted secrets")
	bundlePushCmd.Flags().StringVar(&flagBundleConfigPath, "config-path", "",
		"directory prefix within the repo that holds plain config, as <namespace>/<service>.yaml (default: push no config)")
}

// buildBundleArchive writes the .yaml files of tree under secretsPath and,
// when configPath is not empty, under configPath into a tar.gz archive, and
// returns it with the number of files of each kind. It fails when the two
// paths overlap, or when neither holds a file.
func buildBundleArchive(tree *gogitobject.Tree, secretsPath, configPath string) (archive []byte, secrets, configs int, err error) {
	secretsPrefix := strings.TrimSuffix(secretsPath, "/") + "/"
	configPrefix := ""
	if configPath != "" {
		configPrefix = strings.TrimSuffix(configPath, "/") + "/"
		if strings.HasPrefix(configPrefix, secretsPrefix) || strings.HasPrefix(secretsPrefix, configPrefix) {
			return nil, 0, 0, fmt.Errorf("--config-path %q and --secrets-path %q overlap; each file must belong to one", configPath, secretsPath)
		}
	}

	var buf bytes.Buffer
	gz := gzip.NewWriter(&buf)
	tw := tar.NewWriter(gz)

	err = tree.Files().ForEach(func(f *gogitobject.File) error {
		// Skip non-YAML files — only .yaml files are processed.
		if !strings.HasSuffix(f.Name, ".yaml") {
			return nil
		}
		isSecret := strings.HasPrefix(f.Name, secretsPrefix)
		isConfig := configPrefix != "" && strings.HasPrefix(f.Name, configPrefix)
		if !isSecret && !isConfig {
			return nil
		}

		contents, err := f.Contents()
		if err != nil {
			return fmt.Errorf("read %s: %w", f.Name, err)
		}

		hdr := &tar.Header{
			Name: path.Clean(f.Name),
			Mode: 0o600,
			Size: int64(len(contents)),
		}
		if err := tw.WriteHeader(hdr); err != nil {
			return fmt.Errorf("tar header %s: %w", f.Name, err)
		}
		if _, err := tw.Write([]byte(contents)); err != nil {
			return fmt.Errorf("tar write %s: %w", f.Name, err)
		}
		if isSecret {
			secrets++
		} else {
			configs++
		}
		return nil
	})
	if err != nil {
		return nil, 0, 0, fmt.Errorf("build archive: %w", err)
	}

	if secrets+configs == 0 {
		searched := fmt.Sprintf("--secrets-path %q", secretsPath)
		if configPath != "" {
			searched += fmt.Sprintf(" or --config-path %q", configPath)
		}
		return nil, 0, 0, fmt.Errorf("no .yaml files found under %s in HEAD commit; check the path flags", searched)
	}

	if err := tw.Close(); err != nil {
		return nil, 0, 0, fmt.Errorf("finalise tar: %w", err)
	}
	if err := gz.Close(); err != nil {
		return nil, 0, 0, fmt.Errorf("finalise gzip: %w", err)
	}
	return buf.Bytes(), secrets, configs, nil
}
