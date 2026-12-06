package gitops

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io/fs"
	"log/slog"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"

	"filippo.io/age"
	"github.com/bytepunx/signet/server/internal/audit"
	icrypto "github.com/bytepunx/signet/server/internal/crypto"
	"github.com/bytepunx/signet/server/internal/store"
	gogit "github.com/go-git/go-git/v5"
	"github.com/go-git/go-git/v5/config"
	"github.com/go-git/go-git/v5/plumbing"
	gogittransport "github.com/go-git/go-git/v5/plumbing/transport"
	gogitssh "github.com/go-git/go-git/v5/plumbing/transport/ssh"
	"github.com/go-git/go-git/v5/storage/memory"
	"golang.org/x/crypto/ssh"
	"gopkg.in/yaml.v3"
)

// SyncResult summarises the outcome of a repository sync operation.
type SyncResult struct {
	Added             int
	Updated           int
	Deleted           int
	ConfigsSynced     int
	ConfigsConflicted int // see bytepunx/signet#45 — storeConfig's 3-way merge found an unresolved conflict
	SHA               string
	// Skipped lists repo-relative paths that were under configPath/secretsPath,
	// ended in ".yaml", but did not match the required path-depth convention
	// (see ParseConfigPath/ParseSecretPath) and so were not synced. A non-empty
	// Skipped does not fail the sync — the rest of the tree still syncs — but
	// callers (signet repo sync, TriggerSync/SyncBundle RPCs) must surface it;
	// treating it as equivalent to "nothing to do" is what let a whole
	// service's config silently never sync (see bytepunx/signet#22).
	Skipped []string
	// Failed lists "<path>: <error>" for every secret file that matched the
	// path-depth convention but could not be stored — almost always because
	// storeSecret's DecryptFile call rejected content that wasn't real SOPS
	// ciphertext (e.g. a caller submitting SyncBundle with a plaintext
	// value). Previously this was only slog.Error'd and otherwise silently
	// dropped: the RPC reported success with the secret simply never
	// written, and nothing surfaced until a much later reconciliation pass
	// re-hit the same error against a real deployment (see
	// bytepunx/signet-clients#49). Callers (TriggerSync/SyncBundle RPCs)
	// must fold this into their response's Errors field alongside
	// skippedToErrors(Skipped).
	Failed []string
}

// Syncer fetches a git repository, decrypts SOPS-encrypted secrets, and
// writes them to the secret store.
type Syncer struct {
	store       secretStore
	keys        keyUnwrapper
	bus         notifier
	audit       auditRecorder // nil in tests that don't need an audit trail; must be non-nil in production, see NewSyncer
	environment string        // SIGNET_ENVIRONMENT; empty = no filtering

	// extraKnownHostsFile/hostKeyCallback* back SetExtraKnownHostsFile and
	// hostKeyCallback (known_hosts.go) — SSH host-key verification for
	// deploy-key clones. Deliberately not constructor parameters: adding one
	// would force every existing call site (production and test) to change
	// for a rarely-set, purely additive option; the zero value ("no extra
	// file, built-in providers only") is what almost every deployment and
	// every existing test already wants.
	extraKnownHostsFile string
	hostKeyCallbackOnce sync.Once
	hostKeyCallbackVal  ssh.HostKeyCallback
	hostKeyCallbackErr  error
}

// NewSyncer constructs a Syncer. bus may be nil if change notifications are
// not needed (e.g. during reconciliation before any watchers are active).
// audit records every secret/config actually written (bytepunx/signet#25);
// it may be nil in tests that don't exercise auditing, but production
// callers must always pass a real *audit.Writer — unlike bus, there is no
// legitimate reason to run without a write audit trail outside tests.
// environment scopes which SOPS age keys are loaded for decryption; an empty
// string means all keys are considered (backward-compatible default).
func NewSyncer(st secretStore, keys keyUnwrapper, bus notifier, audit auditRecorder, environment string) *Syncer {
	return &Syncer{store: st, keys: keys, bus: bus, audit: audit, environment: environment}
}

