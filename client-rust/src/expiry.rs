//! Ends a workload connection one second before either end's certificate expires (ADR-0009).
//!
//! A connection carries nothing after the earlier of the client SVID's expiry and the
//! expiry of the server's verified chain, the trust anchor included, less [`MARGIN`]. The
//! bound is set from the handshake that made the connection, so a reconnect takes the SVID
//! and the server's certificate current then. [`ExpiringStream`] enforces it on two clocks:
//! a timer on tokio's monotonic clock, which wakes the connection, and the wall clock, for a
//! host that was suspended or whose clock was set forward. The connection ends on whichever
//! reaches the end first, for reads, writes, and flushes alike, and stays ended.

use std::future::Future;
use std::io;
use std::pin::Pin;
use std::task::{Context, Poll};
use std::time::{Duration, SystemTime, UNIX_EPOCH};

use hyper::rt::{Read, ReadBufCursor, Write};
use hyper_util::client::legacy::connect::{Connected, Connection};
use x509_parser::extensions::ParsedExtension;
use x509_parser::prelude::{FromDer, X509Certificate};

/// How long before a certificate expires its connections end.
pub(crate) const MARGIN: Duration = Duration::from_secs(1);

/// Why a connection is refused for want of a valid certificate.
#[derive(Debug, thiserror::Error)]
pub(crate) enum ExpiryError {
    /// The client's SVID has expired, or does within [`MARGIN`].
    #[error("the SVID has expired, so no connection is made with it")]
    SvidExpired,

    /// The server's certificate chain has expired, or does within [`MARGIN`].
    #[error("the server's certificate chain has expired")]
    ServerExpired,

    /// A certificate could not be parsed.
    #[error("cannot read a certificate's validity: {0}")]
    Unreadable(String),

    /// The SVID has no certificates.
    #[error("the SVID holds no certificate")]
    EmptySvid,

    /// The server presented no certificates.
    #[error("the server presented no certificate")]
    NoServerCertificate,

    /// The trust bundle holds no certificate that issued the server's topmost certificate.
    #[error("no certificate in the trust bundle issued the server's chain")]
    NoIssuer,
}

/// The `notAfter` of a DER certificate.
fn not_after(der: &[u8]) -> Result<SystemTime, ExpiryError> {
    let (_, cert) =
        X509Certificate::from_der(der).map_err(|e| ExpiryError::Unreadable(e.to_string()))?;
    let seconds = cert.validity().not_after.timestamp();
    Ok(UNIX_EPOCH + Duration::from_secs(u64::try_from(seconds).unwrap_or(0)))
}

/// The earliest `notAfter` of DER certificates.
fn earliest<'a>(ders: impl IntoIterator<Item = &'a [u8]>) -> Result<Option<SystemTime>, ExpiryError> {
    let mut first: Option<SystemTime> = None;
    for der in ders {
        let at = not_after(der)?;
        first = Some(first.map_or(at, |f| f.min(at)));
    }
    Ok(first)
}

/// `expiry` less [`MARGIN`]: the instant a connection ends.
fn ends_at(expiry: SystemTime) -> SystemTime {
    expiry.checked_sub(MARGIN).unwrap_or(UNIX_EPOCH)
}

/// When a connection made with this SVID chain (leaf first) must end, or an error if it
/// has ended already: no handshake is made with an expired SVID.
pub(crate) fn svid_end<C: AsRef<[u8]>>(
    chain: &[C],
    now: SystemTime,
) -> Result<SystemTime, ExpiryError> {
    let expiry = earliest(chain.iter().map(AsRef::as_ref))?.ok_or(ExpiryError::EmptySvid)?;
    let end = ends_at(expiry);
    if now >= end {
        return Err(ExpiryError::SvidExpired);
    }
    Ok(end)
}

/// When a connection to a server presenting `presented` (leaf first, as rustls gives it)
/// must end, or an error if it has ended already.
///
/// The server's expiry is the earliest `notAfter` of the presented certificates and of
/// the trust anchor, which rustls does not hand over: it is the certificate of
/// `authorities` that issued the topmost certificate presented, the one that expires last
/// if several did.
pub(crate) fn server_end<P: AsRef<[u8]>, A: AsRef<[u8]>>(
    presented: &[P],
    authorities: &[A],
    now: SystemTime,
) -> Result<SystemTime, ExpiryError> {
    let top = presented.last().ok_or(ExpiryError::NoServerCertificate)?;
    let chain = earliest(presented.iter().map(AsRef::as_ref))?
        .ok_or(ExpiryError::NoServerCertificate)?;
    let anchor = issuer_expiry(top.as_ref(), authorities)?;
    let end = ends_at(chain.min(anchor));
    if now >= end {
        return Err(ExpiryError::ServerExpired);
    }
    Ok(end)
}

