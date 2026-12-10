package signet

import (
	"context"
	"errors"
	"sync"
	"testing"
	"time"

	signetv1 "github.com/bytepunx/signet/client-go/gen/signet/v1"
	"google.golang.org/grpc"
	"google.golang.org/protobuf/types/known/timestamppb"
)

// fakeLockStream is a hand-written fake satisfying lockStream, driven by a
// scripted sequence of responses (or errors) fed to Recv, and recording
// every Send for assertions.
type fakeLockStream struct {
	mu        sync.Mutex
	responses chan lockRecvResult
	sent      []*signetv1.AcquireRestartLockRequest
	closed    bool

	// holdOpen makes the fake behave like an old server: CloseSend does not
	// end the stream; Recv keeps blocking until callCtx is cancelled.
	holdOpen bool
	callCtx  context.Context
	// cancelWoke records that a Recv was ended by cancellation of callCtx.
	cancelWoke bool
}

type lockRecvResult struct {
	resp *signetv1.AcquireRestartLockResponse
	err  error
}

func newFakeLockStream(buf int) *fakeLockStream {
	return &fakeLockStream{responses: make(chan lockRecvResult, buf)}
}

func (f *fakeLockStream) pushResp(resp *signetv1.AcquireRestartLockResponse) {
	f.responses <- lockRecvResult{resp: resp}
}

func (f *fakeLockStream) pushErr(err error) {
	f.responses <- lockRecvResult{err: err}
}

func (f *fakeLockStream) Send(req *signetv1.AcquireRestartLockRequest) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.closed {
		return errors.New("send on closed stream")
	}
	f.sent = append(f.sent, req)
	return nil
}

func (f *fakeLockStream) Recv() (*signetv1.AcquireRestartLockResponse, error) {
	var done <-chan struct{} // nil (blocks forever) unless the fake models a call context
	if f.callCtx != nil {
		done = f.callCtx.Done()
	}
	select {
	case r, ok := <-f.responses:
		if !ok {
			return nil, errors.New("stream closed")
		}
		return r.resp, r.err
	case <-done:
		f.mu.Lock()
		f.cancelWoke = true
		f.mu.Unlock()
		return nil, f.callCtx.Err()
	}
}

func (f *fakeLockStream) CloseSend() error {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.closed {
		return nil
	}
	f.closed = true
	if !f.holdOpen {
		close(f.responses)
	}
	return nil
}

func (f *fakeLockStream) canceled() bool {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.cancelWoke
}

func (f *fakeLockStream) sentCount() int {
	f.mu.Lock()
	defer f.mu.Unlock()
	return len(f.sent)
}

func acquiredResp(token string, expiresAt time.Time) *signetv1.AcquireRestartLockResponse {
	return &signetv1.AcquireRestartLockResponse{
		MessageType: signetv1.AcquireRestartLockResponse_MESSAGE_TYPE_ACQUIRED,
		Token:       token,
		ExpiresAt:   timestamppb.New(expiresAt),
	}
}

func queuePositionResp(pos int32) *signetv1.AcquireRestartLockResponse {
	return &signetv1.AcquireRestartLockResponse{
		MessageType: signetv1.AcquireRestartLockResponse_MESSAGE_TYPE_QUEUE_POSITION,
		Position:    pos,
	}
}

func ttlExtendedResp(expiresAt time.Time) *signetv1.AcquireRestartLockResponse {
	return &signetv1.AcquireRestartLockResponse{
		MessageType: signetv1.AcquireRestartLockResponse_MESSAGE_TYPE_TTL_EXTENDED,
		ExpiresAt:   timestamppb.New(expiresAt),
	}
}

func TestAcquireLock_RejectsNonPositiveTTL(t *testing.T) {
	if _, err := AcquireLock(context.Background(), nil, "ns", "svc", 0); err == nil {
		t.Fatal("expected error for ttl <= 0")
	}
	if _, err := AcquireLock(context.Background(), nil, "ns", "svc", -1); err == nil {
		t.Fatal("expected error for negative ttl")
	}
}