// SyncFromPush handles an incremental sync driven by a GitHub push event.
// changedFiles and deletedFiles are repository-relative paths. actor
// attributes every write in the audit log (bytepunx/signet#25) — callers
// should pass something like "repo:<name>" since a webhook push has no live
// caller identity, only an HMAC-verified repository.
func (s *Syncer) SyncFromPush(ctx context.Context, repo *store.Repository, headSHA string, changedFiles, deletedFiles []string, actor string) (*SyncResult, error) {
	identities, err := s.loadIdentities(ctx)
	if err != nil {
		return nil, err
	}

	tmpDir, err := os.MkdirTemp("", "signet-sync-*")
	if err != nil {
		return nil, fmt.Errorf("create temp dir: %w", err)
	}
	defer os.RemoveAll(tmpDir)

	if err := s.cloneRepo(ctx, tmpDir, repo, headSHA); err != nil {
		return nil, err
	}

	result := &SyncResult{SHA: headSHA}

	for _, f := range changedFiles {
		// Try as SOPS-encrypted secret.
		ns, svc, name, err := ParseSecretPath(repo.SecretsPath, f)
		if err == nil {
			fullPath := filepath.Join(tmpDir, filepath.FromSlash(f))
			data, readErr := os.ReadFile(fullPath)
			if readErr != nil {
				slog.Error("read secret file", "path", f, "err", readErr)
				continue
			}
			wrote, storeErr := s.storeSecret(ctx, ns, svc, name, data, identities, repo.ID, actor)
			if storeErr != nil {
				slog.Error("store secret", "path", f, "err", storeErr)
				result.Failed = append(result.Failed, fmt.Sprintf("%s: %v", f, storeErr))
				continue
			}
			if !wrote {
				continue
			}
			result.Added++
			if s.bus != nil {
				s.bus.Notify(ns, svc, name)
				s.bus.NotifyBundle(ns, svc)
			}
			continue
		}

		// Try as plain YAML config.
		var configErr error
		if repo.ConfigPath != "" {
			var ns, svc string
			ns, svc, configErr = ParseConfigPath(repo.ConfigPath, f)
			if configErr == nil {
				fullPath := filepath.Join(tmpDir, filepath.FromSlash(f))
				data, readErr := os.ReadFile(fullPath)
				if readErr != nil {
					slog.Error("read config file", "path", f, "err", readErr)
					continue
				}
				configConflict, storeErr := s.storeConfig(ctx, ns, svc, data, repo.ID, actor, false)
				if storeErr != nil {
					slog.Error("store config", "path", f, "err", storeErr)
					continue
				}
				if configConflict {
					result.ConfigsConflicted++
					continue
				}
				result.ConfigsSynced++
				if s.bus != nil {
					s.bus.NotifyService(ns, svc)
					s.bus.NotifyBundle(ns, svc)
				}
				continue
			}
		}

		// A file under secretsPath or configPath that ends in .yaml but
		// doesn't match the required path-depth convention is a likely
		// misconfiguration, not an unrelated file — warn loudly rather than
		// silently dropping it (see bytepunx/signet#22). A file that isn't
		// under either root at all (README, unrelated path) is genuinely
		// unrecognised and stays at Debug.
		if strings.HasSuffix(f, ".yaml") &&
			(errors.Is(err, ErrInvalidPath) && !errors.Is(err, ErrPathOutsideRoot) ||
				errors.Is(configErr, ErrInvalidPath) && !errors.Is(configErr, ErrPathOutsideRoot)) {
			slog.Warn("skipping .yaml file with unrecognised path shape", "path", f, "secretErr", err, "configErr", configErr)
			result.Skipped = append(result.Skipped, f)
			continue
		}

		slog.Debug("skipping unrecognised file", "path", f)
	}

	for _, f := range deletedFiles {
		if ns, svc, name, err := ParseSecretPath(repo.SecretsPath, f); err == nil {
			if err := s.deleteSecret(ctx, ns, svc, name, actor); err != nil {
				slog.Error("delete secret", "path", f, "err", err)
				continue
			}
			result.Deleted++
			if s.bus != nil {
				s.bus.Notify(ns, svc, name)
				s.bus.NotifyBundle(ns, svc)
			}
			continue
		}
		if repo.ConfigPath != "" {
			if ns, svc, err := ParseConfigPath(repo.ConfigPath, f); err == nil {
				type configDeleter interface {
					DeleteServiceConfig(ctx context.Context, namespace, service string) error
				}
				if d, ok := s.store.(configDeleter); ok {
					if err := d.DeleteServiceConfig(ctx, ns, svc); err != nil {
						slog.Error("delete config", "path", f, "err", err)
						continue
					}
					s.recordAudit(ctx, actor, "delete_config", ns, svc, configAuditName)
					if s.bus != nil {
						s.bus.NotifyService(ns, svc)
						s.bus.NotifyBundle(ns, svc)
					}
				}
			}
		}
	}

	if err := s.store.UpdateSyncState(ctx, repo.ID, headSHA, time.Now().UTC()); err != nil {
		slog.Error("update sync state", "repo", repo.Name, "err", err)
	}
	return result, nil
}

