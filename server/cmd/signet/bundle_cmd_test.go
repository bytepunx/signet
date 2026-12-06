package main

import (
	"archive/tar"
	"bytes"
	"compress/gzip"
	"io"
	"os"
	"path/filepath"
	"sort"
	"testing"
	"time"

	gogit "github.com/go-git/go-git/v5"
	gogitobject "github.com/go-git/go-git/v5/plumbing/object"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// commitTree creates a git repository in a temp dir holding files (path to
// content), commits them, and returns the HEAD commit's tree.
func commitTree(t *testing.T, files map[string]string) *gogitobject.Tree {
	t.Helper()
	dir := t.TempDir()
	repo, err := gogit.PlainInit(dir, false)
	require.NoError(t, err)
	wt, err := repo.Worktree()
	require.NoError(t, err)
	for name, contents := range files {
		full := filepath.Join(dir, filepath.FromSlash(name))
		require.NoError(t, os.MkdirAll(filepath.Dir(full), 0o755))
		require.NoError(t, os.WriteFile(full, []byte(contents), 0o600))
		_, err := wt.Add(name)
		require.NoError(t, err)
	}
	hash, err := wt.Commit("test", &gogit.CommitOptions{Author: &gogitobject.Signature{Name: "t", Email: "t@example.com", When: time.Now()}})
	require.NoError(t, err)
	commit, err := repo.CommitObject(hash)
	require.NoError(t, err)
	tree, err := commit.Tree()
	require.NoError(t, err)
	return tree
}

// archiveNames returns the sorted file names in a tar.gz archive.
func archiveNames(t *testing.T, archive []byte) []string {
	t.Helper()
	gz, err := gzip.NewReader(bytes.NewReader(archive))
	require.NoError(t, err)
	tr := tar.NewReader(gz)
	var names []string
	for {
		hdr, err := tr.Next()
		if err == io.EOF {
			break
		}
		require.NoError(t, err)
		names = append(names, hdr.Name)
	}
	sort.Strings(names)
	return names
}

func TestBuildBundleArchive_SecretsAndConfig(t *testing.T) {
	tree := commitTree(t, map[string]string{
		"secrets/ns/svc/key.yaml":     "sops: {}\n",
		"secrets/ns/svc/README.md":    "# not yaml\n",
		"config/ns/svc.yaml":          "port: 80\n",
		"config/ns/notes.txt":         "not yaml\n",
		"other/ns/svc.yaml":           "outside both paths\n",
		"config-extra/ns/svc.yaml":    "prefix lookalike\n",
		"secrets-extra/ns/a/key.yaml": "prefix lookalike\n",
	})

	archive, secrets, configs, err := buildBundleArchive(tree, "secrets/", "config/")
	require.NoError(t, err)
	assert.Equal(t, 1, secrets)
	assert.Equal(t, 1, configs)
	assert.Equal(t, []string{"config/ns/svc.yaml", "secrets/ns/svc/key.yaml"}, archiveNames(t, archive))
}

func TestBuildBundleArchive_ConfigOnly(t *testing.T) {
	tree := commitTree(t, map[string]string{
		"config/authstar/portcullis.yaml": "tenants: []\n",
	})

	archive, secrets, configs, err := buildBundleArchive(tree, "secrets/", "config/")
	require.NoError(t, err)
	assert.Zero(t, secrets)
	assert.Equal(t, 1, configs)
	assert.Equal(t, []string{"config/authstar/portcullis.yaml"}, archiveNames(t, archive))
}

func TestBuildBundleArchive_SecretsOnlyWithNoConfigPath(t *testing.T) {
	tree := commitTree(t, map[string]string{
		"secrets/ns/svc/key.yaml": "sops: {}\n",
		"config/ns/svc.yaml":      "port: 80\n",
	})

	archive, secrets, configs, err := buildBundleArchive(tree, "secrets/", "")
	require.NoError(t, err)
	assert.Equal(t, 1, secrets)
	assert.Zero(t, configs)
	assert.Equal(t, []string{"secrets/ns/svc/key.yaml"}, archiveNames(t, archive))
}

func TestBuildBundleArchive_NothingFoundNamesBothPaths(t *testing.T) {
	tree := commitTree(t, map[string]string{"docs/readme.md": "# hi\n"})

	_, _, _, err := buildBundleArchive(tree, "secrets/", "config/")
	require.Error(t, err)
	assert.Contains(t, err.Error(), `"secrets/"`)
	assert.Contains(t, err.Error(), `"config/"`)

	_, _, _, err = buildBundleArchive(tree, "secrets/", "")
	require.Error(t, err)
	assert.Contains(t, err.Error(), `"secrets/"`)
	assert.NotContains(t, err.Error(), "--config-path")
}

func TestBuildBundleArchive_OverlappingPathsRejected(t *testing.T) {
	tree := commitTree(t, map[string]string{"secrets/ns/svc/key.yaml": "sops: {}\n"})

	_, _, _, err := buildBundleArchive(tree, "secrets/", "secrets/config/")
	require.Error(t, err)
	assert.Contains(t, err.Error(), "overlap")

	_, _, _, err = buildBundleArchive(tree, "secrets/config", "secrets")
	require.Error(t, err)
	assert.Contains(t, err.Error(), "overlap")
}

func TestBundlePushCmd_ConfigPathFlag(t *testing.T) {
	f := bundlePushCmd.Flags().Lookup("config-path")
	require.NotNil(t, f)
	assert.Equal(t, "", f.DefValue)
	assert.Contains(t, f.Usage, "plain config")
}
