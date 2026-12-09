package server

import (
	"context"
	"crypto"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/json"
	"io"
	"math/big"
	"net"
	"net/url"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	adminv1 "github.com/bytepunx/signet/server/gen/admin/v1"
	signetv1 "github.com/bytepunx/signet/server/gen/signet/v1"
	"github.com/bytepunx/signet/server/internal/api"
	"github.com/bytepunx/signet/server/internal/audit"
	"github.com/bytepunx/signet/server/internal/store"
	"github.com/spiffe/go-spiffe/v2/bundle/x509bundle"
	"github.com/spiffe/go-spiffe/v2/spiffegrpc/grpccredentials"
	"github.com/spiffe/go-spiffe/v2/spiffeid"
	"github.com/spiffe/go-spiffe/v2/spiffetls/tlsconfig"
	"github.com/spiffe/go-spiffe/v2/svid/x509svid"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"google.golang.org/grpc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// --- certificates ---

type testCA struct {
	cert *x509.Certificate
	key  crypto.Signer
}

func newTestCA(t *testing.T) testCA {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	require.NoError(t, err)
	tmpl := &x509.Certificate{
		SerialNumber:          big.NewInt(1),
		Subject:               pkix.Name{CommonName: "test-ca"},
		NotBefore:             time.Now().Add(-time.Hour),
		NotAfter:              time.Now().Add(24 * time.Hour),
		IsCA:                  true,
		KeyUsage:              x509.KeyUsageCertSign | x509.KeyUsageDigitalSignature,
		BasicConstraintsValid: true,
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, tmpl, &key.PublicKey, key)
	require.NoError(t, err)
	cert, err := x509.ParseCertificate(der)
	require.NoError(t, err)
	return testCA{cert: cert, key: key}
}

func (ca testCA) issue(t *testing.T, id spiffeid.ID, notAfter time.Time) *x509svid.SVID {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	require.NoError(t, err)
	tmpl := &x509.Certificate{
		SerialNumber: big.NewInt(2),
		Subject:      pkix.Name{CommonName: id.String()},
		URIs:         []*url.URL{id.URL()},
		NotBefore:    time.Now().Add(-time.Minute),
		NotAfter:     notAfter,
		KeyUsage:     x509.KeyUsageDigitalSignature | x509.KeyUsageKeyEncipherment,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth, x509.ExtKeyUsageClientAuth},
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, ca.cert, &key.PublicKey, ca.key)
	require.NoError(t, err)
	cert, err := x509.ParseCertificate(der)
	require.NoError(t, err)
	return &x509svid.SVID{ID: id, Certificates: []*x509.Certificate{cert}, PrivateKey: key}
}

// rotatingSVID is an SVID source whose SVID a test replaces, as SPIRE does.
type rotatingSVID struct{ current atomic.Pointer[x509svid.SVID] }

func (r *rotatingSVID) GetX509SVID() (*x509svid.SVID, error) { return r.current.Load(), nil }

// --- handler dependencies ---

// countingSecrets is the real SecretsServer, with a GetSecret that only counts
// the calls that reach it.
type countingSecrets struct {
	*api.SecretsServer
	gets atomic.Int32
}

func (s *countingSecrets) GetSecret(context.Context, *signetv1.GetSecretRequest) (*signetv1.GetSecretResponse, error) {
	s.gets.Add(1)
	return &signetv1.GetSecretResponse{}, nil
}

// emptyStore holds no config and no secrets: enough for a bundle watch to read
// the revision it opens with.
type emptyStore struct{}

func (emptyStore) GetSecret(context.Context, string, string, string) (*store.Secret, error) {
	return nil, store.ErrNotFound
}

func (emptyStore) GetServiceConfig(context.Context, string, string) (json.RawMessage, int, error) {
	return nil, 0, store.ErrNotFound
}

func (emptyStore) FetchServiceSecrets(context.Context, string, string) ([]store.Secret, error) {
	return nil, nil
}

func (emptyStore) GetKEKByID(context.Context, string) (*store.KEK, error) {
	return nil, store.ErrNotFound
}

type allowAll struct{}

func (allowAll) Allow(context.Context, string, string, string, string, string) error { return nil }

type discardAudit struct{}

func (discardAudit) Record(context.Context, audit.Entry) error { return nil }

type memLocks struct {
	mu   sync.Mutex
	held map[string]string
}

func (m *memLocks) TryAcquireLock(_ context.Context, ns, svc, token string, _ time.Time) (bool, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.held[ns+"/"+svc] != "" {
		return false, nil
	}
	m.held[ns+"/"+svc] = token
	return true, nil
}

func (m *memLocks) HeartbeatLock(_ context.Context, _, _, _ string, expiresAt time.Time) (time.Time, error) {
	return expiresAt, nil
}

