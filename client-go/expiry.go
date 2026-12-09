package signet

// A workload connection lasts no longer than the earlier of the client SVID and
// the server's certificate chain, less one second (ADR-0009). TLS checks both
// at the handshake only, so the connection itself is given the expiry.

import (
	"context"
	"crypto/x509"
	"errors"
	"fmt"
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

// expiryMargin is how long before a certificate expires its connection ends.
const expiryMargin = time.Second

var errConnectionExpired = errors.New("workload connection ended before a certificate expires")

// newExpiringCredentials returns go-spiffe's mutual-TLS client credentials on
// connections that end one second before the client's SVID or the server's
// certificate chain expires. A handshake with an SVID that has less than that
// left is refused.
func newExpiringCredentials(svid x509svid.Source, bundle x509bundle.Source, authorize tlsconfig.Authorizer) credentials.TransportCredentials {
	return &expiringCredentials{
		TransportCredentials: grpccredentials.MTLSClientCredentials(svid, bundle, authorize),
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

// ClientHandshake authenticates both ends and bounds the connection by the
// expiry of the SVID it presented and of the chain the server presented.
func (c *expiringCredentials) ClientHandshake(ctx context.Context, authority string, raw net.Conn) (net.Conn, credentials.AuthInfo, error) {
	var (
		presented = &presentedSVID{Source: c.svid}
		peerID    spiffeid.ID
		serverEnd time.Time
	)
	// A configuration per handshake ties what the authorizer sees and the SVID
	// sent to this connection. It also has its own session cache, so no
	// handshake is resumed without the authorizer.
	handshake := grpccredentials.MTLSClientCredentials(presented, c.bundle,
		func(id spiffeid.ID, chains [][]*x509.Certificate) error {
			if err := c.authorize(id, chains); err != nil {
				return err
			}
			peerID, serverEnd = id, validUntil(chains)
			return nil
		})
	conn, info, err := handshake.ClientHandshake(ctx, authority, raw)
	if err != nil {
		return nil, nil, err
	}
	if serverEnd.IsZero() || presented.notAfter.IsZero() {
		_ = conn.Close()
		return nil, nil, errors.New("client: handshake ended with no verified server certificate or no SVID sent")
	}
	expiry := serverEnd
	if presented.notAfter.Before(expiry) {
		expiry = presented.notAfter
	}
	expiry = expiry.Add(-expiryMargin)
	if !time.Now().Before(expiry) {
		_ = conn.Close()
		return nil, nil, fmt.Errorf("%w: server %s", errConnectionExpired, peerID)
	}
	return newExpiringConn(conn, raw, expiry), info, nil
}

// Clone keeps the expiry, which the embedded credentials' Clone would drop.
func (c *expiringCredentials) Clone() credentials.TransportCredentials {
	clone := *c
	return &clone
}

// presentedSVID is an SVID source that records the expiry of the SVID it hands
// to a handshake and hands none that expires within the margin.
type presentedSVID struct {
	x509svid.Source
	notAfter time.Time
}

func (p *presentedSVID) GetX509SVID() (*x509svid.SVID, error) {
	svid, err := p.Source.GetX509SVID()
	if err != nil {
		return nil, err
	}
	var earliest time.Time
	for i, cert := range svid.Certificates {
		if i == 0 || cert.NotAfter.Before(earliest) {
			earliest = cert.NotAfter
		}
	}
	if earliest.IsZero() || !time.Now().Before(earliest.Add(-expiryMargin)) {
		return nil, fmt.Errorf("%w: SVID %s expires %s", errConnectionExpired, svid.ID, earliest.UTC().Format(time.RFC3339))
	}
	p.notAfter = earliest
	return svid, nil
}

// validUntil returns when the last of the verified chains stops being valid: a
// chain stops with the first of its certificates to expire, the trust anchor
// included.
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
	expiry   time.Time
	timer    *time.Timer
	cutOnce  sync.Once
}

func newExpiringConn(conn, raw net.Conn, expiry time.Time) *expiringConn {
	c := &expiringConn{Conn: conn, raw: raw, expiry: expiry}
	c.timer = time.AfterFunc(time.Until(expiry), c.cut)
	return c
}

func (c *expiringConn) expired() bool { return !time.Now().Before(c.expiry) }

// cut closes the connection underneath, which ends every call on it. It does not
// wait for a write in progress, as closing the TLS connection could.
func (c *expiringConn) cut() {
	c.cutOnce.Do(func() { _ = c.raw.Close() })
}

// Read drops whatever arrives after expiry.
func (c *expiringConn) Read(b []byte) (int, error) {
	n, err := c.Conn.Read(b)
	if c.expired() {
		c.cut()
		return 0, errConnectionExpired
	}
	return n, err
}

// Write sends nothing after expiry.
func (c *expiringConn) Write(b []byte) (int, error) {
	if c.expired() {
		c.cut()
		return 0, errConnectionExpired
	}
	return c.Conn.Write(b)
}

// Close releases the timer with the connection.
func (c *expiringConn) Close() error {
	c.timer.Stop()
	return c.Conn.Close()
}