func TestAcquireLock_QueuePositionThenAcquired(t *testing.T) {
	stream := newFakeLockStream(4)
	stream.pushResp(queuePositionResp(2))
	stream.pushResp(queuePositionResp(1))
	stream.pushResp(acquiredResp("tok-1", time.Now().Add(30*time.Second)))

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	lock, err := acquireLock(ctx, cancel, stream, "ns", "svc", 4*time.Second)
	if err != nil {
		t.Fatalf("acquireLock: %v", err)
	}
	defer lock.Release()

	if lock.Token() != "tok-1" {
		t.Errorf("Token() = %q, want tok-1", lock.Token())
	}
	if stream.sentCount() != 1 {
		t.Errorf("expected exactly 1 initial send before heartbeats, got %d", stream.sentCount())
	}
}

func TestAcquireLock_StreamErrorBeforeAcquired(t *testing.T) {
	stream := newFakeLockStream(4)
	wantErr := errors.New("boom")
	stream.pushErr(wantErr)

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	_, err := acquireLock(ctx, cancel, stream, "ns", "svc", 4*time.Second)
	if err == nil {
		t.Fatal("expected error")
	}
}

func TestAcquireLock_HeartbeatIntervalIsTTLOverFour(t *testing.T) {
	stream := newFakeLockStream(4)
	stream.pushResp(acquiredResp("tok-1", time.Now().Add(4*time.Second)))

	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()

	// ttl=4s => heartbeat interval = 1s. Wait ~2.5s and expect >=2 heartbeats
	// sent (in addition to the 1 initial request).
	lock, err := acquireLock(ctx, cancel, stream, "ns", "svc", 4*time.Second)
	if err != nil {
		t.Fatalf("acquireLock: %v", err)
	}
	defer lock.Release()

	time.Sleep(2500 * time.Millisecond)
	if got := stream.sentCount(); got < 3 { // 1 initial + >=2 heartbeats
		t.Errorf("sentCount() = %d, want >= 3 (1 initial + >=2 heartbeats at ~1s interval)", got)
	}
}

func TestLock_TTLExtendedUpdatesExpiresAt(t *testing.T) {
	stream := newFakeLockStream(4)
	first := time.Now().Add(4 * time.Second)
	stream.pushResp(acquiredResp("tok-1", first))

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	lock, err := acquireLock(ctx, cancel, stream, "ns", "svc", 4*time.Second)
	if err != nil {
		t.Fatalf("acquireLock: %v", err)
	}
	defer lock.Release()

	extended := time.Now().Add(60 * time.Second)
	stream.pushResp(ttlExtendedResp(extended))

	deadline := time.After(2 * time.Second)
	for {
		if lock.ExpiresAt().Equal(extended) {
			break
		}
		select {
		case <-deadline:
			t.Fatalf("ExpiresAt() never reflected TTL_EXTENDED; last = %v, want %v", lock.ExpiresAt(), extended)
		case <-time.After(10 * time.Millisecond):
		}
	}
}

func TestLock_ReleaseIsIdempotent(t *testing.T) {
	stream := newFakeLockStream(4)
	stream.pushResp(acquiredResp("tok-1", time.Now().Add(30*time.Second)))

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	lock, err := acquireLock(ctx, cancel, stream, "ns", "svc", 4*time.Second)
	if err != nil {
		t.Fatalf("acquireLock: %v", err)
	}

	if err := lock.Release(); err != nil {
		t.Fatalf("first Release: %v", err)
	}
	if err := lock.Release(); err != nil {
		t.Fatalf("second Release should be a no-op, got: %v", err)
	}
}