// FullSync clones the repository and syncs every YAML file under SecretsPath.
// Used for initial sync and reconciliation. actor attributes every write in
// the audit log (bytepunx/signet#25) — pass the triggering admin's identity
// for an operator-invoked sync (e.g. TriggerSync), or "repo:<name>" for the
// background reconciler, which has no live caller identity. force resolves
// any config merge conflict by taking git's content outright — see
// storeConfig's doc comment; pass true only for an explicit operator
// request (TriggerSync's force flag), never the background reconciler.
func (s *Syncer) FullSync(ctx context.Context, repo *store.Repository, actor string, force bool) (*SyncResult, error) {
	tmpDir, err := os.MkdirTemp("", "signet-sync-*")
	if err != nil {
		return nil, fmt.Errorf("create temp dir: %w", err)
	}
	defer os.RemoveAll(tmpDir)

	headSHA, err := s.cloneRepoAtHead(ctx, tmpDir, repo)
	if err != nil {
		return nil, err
	}

	result, err := s.SyncFromDir(ctx, tmpDir, repo.SecretsPath, headSHA, repo.ID, actor)
	if err != nil {
		return nil, err
	}

	configCount, configConflicted, configSkipped, configErr := s.SyncConfigFromDir(ctx, tmpDir, repo.ConfigPath, repo.ID, actor, force)
	if configErr != nil {
		slog.Warn("config sync error", "repo", repo.Name, "err", configErr)
	}
	result.ConfigsSynced = configCount
	result.ConfigsConflicted = configConflicted
	result.Skipped = append(result.Skipped, configSkipped...)

	if err := s.store.UpdateSyncState(ctx, repo.ID, headSHA, time.Now().UTC()); err != nil {
		slog.Error("update sync state", "repo", repo.Name, "err", err)
	}
	return result, nil
}

