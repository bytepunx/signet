package signet

import (
	"context"
	"crypto"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"crypto/x509/pkix"
	"math/big"
	"net"
	"net/url"
	"sync/atomic"
	"testing"
	"time"

	"github.com/spiffe/go-spiffe/v2/bundle/x509bundle"
	"github.com/spiffe/go-spiffe/v2/spiffegrpc/grpccredentials"
	"github.com/spiffe/go-spiffe/v2/spiffeid"
	"github.com/spiffe/go-spiffe/v2/spiffetls/tlsconfig"
	"github.com/spiffe/go-spiffe/v2/svid/x509svid"
	"google.golang.org/grpc"
	"google.golang.org/grpc/backoff"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/health"
	healthpb "google.golang.org/grpc/health/grpc_health_v1"
	"google.golang.org/grpc/status"
)

type testCA struct {
	cert *x509.Certificate
	key  crypto.Signer
}

func newTestCA(t *testing.T) testCA {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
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
	if err != nil {
		t.Fatal(err)
	}
	cert, err := x509.ParseCertificate(der)
	if err != nil {
		t.Fatal(err)
	}
	return testCA{cert: cert, key: key}
}

// issue returns an SVID for id that is valid from an hour ago until notAfter.
func (ca testCA) issue(t *testing.T, id spiffeid.ID, notAfter time.Time) *x509svid.SVID {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	tmpl := &x509.Certificate{
		SerialNumber: big.NewInt(2),
		Subject:      pkix.Name{CommonName: id.String()},
		URIs:         []*url.URL{id.URL()},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     notAfter,
		KeyUsage:     x509.KeyUsageDigitalSignature | x509.KeyUsageKeyEncipherment,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth, x509.ExtKeyUsageClientAuth},
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, ca.cert, &key.PublicKey, ca.key)
	if err != nil {
		t.Fatal(err)
	}
	cert, err := x509.ParseCertificate(der)
	if err != nil {
		t.Fatal(err)
	}
	return &x509svid.SVID{ID: id, Certificates: []*x509.Certificate{cert}, PrivateKey: key}
}

// rotatingSVID is an SVID source whose SVID a test replaces, as SPIRE does.
type rotatingSVID struct{ current atomic.Pointer[x509svid.SVID] }

func (r *rotatingSVID) GetX509SVID() (*x509svid.SVID, error) { return r.current.Load(), nil }

// expiryRig is a health server that presents a certificate of the test's
// choosing, and a client channel made with newExpiringCredentials from a
// source of the test's choosing.
type expiryRig struct {
	ca       testCA
	serverID spiffeid.ID
	server   *rotatingSVID
	client   *rotatingSVID
	health   *health.Server
	conn     *grpc.ClientConn
}

func newExpiryRig(t *testing.T, serverNotAfter, clientNotAfter time.Time) *expiryRig {
	t.Helper()
	td := spiffeid.RequireTrustDomainFromString("example.org")
	r := &expiryRig{
		ca:       newTestCA(t),
		serverID: spiffeid.RequireFromPath(td, "/signet"),
		server:   &rotatingSVID{},
		client:   &rotatingSVID{},
		health:   health.NewServer(),
	}
	r.server.current.Store(r.ca.issue(t, r.serverID, serverNotAfter))
	r.client.current.Store(r.ca.issue(t, spiffeid.RequireFromPath(td, "/workload"), clientNotAfter))
	bundle := x509bundle.FromX509Authorities(td, []*x509.Certificate{r.ca.cert})

	srv := grpc.NewServer(grpc.Creds(grpccredentials.MTLSServerCredentials(r.server, bundle, tlsconfig.AuthorizeMemberOf(td))))
	healthpb.RegisterHealthServer(srv, r.health)
	lis, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	go srv.Serve(lis) //nolint:errcheck
	t.Cleanup(srv.Stop)

	conn, err := grpc.NewClient(lis.Addr().String(),
		grpc.WithTransportCredentials(newExpiringCredentials(r.client, bundle, tlsconfig.AuthorizeID(r.serverID))),
		grpc.WithConnectParams(grpc.ConnectParams{Backoff: backoff.Config{BaseDelay: 100 * time.Millisecond, MaxDelay: 200 * time.Millisecond}, MinConnectTimeout: 5 * time.Second}))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { conn.Close() })
	r.conn = conn
	return r
}

func (r *expiryRig) check(t *testing.T, opts ...grpc.CallOption) error {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	_, err := healthpb.NewHealthClient(r.conn).Check(ctx, &healthpb.HealthCheckRequest{}, opts...)
	return err
}

// event is what a health watch delivered, and when.
type event struct {
	at  time.Time
	err error
}

// watch opens a health watch and sends everything it delivers, ending with the
// error that ended it.
func (r *expiryRig) watch(t *testing.T) <-chan event {
	t.Helper()
	ctx, cancel := context.WithCancel(context.Background())
	t.Cleanup(cancel)
	stream, err := healthpb.NewHealthClient(r.conn).Watch(ctx, &healthpb.HealthCheckRequest{})
	if err != nil {
		t.Fatal(err)
	}
	events := make(chan event, 1024)
	go func() {
		for {
			_, err := stream.Recv()
			events <- event{at: time.Now(), err: err}
			if err != nil {
				return
			}
		}
	}()
	return events
}