// acquireWithCallCtx acquires a lock on stream the way AcquireLock does: the
// stream's calls run under their own cancellable context, which the Lock
// cancels on Release. It returns that context so tests can observe it.
func acquireWithCallCtx(t *testing.T, stream *fakeLockStream) (*Lock, context.Context) {
	t.Helper()
	callCtx, cancelCall := context.WithCancel(context.Background())
	t.Cleanup(cancelCall)
	stream.callCtx = callCtx
	lock, err := acquireLock(callCtx, cancelCall, stream, "ns", "svc", 4*time.Second)
	if err != nil {
		t.Fatalf("acquireLock: %v", err)
	}
	return lock, callCtx
}

func TestLock_ReleaseCancelsCallWhenServerNeverEndsStream(t *testing.T) {
	stream := newFakeLockStream(4)
	stream.holdOpen = true
	stream.pushResp(acquiredResp("tok-1", time.Now().Add(30*time.Second)))

	lock, callCtx := acquireWithCallCtx(t, stream)
	lock.grace = 100 * time.Millisecond

	start := time.Now()
	released := make(chan error, 1)
	go func() { released <- lock.Release() }()

	select {
	case err := <-released:
		if err != nil {
			t.Fatalf("Release after grace expiry returned %v, want nil", err)
		}
	case <-time.After(3 * time.Second):
		t.Fatal("Release hung against a stream the server never ends")
	}
	elapsed := time.Since(start)
	if elapsed < lock.grace {
		t.Errorf("Release took %v, want >= grace %v (the server had not ended the stream)", elapsed, lock.grace)
	}
	if elapsed > lock.grace+time.Second {
		t.Errorf("Release took %v, want about grace %v", elapsed, lock.grace)
	}
	if callCtx.Err() == nil || !stream.canceled() {
		t.Error("expected the call to be cancelled after the grace expired")
	}

	if err := lock.Release(); err != nil {
		t.Errorf("second Release should be a no-op, got: %v", err)
	}
	select {
	case err := <-lock.Lost():
		t.Fatalf("Lost() fired after a Release that had to cancel: %v", err)
	case <-time.After(200 * time.Millisecond):
	}
}

func TestLock_ReleaseReturnsPromptlyWhenServerEndsStream(t *testing.T) {
	stream := newFakeLockStream(4) // CloseSend ends the stream, like a fixed server
	stream.pushResp(acquiredResp("tok-1", time.Now().Add(30*time.Second)))

	lock, _ := acquireWithCallCtx(t, stream)
	lock.grace = 5 * time.Second

	start := time.Now()
	if err := lock.Release(); err != nil {
		t.Fatalf("Release: %v", err)
	}
	if elapsed := time.Since(start); elapsed > time.Second {
		t.Errorf("Release took %v, want it to return well inside the %v grace", elapsed, lock.grace)
	}
	if stream.canceled() {
		t.Error("Release cancelled the call although the server ended the stream")
	}
	select {
	case err := <-lock.Lost():
		t.Fatalf("Lost() fired after a clean Release: %v", err)
	case <-time.After(200 * time.Millisecond):
	}
}

func TestLock_LostReportedOnUnexpectedStreamError(t *testing.T) {
	stream := newFakeLockStream(4)
	stream.pushResp(acquiredResp("tok-1", time.Now().Add(4*time.Second)))

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	lock, err := acquireLock(ctx, cancel, stream, "ns", "svc", 4*time.Second)
	if err != nil {
		t.Fatalf("acquireLock: %v", err)
	}
	defer lock.Release()

	wantErr := errors.New("lock lost")
	stream.pushErr(wantErr)

	select {
	case err := <-lock.Lost():
		if err == nil {
			t.Fatal("expected non-nil error on Lost()")
		}
	case <-time.After(2 * time.Second):
		t.Fatal("Lost() never signaled after stream error")
	}
}