// SyncFromDir processes every SOPS-encrypted YAML file under secretsPath
// within an already-populated directory. headSHA is recorded on the result
// for audit purposes; it may be empty for non-git sources. repoID attributes
// every written secret to that repository (see store.Secret.RepoID); pass ""
// (as SyncBundle does, which has no registered repository at all) to skip
// attribution.
//
// This walk never deletes anything (see bytepunx/signet#44) — a secret
// missing from the walk is not inferred to have been deleted from the repo,
// since a transient walk issue (misconfigured path, partial checkout) is
// indistinguishable from a genuine deletion here. Real deletions come either
// from the webhook's explicit deleted-files list (SyncFromPush, a direct git
// provenance signal) or from the DeleteSecret admin RPC.
//
// A secretsPath that does not exist under dir is no secrets: the result is
// empty and no age key is needed.
//
// This is the core of both FullSync (which clones first) and SyncBundle
// (which extracts a tar archive first). actor attributes every write in the
// audit log — see FullSync's doc comment.
func (s *Syncer) SyncFromDir(ctx context.Context, dir, secretsPath, headSHA, repoID, actor string) (*SyncResult, error) {
	result := &SyncResult{SHA: headSHA}
	secretsDir := filepath.Join(dir, filepath.FromSlash(secretsPath))

	// A directory the bundle does not hold means no secrets, not a failure: a
	// config-only bundle has none, and with nothing to decrypt it must not
	// need an age key either.
	if _, err := os.Stat(secretsDir); errors.Is(err, fs.ErrNotExist) {
		return result, nil
	} else if err != nil {
		return nil, fmt.Errorf("stat secrets dir: %w", err)
	}

	identities, err := s.loadIdentities(ctx)
	if err != nil {
		return nil, err
	}

	err = filepath.WalkDir(secretsDir, func(path string, d os.DirEntry, walkErr error) error {
		if walkErr != nil || d.IsDir() || !strings.HasSuffix(path, ".yaml") {
			return walkErr
		}
		rel, _ := filepath.Rel(dir, path)
		rel = filepath.ToSlash(rel)

		ns, svc, name, err := ParseSecretPath(secretsPath, rel)
		if err != nil {
			// Every file reaching this point is already a .yaml under
			// secretsDir (filtered above), so any parse failure here is a
			// path-depth mismatch, not an unrelated file — surface it
			// (see bytepunx/signet#22) rather than silently dropping it.
			slog.Warn("skipping secret file with unrecognised path shape", "path", rel, "err", err)
			result.Skipped = append(result.Skipped, rel)
			return nil //nolint:nilerr // not a valid secret path; continue walking rather than abort
		}
		data, err := os.ReadFile(path)
		if err != nil {
			slog.Error("read secret file", "path", rel, "err", err)
			return nil
		}
		wrote, err := s.storeSecret(ctx, ns, svc, name, data, identities, repoID, actor)
		if err != nil {
			slog.Error("store secret", "path", rel, "err", err)
			result.Failed = append(result.Failed, fmt.Sprintf("%s: %v", rel, err))
			return nil
		}
		if !wrote {
			return nil
		}
		result.Added++
		if s.bus != nil {
			s.bus.Notify(ns, svc, name)
			s.bus.NotifyBundle(ns, svc)
		}
		return nil
	})
	if err != nil {
		return nil, fmt.Errorf("walk secrets dir: %w", err)
	}
	return result, nil
}

// loadIdentities fetches the age keys applicable to this instance's environment
// and decrypts them. When environment is empty all keys are loaded.
func (s *Syncer) loadIdentities(ctx context.Context) ([]age.Identity, error) {
	keys, err := s.store.ListSOPSKeys(ctx, s.environment)
	if err != nil {
		return nil, fmt.Errorf("list sops keys: %w", err)
	}
	if len(keys) == 0 {
		if s.environment != "" {
			return nil, fmt.Errorf("no age keys configured for environment %q; run 'signet sops-key rotate' to generate one", s.environment)
		}
		return nil, fmt.Errorf("no age keys configured; run 'signet sops-key rotate' to generate one")
	}
	ids := make([]age.Identity, 0, len(keys))
	for _, k := range keys {
		id, err := DecryptAgeKey(s.keys, k.PublicKey, k.EncryptedPrivateKey)
		if err != nil {
			slog.Warn("skip unusable age key", "pubkey", k.PublicKey, "err", err)
			continue
		}
		ids = append(ids, id)
	}
	if len(ids) == 0 {
		return nil, fmt.Errorf("could not decrypt any age keys")
	}
	return ids, nil
}

// configAuditName is the sentinel used in place of a secret name when
// recording an audit entry for a whole-config-document write — configs are
// keyed by (namespace, service), not a third name segment, matching the
// same sentinel convention SecretsServer.GetServiceConfig uses on the read
// side (see internal/api/secrets.go's configAuditName).
const configAuditName = "<config>"

// recordAudit best-effort records a GitOps write in the audit log. actor is
// a generic identity string, not necessarily a literal spiffe:// URI — see
// the auditRecorder doc comment in deps.go — it's whatever authorizeSyncBundle
// or the caller of FullSync/SyncFromPush resolved: a workload's SPIFFE ID, an
// admin bearer token's Kubernetes username, or "repo:<name>" for a
// webhook/reconciler-driven sync with no live caller at all.
//
// This is deliberately best-effort (log-and-continue on failure), unlike the
// read path's SecretsServer.auditFailClosed: by the time this is called, the
// write has already been committed to the store, so there is nothing left to
// deny — failing the whole sync over a downstream audit-log write failure
// would turn an availability problem into a data-loss-shaped one (the
// secret's own file wouldn't get retried until the next full reconciliation
// pass). See bytepunx/signet#25.
func (s *Syncer) recordAudit(ctx context.Context, actor, action, namespace, service, name string) {
	if s.audit == nil {
		return
	}
	if err := s.audit.Record(ctx, audit.Entry{
		SPIFFEID:   actor,
		Action:     action,
		Namespace:  namespace,
		SecretName: service + "/" + name,
		Outcome:    "permitted",
	}); err != nil {
		slog.Error("audit write failed for GitOps write", "action", action, "namespace", namespace, "service", service, "name", name, "err", err)
	}
}