/// The latest `notAfter` among the `authorities` that issued the DER certificate `top`.
///
/// An authority issued it if its subject is `top`'s issuer and, where both carry key
/// identifiers, its subject key identifier is `top`'s authority key identifier.
fn issuer_expiry<A: AsRef<[u8]>>(top: &[u8], authorities: &[A]) -> Result<SystemTime, ExpiryError> {
    let (_, top) =
        X509Certificate::from_der(top).map_err(|e| ExpiryError::Unreadable(e.to_string()))?;
    let wanted = top.iter_extensions().find_map(|e| match e.parsed_extension() {
        ParsedExtension::AuthorityKeyIdentifier(aki) => aki.key_identifier.as_ref().map(|k| k.0),
        _ => None,
    });
    let mut latest: Option<SystemTime> = None;
    for der in authorities {
        let (_, authority) = X509Certificate::from_der(der.as_ref())
            .map_err(|e| ExpiryError::Unreadable(e.to_string()))?;
        if authority.subject().as_raw() != top.issuer().as_raw() {
            continue;
        }
        let key = authority.iter_extensions().find_map(|e| match e.parsed_extension() {
            ParsedExtension::SubjectKeyIdentifier(ski) => Some(ski.0),
            _ => None,
        });
        if matches!((wanted, key), (Some(a), Some(b)) if a != b) {
            continue;
        }
        let at = not_after(der.as_ref())?;
        latest = Some(latest.map_or(at, |l| l.max(at)));
    }
    latest.ok_or(ExpiryError::NoIssuer)
}

/// The error a read or write fails with once the connection has ended.
fn ended() -> io::Error {
    io::Error::new(
        io::ErrorKind::ConnectionReset,
        "a certificate on this connection has expired",
    )
}

/// A connection that ends at a fixed instant: reads, writes, and flushes then fail.
pub(crate) struct ExpiringStream<S> {
    inner: S,
    end: SystemTime,
    timer: Pin<Box<tokio::time::Sleep>>,
    /// Set once either clock has reached the end, and never cleared.
    over: bool,
}

impl<S> ExpiringStream<S> {
    /// Wraps `inner` so that it carries nothing from `end` on.
    pub(crate) fn new(inner: S, end: SystemTime) -> Self {
        let left = end.duration_since(SystemTime::now()).unwrap_or_default();
        Self {
            inner,
            end,
            timer: Box::pin(tokio::time::sleep(left)),
            over: false,
        }
    }

    /// Whether the connection has ended: the wall clock has reached the end, or tokio's
    /// clock the timer's deadline, now or at an earlier call.
    fn over(&mut self) -> bool {
        self.over = self.over
            || SystemTime::now() >= self.end
            || tokio::time::Instant::now() >= self.timer.deadline();
        self.over
    }
}

impl<S: Read + Unpin> Read for ExpiringStream<S> {
    fn poll_read(
        mut self: Pin<&mut Self>,
        cx: &mut Context<'_>,
        buf: ReadBufCursor<'_>,
    ) -> Poll<io::Result<()>> {
        if self.over() || self.timer.as_mut().poll(cx).is_ready() {
            return Poll::Ready(Err(ended()));
        }
        Pin::new(&mut self.inner).poll_read(cx, buf)
    }
}

impl<S: Write + Unpin> Write for ExpiringStream<S> {
    fn poll_write(
        mut self: Pin<&mut Self>,
        cx: &mut Context<'_>,
        buf: &[u8],
    ) -> Poll<io::Result<usize>> {
        if self.over() {
            return Poll::Ready(Err(ended()));
        }
        Pin::new(&mut self.inner).poll_write(cx, buf)
    }