func TestLock_ReleaseDoesNotReportLost(t *testing.T) {
	stream := newFakeLockStream(4)
	stream.pushResp(acquiredResp("tok-1", time.Now().Add(30*time.Second)))

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	lock, err := acquireLock(ctx, cancel, stream, "ns", "svc", 4*time.Second)
	if err != nil {
		t.Fatalf("acquireLock: %v", err)
	}

	if err := lock.Release(); err != nil {
		t.Fatalf("Release: %v", err)
	}

	select {
	case err := <-lock.Lost():
		t.Fatalf("Lost() fired after a clean Release: %v", err)
	case <-time.After(200 * time.Millisecond):
		// expected: no loss signal for an intentional release
	}
}

// fakeWatchStream is a hand-written fake satisfying watchStream.
type fakeWatchStream struct {
	responses chan lockRecvResult2

	mu        sync.Mutex
	recvCount int
}

type lockRecvResult2 struct {
	resp *signetv1.WatchServiceBundleResponse
	err  error
}

func newFakeWatchStream(buf int) *fakeWatchStream {
	return &fakeWatchStream{responses: make(chan lockRecvResult2, buf)}
}

func (f *fakeWatchStream) pushChanged() {
	f.push(signetv1.WatchServiceBundleResponse_EVENT_TYPE_CHANGED, "")
}

func (f *fakeWatchStream) push(event signetv1.WatchServiceBundleResponse_EventType, revision string) {
	f.responses <- lockRecvResult2{resp: &signetv1.WatchServiceBundleResponse{
		EventType: event,
		Revision:  revision,
	}}
}

func (f *fakeWatchStream) pushErr(err error) {
	f.responses <- lockRecvResult2{err: err}
}

func (f *fakeWatchStream) recvCalls() int {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.recvCount
}

func (f *fakeWatchStream) Recv() (*signetv1.WatchServiceBundleResponse, error) {
	f.mu.Lock()
	f.recvCount++
	f.mu.Unlock()

	r, ok := <-f.responses
	if !ok {
		return nil, errors.New("stream closed")
	}
	return r.resp, r.err
}

func TestWatchLoop_CoalescesRapidChanges(t *testing.T) {
	// 3 changes are pushed but the response channel is never closed, so
	// after they're drained the 4th Recv() call just blocks — no error, no
	// reconnect, so open() is only ever called once.
	stream := newFakeWatchStream(8)
	stream.pushChanged()
	stream.pushChanged()
	stream.pushChanged()

	changes := make(chan struct{}, 1)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	go watchLoop(ctx, changes, "", func() (watchStream, error) {
		return stream, nil
	})

	// Wait until watchLoop has actually drained all 3 pushed events (the
	// 4th Recv call is the one that blocks) before checking coalescing —
	// otherwise this is racy: consuming the first signal before all 3 are
	// processed just frees the buffer for a legitimately new one.
	deadline := time.After(2 * time.Second)
	for stream.recvCalls() < 4 {
		select {
		case <-deadline:
			t.Fatalf("watchLoop only issued %d Recv calls, want >= 4", stream.recvCalls())
		case <-time.After(5 * time.Millisecond):
		}
	}

	if n := len(changes); n != 1 {
		t.Fatalf("len(changes) = %d after 3 rapid changes, want exactly 1 (coalesced)", n)
	}

	<-changes
	select {
	case <-changes:
		t.Fatal("expected no further pending signal after draining the coalesced one")
	default:
	}
}

func TestWatchLoop_ReconnectsAfterStreamError(t *testing.T) {
	first := newFakeWatchStream(2)
	first.pushErr(errors.New("boom"))

	second := newFakeWatchStream(2)
	second.pushChanged()

	var mu sync.Mutex
	attempt := 0

	changes := make(chan struct{}, 1)
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	go watchLoop(ctx, changes, "", func() (watchStream, error) {
		mu.Lock()
		defer mu.Unlock()
		attempt++
		if attempt == 1 {
			return first, nil
		}
		return second, nil
	})

	select {
	case <-changes:
	case <-time.After(4 * time.Second):
		t.Fatal("expected watchLoop to reconnect and eventually deliver a change")
	}
}