// TestConnectionEndsBeforeServerCertificateExpires holds a unary channel and a
// watch across the expiry of the server's certificate, with the client's SVID
// valid for a day: both end with UNAVAILABLE a second before the expiry, nothing
// is delivered after it, and the same channel connects again once the server
// presents a new certificate.
func TestConnectionEndsBeforeServerCertificateExpires(t *testing.T) {
	// Without the expiring credentials the watch below goes on delivering after
	// serverEnd, and the test times out waiting for it to end.
	r := newExpiryRig(t, time.Now().Add(4*time.Second), time.Now().Add(24*time.Hour))
	serverEnd := r.server.current.Load().Certificates[0].NotAfter
	cutAt := serverEnd.Add(-expiryMargin)

	if err := r.check(t); err != nil {
		t.Fatalf("a call before the expiry failed: %v", err)
	}
	events := r.watch(t)

	// The server sends a message every 50ms for as long as the watch is open.
	stop := make(chan struct{})
	defer close(stop)
	go func() {
		for i := 0; ; i++ {
			status := healthpb.HealthCheckResponse_SERVING
			if i%2 == 1 {
				status = healthpb.HealthCheckResponse_NOT_SERVING
			}
			r.health.SetServingStatus("", status)
			select {
			case <-stop:
				return
			case <-time.After(50 * time.Millisecond):
			}
		}
	}()

	delivered := 0
	deadline := time.After(time.Until(serverEnd) + 5*time.Second)
loop:
	for {
		select {
		case ev := <-events:
			if ev.err == nil {
				delivered++
				if ev.at.After(serverEnd) {
					t.Fatalf("a message was delivered at %s, after the certificate expired at %s", ev.at, serverEnd)
				}
				continue
			}
			if code := status.Code(ev.err); code != codes.Unavailable {
				t.Fatalf("the watch ended with %v, want UNAVAILABLE", ev.err)
			}
			if ev.at.Before(cutAt.Add(-100 * time.Millisecond)) {
				t.Fatalf("the watch ended at %s, before %s", ev.at, cutAt)
			}
			if ev.at.After(cutAt.Add(500 * time.Millisecond)) {
				t.Fatalf("the watch ended at %s, later than %s", ev.at, cutAt)
			}
			break loop
		case <-deadline:
			t.Fatalf("the watch was still open after the server certificate expired at %s", serverEnd)
		}
	}
	if delivered == 0 {
		t.Fatal("the watch delivered nothing before it ended")
	}

	// The server's certificate is still valid for another second, but a
	// connection made now would end already: the call is refused.
	if time.Now().Before(serverEnd) {
		if code := status.Code(r.check(t)); code != codes.Unavailable {
			t.Fatalf("a call in the last second of the certificate: %v, want UNAVAILABLE", code)
		}
	}
	time.Sleep(time.Until(serverEnd) + 100*time.Millisecond)
	if code := status.Code(r.check(t)); code != codes.Unavailable {
		t.Fatalf("a call after the certificate expired: %v, want UNAVAILABLE", code)
	}

	// The same channel takes the server's new certificate.
	r.server.current.Store(r.ca.issue(t, r.serverID, time.Now().Add(24*time.Hour)))
	if err := r.check(t, grpc.WaitForReady(true)); err != nil {
		t.Fatalf("a call after the server presented a new certificate failed: %v", err)
	}
	if ev := <-r.watch(t); ev.err != nil {
		t.Fatalf("a watch on the new connection failed: %v", ev.err)
	}
}

// TestHandshakeRefusedWithExpiringSVID makes no handshake with an SVID that
// expires within the margin, and the same channel connects once the source has
// a new SVID.
func TestHandshakeRefusedWithExpiringSVID(t *testing.T) {
	r := newExpiryRig(t, time.Now().Add(time.Hour), time.Now().Add(expiryMargin/2))
	if code := status.Code(r.check(t)); code != codes.Unavailable {
		t.Fatalf("a call with an SVID that expires in half a second: %v, want UNAVAILABLE", code)
	}
	r.client.current.Store(r.ca.issue(t, spiffeid.RequireFromPath(spiffeid.RequireTrustDomainFromString("example.org"), "/workload"), time.Now().Add(time.Hour)))
	if err := r.check(t, grpc.WaitForReady(true)); err != nil {
		t.Fatalf("a call with a new SVID failed: %v", err)
	}
}

func TestValidUntil(t *testing.T) {
	at := func(s int) *x509.Certificate { return &x509.Certificate{NotAfter: time.Unix(int64(s), 0)} }
	chains := [][]*x509.Certificate{
		{at(10), at(50), at(90)}, // ends at 10
		{at(40), at(30), at(90)}, // ends at 30: the intermediate is the first to expire
	}
	if got, want := validUntil(chains), time.Unix(30, 0); !got.Equal(want) {
		t.Errorf("validUntil = %v, want %v", got, want)
	}
	if got := validUntil(nil); !got.IsZero() {
		t.Errorf("validUntil(nil) = %v, want zero", got)
	}
}