    fn poll_flush(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<io::Result<()>> {
        if self.over() {
            return Poll::Ready(Err(ended()));
        }
        Pin::new(&mut self.inner).poll_flush(cx)
    }

    fn poll_shutdown(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<io::Result<()>> {
        Pin::new(&mut self.inner).poll_shutdown(cx)
    }
}

impl<S> Connection for ExpiringStream<S> {
    fn connected(&self) -> Connected {
        Connected::new()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use hyper_util::rt::TokioIo;
    use rcgen::{BasicConstraints, CertificateParams, DnType, IsCa, KeyPair};
    use tokio::io::{AsyncReadExt, AsyncWriteExt};

    fn at(seconds: u64) -> SystemTime {
        UNIX_EPOCH + Duration::from_secs(seconds)
    }

    /// A certificate named `name` expiring at `expires` (Unix seconds), signed by
    /// `issuer` or, without one, self-signed as a CA.
    fn cert(
        name: &str,
        expires: i64,
        issuer: Option<(&rcgen::Certificate, &KeyPair)>,
    ) -> (rcgen::Certificate, KeyPair) {
        let key = KeyPair::generate().unwrap();
        let mut p = CertificateParams::default();
        p.distinguished_name.push(DnType::CommonName, name);
        p.not_before = time::OffsetDateTime::from_unix_timestamp(1).unwrap();
        p.not_after = time::OffsetDateTime::from_unix_timestamp(expires).unwrap();
        match issuer {
            Some((ca, ca_key)) => {
                p.use_authority_key_identifier_extension = true;
                (p.signed_by(&key, ca, ca_key).unwrap(), key)
            }
            None => {
                p.is_ca = IsCa::Ca(BasicConstraints::Unconstrained);
                (p.self_signed(&key).unwrap(), key)
            }
        }
    }

    #[test]
    fn svid_end_is_the_earliest_expiry_less_the_margin() {
        let (ca, ca_key) = cert("root", 5000, None);
        let (leaf, _) = cert("leaf", 3000, Some((&ca, &ca_key)));
        let (other, _) = cert("other", 4000, Some((&ca, &ca_key)));
        let end = svid_end(&[leaf.der().to_vec(), other.der().to_vec()], at(100)).unwrap();
        assert_eq!(end, at(2999));
    }

    #[test]
    fn svid_end_refuses_an_expired_svid() {
        let (ca, ca_key) = cert("root", 5000, None);
        let (leaf, _) = cert("leaf", 3000, Some((&ca, &ca_key)));
        let chain = [leaf.der().to_vec()];
        assert!(matches!(svid_end(&chain, at(2999)), Err(ExpiryError::SvidExpired)));
        assert!(matches!(svid_end(&chain, at(4000)), Err(ExpiryError::SvidExpired)));
        assert!(svid_end(&chain, at(2998)).is_ok());
        let none: [Vec<u8>; 0] = [];
        assert!(matches!(svid_end(&none, at(1)), Err(ExpiryError::EmptySvid)));
    }

    #[test]
    fn server_end_counts_the_trust_anchor() {
        let (ca, ca_key) = cert("root", 2000, None);
        let (leaf, _) = cert("srv", 3000, Some((&ca, &ca_key)));
        // The leaf outlives its anchor: the anchor, absent from the chain, sets the end.
        let end = server_end(&[leaf.der().to_vec()], &[ca.der().to_vec()], at(100)).unwrap();
        assert_eq!(end, at(1999));
    }

    #[test]
    fn server_end_counts_the_presented_chain() {
        let (ca, ca_key) = cert("root", 9000, None);
        let (mid, mid_key) = cert("mid", 2500, Some((&ca, &ca_key)));
        let (leaf, _) = cert("srv", 3000, Some((&mid, &mid_key)));
        let presented = [leaf.der().to_vec(), mid.der().to_vec()];
        let end = server_end(&presented, &[ca.der().to_vec()], at(100)).unwrap();
        assert_eq!(end, at(2499));
    }

    #[test]
    fn server_end_takes_the_latest_of_several_issuers_and_skips_other_keys() {
        let key = KeyPair::generate().unwrap();
        let mut p = CertificateParams::default();
        p.distinguished_name.push(DnType::CommonName, "root");
        p.is_ca = IsCa::Ca(BasicConstraints::Unconstrained);
        p.not_before = time::OffsetDateTime::from_unix_timestamp(1).unwrap();
        p.not_after = time::OffsetDateTime::from_unix_timestamp(2000).unwrap();
        let old = p.clone().self_signed(&key).unwrap();
        p.not_after = time::OffsetDateTime::from_unix_timestamp(4000).unwrap();
        let renewed = p.self_signed(&key).unwrap();
        // Same name, another key, expiring later still: it did not issue the leaf.
        let (stranger, _) = cert("root", 8000, None);
        let (leaf, _) = cert("srv", 9000, Some((&old, &key)));
        let bundle = [stranger.der().to_vec(), old.der().to_vec(), renewed.der().to_vec()];
        let end = server_end(&[leaf.der().to_vec()], &bundle, at(100)).unwrap();
        assert_eq!(end, at(3999));
    }

    #[test]
    fn server_end_refuses_an_expired_chain_and_an_unknown_issuer() {
        let (ca, ca_key) = cert("root", 9000, None);
        let (leaf, _) = cert("srv", 3000, Some((&ca, &ca_key)));
        let presented = [leaf.der().to_vec()];
        let bundle = [ca.der().to_vec()];
        assert!(matches!(
            server_end(&presented, &bundle, at(2999)),
            Err(ExpiryError::ServerExpired)
        ));
        let (elsewhere, _) = cert("elsewhere", 9000, None);
        assert!(matches!(
            server_end(&presented, &[elsewhere.der().to_vec()], at(100)),
            Err(ExpiryError::NoIssuer)
        ));
        let none: [Vec<u8>; 0] = [];
        assert!(matches!(
            server_end(&none, &bundle, at(100)),
            Err(ExpiryError::NoServerCertificate)
        ));
    }

    #[tokio::test]
    async fn a_stream_carries_data_until_its_end_then_fails() {
        let (near, far) = tokio::io::duplex(64);
        let end = SystemTime::now() + Duration::from_millis(300);
        let mut stream = TokioIo::new(ExpiringStream::new(TokioIo::new(near), end));
        let mut far = far;

        far.write_all(b"before").await.unwrap();
        let mut got = [0u8; 6];
        stream.read_exact(&mut got).await.unwrap();
        assert_eq!(&got, b"before");
        stream.write_all(b"ack").await.unwrap();

        // The timer wakes a read that is waiting, with nothing sent.
        let err = stream.read(&mut got).await.unwrap_err();
        assert_eq!(err.kind(), io::ErrorKind::ConnectionReset);

        // Bytes that arrive after the end are not delivered, and none is sent.
        far.write_all(b"after").await.unwrap();
        assert!(stream.read(&mut got).await.is_err());
        assert!(stream.write_all(b"late").await.is_err());
    }

    /// Asserts that a read, write, or flush failed because the connection has ended.
    #[track_caller]
    fn assert_ended<T: std::fmt::Debug>(result: io::Result<T>) {
        assert_eq!(result.unwrap_err().kind(), io::ErrorKind::ConnectionReset);
    }

    #[tokio::test(start_paused = true)]
    async fn a_stream_whose_timer_has_fired_sends_nothing_though_the_wall_clock_is_early() {
        // Paused, tokio's clock jumps to the timer while the wall clock is an hour short.
        let (near, _far) = tokio::io::duplex(64);
        let end = SystemTime::now() + Duration::from_secs(3600);
        let mut stream = TokioIo::new(ExpiringStream::new(TokioIo::new(near), end));
        let mut got = [0u8; 1];
        assert_ended(stream.read(&mut got).await);
        assert!(SystemTime::now() < end);

        assert_ended(stream.write_all(b"late").await);
        assert_ended(stream.flush().await);
        assert_ended(stream.read(&mut got).await);
    }

    #[tokio::test(start_paused = true)]
    async fn a_write_after_the_timers_deadline_fails_with_no_read_before_it() {
        let (near, _far) = tokio::io::duplex(64);
        let end = SystemTime::now() + Duration::from_secs(3600);
        let mut stream = TokioIo::new(ExpiringStream::new(TokioIo::new(near), end));
        stream.write_all(b"before").await.unwrap();

        tokio::time::advance(Duration::from_secs(3600)).await;
        assert_ended(stream.write_all(b"late").await);
        assert_ended(stream.flush().await);
    }

    #[tokio::test(start_paused = true)]
    async fn a_stream_ends_on_the_wall_clock_and_stays_ended() {
        // Paused, tokio's clock stands still while the wall clock passes the end, as on a
        // host that was suspended: the timer has not fired.
        let (near, mut far) = tokio::io::duplex(64);
        let end = SystemTime::now() + Duration::from_millis(50);
        let mut stream = TokioIo::new(ExpiringStream::new(TokioIo::new(near), end));
        far.write_all(b"x").await.unwrap();
        std::thread::sleep(Duration::from_millis(100));
        let mut got = [0u8; 1];
        assert_ended(stream.write_all(b"y").await);
        assert_ended(stream.flush().await);
        assert_ended(stream.read(&mut got).await);

        // A wall clock set back, here by moving the end ahead of it, does not reopen it.
        let mut inner = stream.into_inner();
        inner.end = SystemTime::now() + Duration::from_secs(3600);
        let mut stream = TokioIo::new(inner);
        assert_ended(stream.write_all(b"y").await);
        assert_ended(stream.flush().await);
        assert_ended(stream.read(&mut got).await);
    }
}