// A watch is dropped and reopened. What signet reports on each stream decides
// how many signals the reader gets.
func TestWatchLoop_RevisionAcrossReconnect(t *testing.T) {
	const (
		current = signetv1.WatchServiceBundleResponse_EVENT_TYPE_CURRENT
		changed = signetv1.WatchServiceBundleResponse_EVENT_TYPE_CHANGED
	)
	type event struct {
		kind     signetv1.WatchServiceBundleResponse_EventType
		revision string
	}
	tests := []struct {
		name          string
		first, second []event
		want          int
	}{
		{"changed while closed", []event{{current, "a"}}, []event{{current, "b"}}, 1},
		{"first open", []event{{current, "a"}}, nil, 0},
		{"same revision on reopen", []event{{current, "a"}}, []event{{current, "a"}}, 0},
		{"change already reported", []event{{current, "a"}, {changed, "b"}}, []event{{current, "b"}}, 1},
		{"change without a revision keeps the last", []event{{current, "a"}, {changed, ""}}, []event{{current, "a"}}, 1},
		{"older server on reopen", []event{{current, "a"}}, []event{{changed, ""}}, 1},
		{"older server first", []event{{changed, ""}}, []event{{current, "a"}}, 1},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			t.Parallel()

			first := newFakeWatchStream(4)
			for _, e := range tc.first {
				first.push(e.kind, e.revision)
			}
			first.pushErr(errors.New("dropped"))
			// second stays open once its events are read.
			second := newFakeWatchStream(4)
			for _, e := range tc.second {
				second.push(e.kind, e.revision)
			}

			ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
			defer cancel()

			// Room for every signal, so that none is coalesced away.
			changes := make(chan struct{}, 8)
			attempt := 0
			go watchLoop(ctx, changes, "", func() (watchStream, error) {
				attempt++
				if attempt == 1 {
					return first, nil
				}
				return second, nil
			})

			// The Recv after the last event of second is the one that blocks.
			deadline := time.After(5 * time.Second)
			for second.recvCalls() < len(tc.second)+1 {
				select {
				case <-deadline:
					t.Fatal("watchLoop did not reopen the watch and read it")
				case <-time.After(5 * time.Millisecond):
				}
			}

			if got := len(changes); got != tc.want {
				t.Fatalf("got %d change signals, want %d", got, tc.want)
			}
		})
	}
}

// A watch started from the revision of a fetch treats it as the last one seen,
// so that a change made after the fetch is signalled when the watch first
// opens, and nothing else is.
func TestWatchLoop_SeededRevision(t *testing.T) {
	const (
		current = signetv1.WatchServiceBundleResponse_EVENT_TYPE_CURRENT
		changed = signetv1.WatchServiceBundleResponse_EVENT_TYPE_CHANGED
	)
	type event struct {
		kind     signetv1.WatchServiceBundleResponse_EventType
		revision string
	}
	tests := []struct {
		name   string
		seed   string
		events []event
		want   int
	}{
		{"seed differs from first current", "a", []event{{current, "b"}}, 1},
		{"seed equals first current", "a", []event{{current, "a"}}, 0},
		{"no seed", "", []event{{current, "b"}}, 0},
		{"seeded, then a change", "a", []event{{current, "a"}, {changed, "b"}}, 1},
		{"seeded, older server sends no revision", "a", []event{{current, ""}}, 0},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			t.Parallel()

			// The stream stays open once its events are read.
			stream := newFakeWatchStream(4)
			for _, e := range tc.events {
				stream.push(e.kind, e.revision)
			}

			ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
			defer cancel()

			// Room for every signal, so that none is coalesced away.
			changes := make(chan struct{}, 8)
			go watchLoop(ctx, changes, tc.seed, func() (watchStream, error) {
				return stream, nil
			})

			// The Recv after the last event is the one that blocks.
			deadline := time.After(5 * time.Second)
			for stream.recvCalls() < len(tc.events)+1 {
				select {
				case <-deadline:
					t.Fatal("watchLoop did not read the watch")
				case <-time.After(5 * time.Millisecond):
				}
			}

			if got := len(changes); got != tc.want {
				t.Fatalf("got %d change signals, want %d", got, tc.want)
			}
		})
	}
}

