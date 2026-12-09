package api

import (
	"context"
	"encoding/json"
	"errors"
	"testing"
	"time"

	signetv1 "github.com/bytepunx/signet/server/gen/signet/v1"
	"github.com/bytepunx/signet/server/internal/store"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// openBundleWatch runs WatchServiceBundle for ns/svc until the returned stop is
// called, which waits for the handler to return.
func openBundleWatch(t *testing.T, srv *SecretsServer) (*fakeBundleStream, func()) {
	t.Helper()
	ctx, cancel := context.WithCancel(spiffeCtx("spiffe://example.org/workload"))
	stream := newFakeBundleStream(ctx)
	done := make(chan error, 1)
	go func() {
		done <- srv.WatchServiceBundle(&signetv1.WatchServiceBundleRequest{Namespace: "ns", Service: "svc"}, stream)
	}()
	stop := func() {
		cancel()
		select {
		case <-done:
			done <- nil // a second stop returns at once
		case <-time.After(2 * time.Second):
			t.Error("watch did not end when its context was cancelled")
		}
	}
	t.Cleanup(stop)
	return stream, stop
}

func nextBundleEvent(t *testing.T, stream *fakeBundleStream) *signetv1.WatchServiceBundleResponse {
	t.Helper()
	select {
	case msg := <-stream.sends:
		return msg
	case <-time.After(2 * time.Second):
		t.Fatal("timed out waiting for a bundle watch message")
		return nil
	}
}

func bundleWatchServer(fetcher secretFetcher, bus *Bus, rec auditRecorder) *SecretsServer {
	return NewSecretsServer(fetcher, &fakeKeyUnwrapper{}, &fakeChecker{}, rec, bus, NewLockManager(&fakeLockStore{}), false)
}

// storedSecret is a secret row as the store returns it. Its payload is not
// valid ciphertext, so a revision that tried to decrypt it would fail.
func storedSecret(name string, version int, created time.Time) store.Secret {
	return store.Secret{
		Namespace: "ns", Service: "svc", Name: name, Version: version,
		EncryptedDEK: []byte("dek"), Ciphertext: []byte("ciphertext"),
		CreatedAt: created, UpdatedAt: created,
	}
}

var writtenAt = time.Date(2026, 12, 1, 10, 0, 0, 123456000, time.UTC)

// The case of I-0048: the bundle changes while no watch is open.
func TestWatchServiceBundle_ChangeWhileNoWatchWasOpenShowsInTheNextRevision(t *testing.T) {
	fetcher := &bundleFetcher{secrets: []store.Secret{storedSecret("db", 1, writtenAt)}}
	bus := NewBus()
	srv := bundleWatchServer(fetcher, bus, &fakeRecorder{})

	first, stop := openBundleWatch(t, srv)
	before := nextBundleEvent(t, first)
	stop()
	assert.Equal(t, signetv1.WatchServiceBundleResponse_EVENT_TYPE_CURRENT, before.EventType)
	assert.Equal(t, "ns", before.Namespace)
	assert.Equal(t, "svc", before.Service)
	require.NotEmpty(t, before.Revision)

	fetcher.secrets = []store.Secret{storedSecret("db", 2, writtenAt.Add(time.Hour))}
	bus.NotifyBundle("ns", "svc") // nobody is listening

	second, _ := openBundleWatch(t, srv)
	after := nextBundleEvent(t, second)
	assert.Equal(t, signetv1.WatchServiceBundleResponse_EVENT_TYPE_CURRENT, after.EventType)
	require.NotEmpty(t, after.Revision)
	assert.NotEqual(t, before.Revision, after.Revision)
}

func TestWatchServiceBundle_UnchangedBundleKeepsItsRevision(t *testing.T) {
	fetcher := &bundleFetcher{
		config: json.RawMessage(`{"port":8080}`), version: 1,
		secrets: []store.Secret{storedSecret("db", 1, writtenAt)},
	}
	rec := &fakeRecorder{}
	srv := bundleWatchServer(fetcher, NewBus(), rec)

	first, stopFirst := openBundleWatch(t, srv)
	one := nextBundleEvent(t, first)
	stopFirst()
	second, stopSecond := openBundleWatch(t, srv)
	two := nextBundleEvent(t, second)
	stopSecond()

	require.NotEmpty(t, one.Revision)
	assert.Equal(t, one.Revision, two.Revision)
	assert.Len(t, rec.entries, 2, "one audit entry per watch, none for the revision")
}

func TestWatchServiceBundle_ChangeCarriesTheNewRevision(t *testing.T) {
	fetcher := &bundleFetcher{config: json.RawMessage(`{"port":8080}`), version: 1}
	bus := NewBus()
	srv := bundleWatchServer(fetcher, bus, &fakeRecorder{})

	stream, _ := openBundleWatch(t, srv)
	current := nextBundleEvent(t, stream)

	fetcher.config = json.RawMessage(`{"port":9090}`)
	bus.NotifyBundle("ns", "svc")
	changed := nextBundleEvent(t, stream)

	assert.Equal(t, signetv1.WatchServiceBundleResponse_EVENT_TYPE_CHANGED, changed.EventType)
	require.NotEmpty(t, changed.Revision)
	assert.NotEqual(t, current.Revision, changed.Revision)
}

func TestWatchServiceBundle_UnreadableRevisionAtOpenEndsTheStream(t *testing.T) {
	down := errors.New("database down")
	for name, fetcher := range map[string]*bundleFetcher{
		"secrets": {err: down},
		"config":  {config: json.RawMessage(`{}`), err: down},
	} {
		t.Run(name, func(t *testing.T) {
			srv := bundleWatchServer(fetcher, NewBus(), &fakeRecorder{})
			stream := newFakeBundleStream(spiffeCtx("spiffe://example.org/workload"))

			err := srv.WatchServiceBundle(&signetv1.WatchServiceBundleRequest{Namespace: "ns", Service: "svc"}, stream)

			assert.Equal(t, codes.Unavailable, status.Code(err))
			assert.Empty(t, stream.sends)
		})
	}
}

func TestWatchServiceBundle_UnreadableRevisionForAChangeStillReportsIt(t *testing.T) {
	fetcher := &bundleFetcher{}
	bus := NewBus()
	srv := bundleWatchServer(fetcher, bus, &fakeRecorder{})

	stream, _ := openBundleWatch(t, srv)
	nextBundleEvent(t, stream)

	fetcher.err = errors.New("database down")
	bus.NotifyBundle("ns", "svc")
	changed := nextBundleEvent(t, stream)

	assert.Equal(t, signetv1.WatchServiceBundleResponse_EVENT_TYPE_CHANGED, changed.EventType)
	assert.Empty(t, changed.Revision)
}

func TestRevisionOf(t *testing.T) {
	config := json.RawMessage(`{"port":8080}`)
	secrets := []store.Secret{storedSecret("api", 3, writtenAt), storedSecret("db", 1, writtenAt)}
	revision := func(t *testing.T, config json.RawMessage, secrets ...store.Secret) string {
		t.Helper()
		got, err := revisionOf(config, secrets)
		require.NoError(t, err)
		return got
	}
	base := revision(t, config, secrets...)

	t.Run("same bundle", func(t *testing.T) {
		elsewhere := storedSecret("api", 3, writtenAt.In(time.FixedZone("east", 5*3600)))
		assert.Equal(t, base, revision(t, json.RawMessage(`{ "port": 8080 }`), secrets[1], elsewhere),
			"spacing, row order, and time zone are not content")
	})

	t.Run("a secret re-encrypted in place", func(t *testing.T) {
		rewrapped := secrets[1]
		rewrapped.EncryptedDEK, rewrapped.Ciphertext = []byte("other dek"), []byte("other ciphertext")
		rewrapped.KEKID = "kek-2"
		rewrapped.UpdatedAt = writtenAt.Add(time.Hour)
		assert.Equal(t, base, revision(t, config, secrets[0], rewrapped))
	})

	for name, got := range map[string]string{
		"another config":     revision(t, json.RawMessage(`{"port":9090}`), secrets...),
		"no config":          revision(t, nil, secrets...),
		"a new version":      revision(t, config, secrets[0], storedSecret("db", 2, writtenAt)),
		"deleted and remade": revision(t, config, secrets[0], storedSecret("db", 1, writtenAt.Add(time.Microsecond))),
		"a renamed secret":   revision(t, config, secrets[0], storedSecret("cache", 1, writtenAt)),
		"a secret gone":      revision(t, config, secrets[0]),
	} {
		t.Run(name, func(t *testing.T) { assert.NotEqual(t, base, got) })
	}
}