func (m *memLocks) ReleaseLock(_ context.Context, ns, svc, token string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.held[ns+"/"+svc] == token {
		delete(m.held, ns+"/"+svc)
	}
	return nil
}

func (m *memLocks) SweepExpiredLocks(context.Context) ([]store.LockKey, error) { return nil, nil }

type nopSealer struct{}

func (nopSealer) Seal() {}

// --- client ---

type testClient struct {
	signetv1.SecretsServiceClient
	svid  rotatingSVID
	dials atomic.Int32
}

func dialWorkload(t *testing.T, addr string, bundle x509bundle.Source, serverID spiffeid.ID, svid *x509svid.SVID) *testClient {
	t.Helper()
	c := &testClient{}
	c.svid.current.Store(svid)
	conn, err := grpc.NewClient("passthrough:///"+addr,
		grpc.WithTransportCredentials(grpccredentials.MTLSClientCredentials(&c.svid, bundle, tlsconfig.AuthorizeID(serverID))),
		grpc.WithContextDialer(func(ctx context.Context, addr string) (net.Conn, error) {
			c.dials.Add(1)
			return (&net.Dialer{}).DialContext(ctx, "tcp", addr)
		}),
	)
	require.NoError(t, err)
	t.Cleanup(func() { _ = conn.Close() })
	c.SecretsServiceClient = signetv1.NewSecretsServiceClient(conn)
	return c
}

func (c *testClient) get(ctx context.Context, opts ...grpc.CallOption) error {
	_, err := c.GetSecret(ctx, &signetv1.GetSecretRequest{Namespace: "prod", Service: "api", Name: "k"}, opts...)
	return err
}

// --- the workload listener across a client certificate's expiry ---

func TestWorkloadConnectionEndsAtClientCertificateExpiry(t *testing.T) {
	ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
	defer cancel()

	td := spiffeid.RequireTrustDomainFromString("test.example.org")
	serverID := spiffeid.RequireFromString("spiffe://test.example.org/ns/signet/sa/signetd")
	shortID := spiffeid.RequireFromString("spiffe://test.example.org/ns/prod/sa/api")
	longID := spiffeid.RequireFromString("spiffe://test.example.org/ns/prod/sa/worker")
	ca := newTestCA(t)
	bundle := x509bundle.FromX509Authorities(td, []*x509.Certificate{ca.cert})

	bus := api.NewBus()
	secrets := &countingSecrets{SecretsServer: api.NewSecretsServer(
		emptyStore{}, nil, allowAll{}, discardAudit{}, bus,
		api.NewLockManager(&memLocks{held: map[string]string{}}), true)}
	creds := MTLSCredentials(ca.issue(t, serverID, time.Now().Add(time.Hour)), bundle, tlsconfig.AuthorizeMemberOf(td))
	srv, err := New(
		Config{WorkloadAddr: "127.0.0.1:0", AdminAddr: "127.0.0.1:0", DrainTimeout: time.Second},
		creds, secrets, adminv1.UnimplementedAdminServiceServer{}, adminv1.UnimplementedGitOpsServiceServer{}, nil, nopSealer{})
	require.NoError(t, err)
	runCtx, stop := context.WithCancel(context.Background())
	done := make(chan error, 1)
	go func() { done <- srv.Run(runCtx) }()
	t.Cleanup(func() { stop(); <-done })

	// A certificate carries whole seconds: this one has three to four left.
	notAfter := time.Now().Truncate(time.Second).Add(4 * time.Second)
	addr := srv.WorkloadAddr().String()
	short := dialWorkload(t, addr, bundle, serverID, ca.issue(t, shortID, notAfter))
	long := dialWorkload(t, addr, bundle, serverID, ca.issue(t, longID, time.Now().Add(time.Hour)))

	require.NoError(t, short.get(ctx))
	require.NoError(t, long.get(ctx))

	watchReq := &signetv1.WatchServiceBundleRequest{Namespace: "prod", Service: "api"}
	shortWatch, err := short.WatchServiceBundle(ctx, watchReq)
	require.NoError(t, err)
	longWatch, err := long.WatchServiceBundle(ctx, watchReq)
	require.NoError(t, err)
	for _, watch := range []grpc.ServerStreamingClient[signetv1.WatchServiceBundleResponse]{shortWatch, longWatch} {
		opened, err := watch.Recv()
		require.NoError(t, err)
		require.Equal(t, signetv1.WatchServiceBundleResponse_EVENT_TYPE_CURRENT, opened.EventType)
	}

	lockReq := &signetv1.AcquireRestartLockRequest{Namespace: "prod", Service: "api", TtlSeconds: 60}
	holder, err := short.AcquireRestartLock(ctx)
	require.NoError(t, err)
	require.NoError(t, holder.Send(lockReq))
	granted, err := holder.Recv()
	require.NoError(t, err)
	require.Equal(t, signetv1.AcquireRestartLockResponse_MESSAGE_TYPE_ACQUIRED, granted.MessageType)

	waiter, err := long.AcquireRestartLock(ctx)
	require.NoError(t, err)
	require.NoError(t, waiter.Send(lockReq))
	queued, err := waiter.Recv()
	require.NoError(t, err)
	require.Equal(t, signetv1.AcquireRestartLockResponse_MESSAGE_TYPE_QUEUE_POSITION, queued.MessageType)

	type ended struct {
		at  time.Time
		err error
	}
	end := func(recv func() error) <-chan ended {
		ch := make(chan ended, 1)
		go func() {
			err := recv()
			ch <- ended{time.Now(), err}
		}()
		return ch
	}
	watchEnd := end(func() error { _, err := shortWatch.Recv(); return err })
	lockEnd := end(func() error { _, err := holder.Recv(); return err })

	time.Sleep(time.Until(notAfter.Add(500 * time.Millisecond)))

	served := secrets.gets.Load()
	err = short.get(ctx)
	require.Equal(t, codes.Unavailable, status.Code(err), "a call after the certificate expired: %v", err)
	require.Equal(t, served, secrets.gets.Load(), "a call after the certificate expired reached its handler")

	for name, ch := range map[string]<-chan ended{"watch stream": watchEnd, "held restart lock": lockEnd} {
		select {
		case got := <-ch:
			assert.Equal(t, codes.Unavailable, status.Code(got.err), "%s: %v", name, got.err)
			assert.False(t, got.at.Before(notAfter), "%s ended before the certificate expired", name)
			assert.WithinDuration(t, notAfter, got.at, 2*time.Second, "%s", name)
		case <-time.After(2 * time.Second):
			t.Fatalf("%s is still open after the certificate expired", name)
		}
	}

	// The lock the expired connection held passes to the waiter.
	next, err := waiter.Recv()
	require.NoError(t, err)
	assert.Equal(t, signetv1.AcquireRestartLockResponse_MESSAGE_TYPE_ACQUIRED, next.MessageType)

	// A connection whose certificate is still valid is left open.
	require.NoError(t, long.get(ctx))
	bus.NotifyBundle("prod", "api")
	_, err = longWatch.Recv()
	require.NoError(t, err)
	assert.EqualValues(t, 1, long.dials.Load(), "the unexpired connection was dialed again")

	// A client with a new SVID connects again and is served.
	short.svid.current.Store(ca.issue(t, shortID, time.Now().Add(time.Hour)))
	require.NoError(t, short.get(ctx, grpc.WaitForReady(true)))
}