// storeSecret decrypts a SOPS file and writes the secret to the store. If the
// plaintext is unchanged from the currently stored version AND that version
// is already wrapped under the current active KEK (with AAD, which every KEK-
// wrapped row has), the write is skipped entirely — this bounds the version
// growth that would otherwise come from re-syncing unchanged secrets on every
// reconciliation pass. A row still on a legacy direct-master-wrap or an
// older/rotated-away KEK is never treated as unchanged, so it is naturally
// rewritten onto the current epoch the next time it is synced, which is how
// the AAD/KEK migration (see decryptSecret in internal/api) converges.
//
// Returns wrote=true only when a real write to the store occurred, so
// callers can tell an actual change apart from a no-op resync — required so
// SyncResult.Added and bundle-changed notifications reflect real changes
// only (see bytepunx/signet#55, where an unconditional count/notify here
// caused every reconciliation pass to broadcast a false "bundle changed" to
// every watching workload, even when nothing had changed).
func (s *Syncer) storeSecret(ctx context.Context, namespace, service, name string, data []byte, identities []age.Identity, repoID, actor string) (wrote bool, err error) {
	plaintext, err := DecryptFile(data, identities)
	if err != nil {
		return false, fmt.Errorf("sops decrypt: %w", err)
	}

	aad := icrypto.BindAAD(icrypto.AADSecret, namespace, service, name)

	// Wrap the DEK under the active key-encryption-key (not the master key
	// directly), so KEK rotation can re-wrap every DEK without touching the
	// ciphertext, and master key rotation only needs to re-wrap the KEK.
	kekID, kek, err := activeKEK(ctx, s.store, s.keys)
	if err != nil {
		ZeroBytes(plaintext)
		return false, fmt.Errorf("load active kek: %w", err)
	}
	defer ZeroBytes(kek)

	if unchanged := s.isUnchanged(ctx, namespace, service, name, plaintext, aad, kekID, kek); unchanged {
		ZeroBytes(plaintext)
		// The write is skipped, but repo_id attribution must still track
		// the current sync — otherwise a secret whose content simply never
		// changes could never pick up repoID (or a repoID change from being
		// re-synced under a different repo) and so could never become a
		// deletion-detection candidate. See UpdateSecretRepoID's doc comment.
		if repoID != "" {
			if err := s.store.UpdateSecretRepoID(ctx, namespace, service, name, repoID); err != nil {
				slog.Warn("update secret repo_id on unchanged resync", "namespace", namespace, "service", service, "name", name, "err", err)
			}
		}
		return false, nil
	}

	// Encrypt the plaintext under a fresh per-secret DEK, bound to this
	// secret's identity so the blob cannot be swapped into another row.
	dek, err := icrypto.GenerateKey()
	if err != nil {
		ZeroBytes(plaintext)
		return false, fmt.Errorf("generate dek: %w", err)
	}
	defer ZeroBytes(dek)

	ciphertext, err := icrypto.Encrypt(dek, plaintext, aad)
	ZeroBytes(plaintext)
	if err != nil {
		return false, fmt.Errorf("encrypt secret: %w", err)
	}

	encDEK, err := icrypto.WrapKey(kek, dek, aad)
	if err != nil {
		return false, fmt.Errorf("wrap dek: %w", err)
	}

	if err := s.store.PutSecret(ctx, &store.Secret{
		Namespace:    namespace,
		Service:      service,
		Name:         name,
		EncryptedDEK: encDEK,
		KEKID:        kekID,
		Ciphertext:   ciphertext,
		RepoID:       repoID,
	}); err != nil {
		return false, err
	}
	s.recordAudit(ctx, actor, "put_secret", namespace, service, name)
	return true, nil
}

