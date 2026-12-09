package api

import (
	"cmp"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"slices"

	"github.com/bytepunx/signet/server/internal/store"
)

// bundleRevision returns an opaque identifier of what GetServiceBundle would
// return for (namespace, service) now, decrypting nothing (ADR-0006).
func (s *SecretsServer) bundleRevision(ctx context.Context, namespace, service string) (string, error) {
	config, _, err := s.store.GetServiceConfig(ctx, namespace, service)
	if errors.Is(err, store.ErrNotFound) {
		config = nil
	} else if err != nil {
		return "", fmt.Errorf("read config of %s/%s for its bundle revision: %w", namespace, service, err)
	}
	secrets, err := s.store.FetchServiceSecrets(ctx, namespace, service)
	if err != nil {
		return "", fmt.Errorf("read secrets of %s/%s for its bundle revision: %w", namespace, service, err)
	}
	return revisionOf(config, secrets)
}

// revisionOf hashes a config document (nil when there is none) with the name,
// version, and creation time of each secret. The ciphertext and wrapped key are
// left out, so re-encrypting a secret in place does not read as a change. The
// creation time tells a secret that was deleted and written again, whose version
// starts over, from the one before.
func revisionOf(config json.RawMessage, secrets []store.Secret) (string, error) {
	type secretStamp struct {
		Name          string
		Version       int
		CreatedMicros int64
	}
	stamps := make([]secretStamp, 0, len(secrets))
	for _, sec := range secrets {
		stamps = append(stamps, secretStamp{sec.Name, sec.Version, sec.CreatedAt.UnixMicro()})
	}
	slices.SortFunc(stamps, func(a, b secretStamp) int { return cmp.Compare(a.Name, b.Name) })

	// JSON keeps the fields apart, so no two bundles encode alike.
	encoded, err := json.Marshal(struct {
		Config  json.RawMessage
		Secrets []secretStamp
	}{config, stamps})
	if err != nil {
		return "", fmt.Errorf("encode bundle revision: %w", err)
	}
	sum := sha256.Sum256(encoded)
	return hex.EncodeToString(sum[:]), nil
}