func TestWithRevision(t *testing.T) {
	var cfg watchConfig
	WithRevision("rev")(&cfg)
	if cfg.revision != "rev" {
		t.Fatalf("revision = %q, want %q", cfg.revision, "rev")
	}
}

// restartClient is a SecretsServiceClient for WaitForRestart: its bundle watch
// reports one change and then stays open until its context is done, and its
// lock stream is lock.
type restartClient struct {
	signetv1.SecretsServiceClient
	lock        *fakeLockStream
	watchClosed chan struct{} // closed when the watch stream ends
}

func (c *restartClient) WatchServiceBundle(ctx context.Context, _ *signetv1.WatchServiceBundleRequest, _ ...grpc.CallOption) (grpc.ServerStreamingClient[signetv1.WatchServiceBundleResponse], error) {
	return &openWatchStream{ctx: ctx, closed: c.watchClosed}, nil
}

func (c *restartClient) AcquireRestartLock(ctx context.Context, _ ...grpc.CallOption) (grpc.BidiStreamingClient[signetv1.AcquireRestartLockRequest, signetv1.AcquireRestartLockResponse], error) {
	c.lock.callCtx = ctx
	return bidiLockStream{lock: c.lock}, nil
}

type openWatchStream struct {
	grpc.ClientStream
	ctx    context.Context
	sent   bool
	closed chan struct{}
}

func (s *openWatchStream) Recv() (*signetv1.WatchServiceBundleResponse, error) {
	if !s.sent {
		s.sent = true
		return &signetv1.WatchServiceBundleResponse{
			EventType: signetv1.WatchServiceBundleResponse_EVENT_TYPE_CHANGED,
		}, nil
	}
	<-s.ctx.Done()
	close(s.closed)
	return nil, s.ctx.Err()
}

// bidiLockStream presents a fakeLockStream as the generated client stream.
type bidiLockStream struct {
	grpc.ClientStream
	lock *fakeLockStream
}

func (s bidiLockStream) Send(req *signetv1.AcquireRestartLockRequest) error { return s.lock.Send(req) }

func (s bidiLockStream) Recv() (*signetv1.AcquireRestartLockResponse, error) { return s.lock.Recv() }

func (s bidiLockStream) CloseSend() error { return s.lock.CloseSend() }

func TestWaitForRestart_StopsItsWatch(t *testing.T) {
	refused := errors.New("lock refused")
	cases := []struct {
		name    string
		reply   lockRecvResult
		wantErr error
	}{
		{name: "when it returns the lock", reply: lockRecvResult{resp: acquiredResp("tok-1", time.Now().Add(30*time.Second))}},
		{name: "when the lock request fails", reply: lockRecvResult{err: refused}, wantErr: refused},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			client := &restartClient{lock: newFakeLockStream(1), watchClosed: make(chan struct{})}
			client.lock.responses <- tc.reply

			ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			defer cancel()

			lock, err := WaitForRestart(ctx, client, "ns", "svc", 30*time.Second, 0)
			if !errors.Is(err, tc.wantErr) {
				t.Fatalf("WaitForRestart error = %v, want %v", err, tc.wantErr)
			}

			select {
			case <-client.watchClosed:
			case <-time.After(2 * time.Second):
				t.Fatal("watch stream still open after WaitForRestart returned")
			}

			if tc.wantErr != nil {
				return
			}
			defer lock.Release()
			if err := client.lock.callCtx.Err(); err != nil {
				t.Fatalf("lock call ended with the watch: %v", err)
			}
			select {
			case err := <-lock.Lost():
				t.Fatalf("lock lost after the watch stopped: %v", err)
			default:
			}
		})
	}
}