// isUnchanged reports whether the currently stored secret already holds
// newPlaintext AND is wrapped under activeKEKID. Any error, absence, or
// mismatch is treated as "changed" so the caller proceeds to write —
// dedup is a pure optimization and must never suppress a real write.
func (s *Syncer) isUnchanged(ctx context.Context, namespace, service, name string, newPlaintext, aad []byte, activeKEKID string, activeKEKBytes []byte) bool {
	current, err := s.store.GetSecret(ctx, namespace, service, name)
	if err != nil {
		return false
	}
	if current.KEKID == "" || current.KEKID != activeKEKID {
		return false
	}
	dek, err := icrypto.UnwrapKey(activeKEKBytes, current.EncryptedDEK, aad)
	if err != nil {
		return false
	}
	defer ZeroBytes(dek)
	currentPlaintext, err := icrypto.Decrypt(dek, current.Ciphertext, aad)
	if err != nil {
		return false
	}
	defer ZeroBytes(currentPlaintext)
	return bytes.Equal(newPlaintext, currentPlaintext)
}

// deleteSecret removes a secret from the store, tolerating not-found.
func (s *Syncer) deleteSecret(ctx context.Context, namespace, service, name, actor string) error {
	// Use a concrete store.Store to call DeleteSecret; the interface is minimal.
	// We rely on the runtime assertion in loadIdentities for type safety.
	type deleter interface {
		DeleteSecret(ctx context.Context, namespace, service, name string) error
	}
	d, ok := s.store.(deleter)
	if !ok {
		return nil
	}
	if err := d.DeleteSecret(ctx, namespace, service, name); err != nil {
		return err
	}
	s.recordAudit(ctx, actor, "delete_secret", namespace, service, name)
	return nil
}

// cloneRepo clones at the specific headSHA into dir using the repo's deploy key.
func (s *Syncer) cloneRepo(ctx context.Context, dir string, repo *store.Repository, headSHA string) error {
	auth, err := s.deployKeyAuth(repo)
	if err != nil {
		return err
	}
	r, err := gogit.PlainCloneContext(ctx, dir, false, &gogit.CloneOptions{
		URL:           repo.RepoURL,
		ReferenceName: plumbing.NewBranchReferenceName(repo.Branch),
		SingleBranch:  true,
		Depth:         1,
		Auth:          auth,
	})
	if err != nil {
		return fmt.Errorf("clone repo %s: %w", repo.RepoURL, err)
	}
	w, err := r.Worktree()
	if err != nil {
		return fmt.Errorf("open worktree for %s: %w", repo.RepoURL, err)
	}
	if err := w.Checkout(&gogit.CheckoutOptions{Hash: plumbing.NewHash(headSHA)}); err != nil {
		return fmt.Errorf("checkout %s at %s: %w", repo.RepoURL, headSHA, err)
	}
	return nil
}

// cloneRepoAtHead clones the default branch and returns the HEAD commit SHA.
func (s *Syncer) cloneRepoAtHead(ctx context.Context, dir string, repo *store.Repository) (string, error) {
	auth, err := s.deployKeyAuth(repo)
	if err != nil {
		return "", err
	}
	r, err := gogit.PlainCloneContext(ctx, dir, false, &gogit.CloneOptions{
		URL:           repo.RepoURL,
		ReferenceName: plumbing.NewBranchReferenceName(repo.Branch),
		SingleBranch:  true,
		Depth:         1,
		Auth:          auth,
	})
	if err != nil {
		return "", fmt.Errorf("clone repo %s: %w", repo.RepoURL, err)
	}
	ref, err := r.Head()
	if err != nil {
		return "", fmt.Errorf("resolve HEAD: %w", err)
	}
	return ref.Hash().String(), nil
}

