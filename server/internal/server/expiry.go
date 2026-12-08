package server

// A workload connection lasts no longer than the client certificate it was
// authenticated with (ADR-0004). TLS checks that certificate at the handshake
// only, so the connection itself is given the certificate's expiry.

import (
	"crypto/x509"
	"errors"
	"log/slog"
	"net"
	"sync"
	"time"

	"github.com/spiffe/go-spiffe/v2/bundle/x509bundle"
	grpccredentials "github.com/spiffe/go-spiffe/v2/spiffegrpc/grpccredentials"
	"github.com/spiffe/go-spiffe/v2/spiffeid"
	"github.com/spiffe/go-spiffe/v2/spiffetls/tlsconfig"
	"github.com/spiffe/go-spiffe/v2/svid/x509svid"
	"google.golang.org/grpc/credentials"
)

var errClientCertificateExpired = errors.New("client certificate expired")

// MTLSCredentials returns go-spiffe's mutual-TLS server credentials on
// connections that are closed when the client's certificate expires.
func MTLSCredentials(svid x509svid.Source, bundle x509bundle.Source, authorize tlsconfig.Authorizer) credentials.TransportCredentials {
	return &expiringCredentials{
		TransportCredentials: grpccredentials.MTLSServerCredentials(svid, bundle, authorize),
		svid:                 svid,
		bundle:               bundle,
		authorize:            authorize,
	}
}

type expiringCredentials struct {
	credentials.TransportCredentials
	svid      x509svid.Source
	bundle    x509bundle.Source
	authorize tlsconfig.Authorizer
}

// ServerHandshake authenticates the client and bounds the connection by the
// expiry of the certificate it presented.
func (c *expiringCredentials) ServerHandshake(raw net.Conn) (net.Conn, credentials.AuthInfo, error) {
	var (
		peerID spiffeid.ID
		expiry time.Time
	)
	// A configuration per handshake ties what the authorizer sees to this
	// connection. It also has its own session ticket keys, so no handshake is
	// resumed without the authorizer.
	handshake := grpccredentials.MTLSServerCredentials(c.svid, c.bundle,
		func(id spiffeid.ID, chains [][]*x509.Certificate) error {
			if err := c.authorize(id, chains); err != nil {
				return err
			}
			peerID, expiry = id, validUntil(chains)
			return nil
		})
	conn, info, err := handshake.ServerHandshake(raw)
	if err != nil {
		return nil, nil, err
	}
	if expiry.IsZero() {
		_ = conn.Close()
		return nil, nil, errors.New("server: handshake ended with no verified client certificate")
	}
	return newExpiringConn(conn, raw, peerID.String(), expiry), info, nil
}

// Clone keeps the expiry, which the embedded credentials' Clone would drop.
func (c *expiringCredentials) Clone() credentials.TransportCredentials {
	clone := *c
	return &clone
}

// validUntil returns when the last of the verified chains stops being valid: a
// chain stops with the first of its certificates to expire.
func validUntil(chains [][]*x509.Certificate) time.Time {
	var latest time.Time
	for _, chain := range chains {
		var earliest time.Time
		for i, cert := range chain {
			if i == 0 || cert.NotAfter.Before(earliest) {
				earliest = cert.NotAfter
			}
		}
		if earliest.After(latest) {
			latest = earliest
		}
	}
	return latest
}

// expiringConn is a connection that carries nothing after expiry. A timer closes
// it then. Read and Write check the wall clock as well, because the timer runs
// on the monotonic clock, which a suspended or re-set host leaves behind.
type expiringConn struct {
	net.Conn          // the TLS connection gRPC reads and writes
	raw      net.Conn // the connection beneath it, closed without a TLS goodbye
	peerID   string
	expiry   time.Time
	timer    *time.Timer
	cutOnce  sync.Once
}

func newExpiringConn(conn, raw net.Conn, peerID string, expiry time.Time) *expiringConn {
	c := &expiringConn{Conn: conn, raw: raw, peerID: peerID, expiry: expiry}
	c.timer = time.AfterFunc(time.Until(expiry), c.cut)
	return c
}

func (c *expiringConn) expired() bool { return time.Now().After(c.expiry) }

// cut closes the connection underneath, which ends every call on it. It does not
// wait for a write in progress, as closing the TLS connection could.
func (c *expiringConn) cut() {
	c.cutOnce.Do(func() {
		slog.Info("workload connection closed at client certificate expiry",
			"spiffe_id", c.peerID, "not_after", c.expiry)
		_ = c.raw.Close()
	})
}

// Read drops whatever arrives after expiry.
func (c *expiringConn) Read(b []byte) (int, error) {
	n, err := c.Conn.Read(b)
	if c.expired() {
		c.cut()
		return 0, errClientCertificateExpired
	}
	return n, err
}

// Write sends nothing after expiry.
func (c *expiringConn) Write(b []byte) (int, error) {
	if c.expired() {
		c.cut()
		return 0, errClientCertificateExpired
	}
	return c.Conn.Write(b)
}

// Close releases the timer with the connection.
func (c *expiringConn) Close() error {
	c.timer.Stop()
	return c.Conn.Close()
}