// --- the parts ---

func TestValidUntil(t *testing.T) {
	at := func(hours ...int) []*x509.Certificate {
		var chain []*x509.Certificate
		for _, h := range hours {
			chain = append(chain, &x509.Certificate{NotAfter: time.Unix(0, 0).Add(time.Duration(h) * time.Hour)})
		}
		return chain
	}
	hour := func(h int) time.Time { return time.Unix(0, 0).Add(time.Duration(h) * time.Hour) }

	assert.Equal(t, hour(1), validUntil([][]*x509.Certificate{at(1, 5, 9)}), "the leaf expires first")
	assert.Equal(t, hour(2), validUntil([][]*x509.Certificate{at(5, 2, 9)}), "an intermediate expires first")
	assert.Equal(t, hour(4), validUntil([][]*x509.Certificate{at(5, 2), at(5, 4)}), "the chain that lasts longest")
	assert.True(t, validUntil(nil).IsZero())
}

// A host that was suspended, or whose clock was set forward, passes the expiry
// before the timer fires. Setting the expiry back under a running timer does the
// same.
func TestExpiringConnCarriesNothingBeforeItsTimerFires(t *testing.T) {
	pipe := func() (*expiringConn, net.Conn) {
		near, far := net.Pipe()
		c := newExpiringConn(near, near, "spiffe://test.example.org/x", time.Now().Add(time.Hour))
		t.Cleanup(func() { _ = c.Close(); _ = far.Close() })
		return c, far
	}

	t.Run("write", func(t *testing.T) {
		c, far := pipe()
		c.expiry = time.Now().Add(-time.Second)
		n, err := c.Write([]byte("secret"))
		assert.Zero(t, n)
		assert.ErrorIs(t, err, errClientCertificateExpired)
		_, err = far.Read(make([]byte, 8))
		assert.ErrorIs(t, err, io.EOF, "the connection is closed")
	})

	t.Run("read", func(t *testing.T) {
		c, far := pipe()
		c.expiry = time.Now().Add(-time.Second)
		go func() { _, _ = far.Write([]byte("request")) }()
		n, err := c.Read(make([]byte, 8))
		assert.Zero(t, n)
		assert.ErrorIs(t, err, errClientCertificateExpired)
	})
}