// ResolveHeadSHA returns the current HEAD commit SHA of repo's configured
// branch on the remote, without cloning — a cheap ls-remote equivalent the
// periodic reconciler uses to skip a full clone-and-walk FullSync when
// nothing has changed since the last sync (see bytepunx/signet#55).
func (s *Syncer) ResolveHeadSHA(ctx context.Context, repo *store.Repository) (string, error) {
	auth, err := s.deployKeyAuth(repo)
	if err != nil {
		return "", err
	}
	remote := gogit.NewRemote(memory.NewStorage(), &config.RemoteConfig{
		Name: "origin",
		URLs: []string{repo.RepoURL},
	})
	refs, err := remote.ListContext(ctx, &gogit.ListOptions{Auth: auth})
	if err != nil {
		return "", fmt.Errorf("list remote refs for %s: %w", repo.RepoURL, err)
	}
	branchRef := plumbing.NewBranchReferenceName(repo.Branch)
	for _, ref := range refs {
		if ref.Name() == branchRef {
			return ref.Hash().String(), nil
		}
	}
	return "", fmt.Errorf("branch %s not found on remote %s", repo.Branch, repo.RepoURL)
}

// deployKeyAuth decrypts the repo's SSH deploy key and returns go-git auth.
func (s *Syncer) deployKeyAuth(repo *store.Repository) (gogittransport.AuthMethod, error) {
	aad := icrypto.BindAAD(icrypto.AADRepoDeployKey, repo.Name)
	var pemBytes []byte
	if err := s.keys.Use(func(masterKey []byte) error {
		plain, legacy, err := icrypto.DecryptWithFallback(masterKey, repo.EncryptedDeployKey, aad)
		if err != nil {
			return err
		}
		if legacy {
			slog.Warn("deploy key decrypted via legacy unbound fallback; will be re-bound on next signet repo update", "repo", repo.Name)
		}
		pemBytes = plain
		return nil
	}); err != nil {
		return nil, fmt.Errorf("decrypt deploy key: %w", err)
	}
	defer ZeroBytes(pemBytes)

	auth, err := gogitssh.NewPublicKeys("git", pemBytes, "")
	if err != nil {
		return nil, fmt.Errorf("parse deploy key: %w", err)
	}

	// go-git's default (nil HostKeyCallback) tries to load ~/.ssh/known_hosts,
	// which does not exist in this container (no home directory, no shell) —
	// without setting this explicitly, every clone fails before it starts.
	cb, err := s.hostKeyCallback()
	if err != nil {
		return nil, fmt.Errorf("host key verification: %w", err)
	}
	auth.HostKeyCallback = cb

	return auth, nil
}

// SyncConfigFromDir processes every plain YAML file under configPath within an
// already-populated directory. Files at <configPath>/<namespace>/<service>.yaml
// are parsed as nested YAML maps and reconciled via storeConfig's 3-way merge
// (bytepunx/signet#45) against whatever is currently live. repoID attributes
// every written config to that repository. actor attributes every write in
// the audit log — see FullSync's doc comment. force resolves any merge
// conflict by taking git's content outright — see storeConfig's doc comment;
// only ever true for an operator-invoked TriggerSync, never the background
// reconciler or webhook path.
// Returns the number of configs synced, the number that hit an unresolved
// merge conflict, the repo-relative paths of .yaml files that were skipped
// because they didn't match the path-depth convention (see
// SyncResult.Skipped), and any walk error.
//
// This walk never deletes anything (see bytepunx/signet#44) — a config
// missing from the walk is not inferred to have been deleted from the repo;
// use the DeleteConfig admin RPC to remove one explicitly.
func (s *Syncer) SyncConfigFromDir(ctx context.Context, dir, configPath, repoID, actor string, force bool) (count, conflicted int, skipped []string, err error) {
	if configPath == "" {
		return 0, 0, nil, nil
	}
	configDir := filepath.Join(dir, filepath.FromSlash(configPath))
	if _, statErr := os.Stat(configDir); os.IsNotExist(statErr) {
		slog.Debug("config directory not present, skipping config sync", "path", configPath)
		return 0, 0, nil, nil
	}

	walkErr := filepath.WalkDir(configDir, func(path string, d os.DirEntry, walkErr error) error {
		if walkErr != nil || d.IsDir() || !strings.HasSuffix(path, ".yaml") {
			return walkErr
		}
		rel, _ := filepath.Rel(dir, path)
		rel = filepath.ToSlash(rel)

		ns, svc, err := ParseConfigPath(configPath, rel)
		if err != nil {
			// Every file reaching this point is already a .yaml under
			// configDir, so any parse failure here is a path-depth mismatch,
			// not an unrelated file (see bytepunx/signet#22).
			slog.Warn("skipping config file with unrecognised path shape", "path", rel, "err", err)
			skipped = append(skipped, rel)
			return nil //nolint:nilerr // not a valid config path; continue walking rather than abort
		}
		data, err := os.ReadFile(path)
		if err != nil {
			slog.Error("read config file", "path", rel, "err", err)
			return nil
		}
		conflict, err := s.storeConfig(ctx, ns, svc, data, repoID, actor, force)
		if err != nil {
			slog.Error("store config", "path", rel, "err", err)
			return nil
		}
		if conflict {
			conflicted++
			return nil
		}
		count++
		if s.bus != nil {
			s.bus.NotifyService(ns, svc)
			s.bus.NotifyBundle(ns, svc)
		}
		return nil
	})
	if walkErr != nil {
		return 0, 0, nil, fmt.Errorf("walk config dir: %w", walkErr)
	}
	return count, conflicted, skipped, nil
}

// storeConfig parses a plain YAML config file and reconciles it against
// whatever is currently live via a 3-way merge (bytepunx/signet#45), so a
// sync can never silently discard a PatchServiceConfig write that hasn't
// yet been reflected in git — see store.SyncServiceConfig and
// mergeConfigSync's doc comments for the merge contract. force, when true
// (only ever set by an operator-invoked TriggerSync — see its RPC handler),
// resolves a conflict by taking git's content outright instead of leaving
// it unresolved.
//
// Returns whether the reconciliation hit an unresolved conflict, so the
// caller can count it (SyncResult.ConfigsConflicted) and surface it.
func (s *Syncer) storeConfig(ctx context.Context, namespace, service string, data []byte, repoID, actor string, force bool) (conflict bool, err error) {
	var raw interface{}
	if err := yaml.Unmarshal(data, &raw); err != nil {
		return false, fmt.Errorf("parse yaml: %w", err)
	}
	normalized := normalizeForJSON(raw)
	m, ok := normalized.(map[string]interface{})
	if !ok {
		return false, fmt.Errorf("config file must be a YAML mapping, got %T", raw)
	}
	content, err := json.Marshal(m)
	if err != nil {
		return false, fmt.Errorf("marshal json: %w", err)
	}

	merge := mergeConfigSync
	if force {
		merge = func(_, _, git json.RawMessage) (json.RawMessage, bool, error) {
			return git, false, nil
		}
	}

	version, conflict, err := s.store.SyncServiceConfig(ctx, namespace, service, content, repoID, merge)
	if err != nil {
		return false, err
	}
	if conflict {
		s.recordAudit(ctx, actor, "sync_conflict_config", namespace, service, configAuditName)
		return true, nil
	}
	if version == 0 {
		// No-op: git's content was unchanged since the last sync, so
		// nothing was written and nothing to audit.
		return false, nil
	}
	s.recordAudit(ctx, actor, "put_config", namespace, service, configAuditName)
	return false, nil
}

// normalizeForJSON converts yaml.v3-produced values to JSON-safe equivalents.
// yaml.v3 can produce time.Time for unquoted date literals; these are converted
// to RFC3339 strings. All other JSON-compatible types pass through unchanged.
func normalizeForJSON(v interface{}) interface{} {
	switch val := v.(type) {
	case map[string]interface{}:
		out := make(map[string]interface{}, len(val))
		for k, v := range val {
			out[k] = normalizeForJSON(v)
		}
		return out
	case []interface{}:
		out := make([]interface{}, len(val))
		for i, v := range val {
			out[i] = normalizeForJSON(v)
		}
		return out
	case time.Time:
		return val.UTC().Format(time.RFC3339)
	default:
		return val
	}
}

// ZeroBytes overwrites b with zeros to clear sensitive data from memory.
func ZeroBytes(b []byte) {
	for i := range b {
		b[i] = 0
	}
}
