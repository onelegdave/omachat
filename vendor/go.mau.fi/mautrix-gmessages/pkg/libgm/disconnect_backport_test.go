package libgm

import (
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/rs/zerolog"

	"go.mau.fi/mautrix-gmessages/pkg/libgm/gmproto"
)

// OmaChat: tests for the Client.stopped patch (see NOTICE).

func stoppedTestClient(t *testing.T) (*Client, *atomic.Int32) {
	t.Helper()
	var requests atomic.Int32
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		requests.Add(1)
		http.Error(w, "no network in tests", http.StatusServiceUnavailable)
	}))
	t.Cleanup(srv.Close)
	auth := NewAuthData()
	auth.TachyonAuthToken = []byte("synthetic-token")
	auth.Browser = &gmproto.Device{SourceID: "browser"}
	c := NewClient(auth, nil, zerolog.Nop())
	if err := c.SetProxy(srv.URL); err != nil {
		t.Fatal(err)
	}
	return c, &requests
}

func TestDisconnectStopsLongPollBeforeItConnects(t *testing.T) {
	c, requests := stoppedTestClient(t)
	// Nothing is connected yet, so closeLongPolling alone has nothing to close.
	c.Disconnect()
	if !c.stopped.Load() {
		t.Fatal("Disconnect did not set stopped")
	}
	if clean := c.doLongPoll(false, false, nil); !clean {
		t.Fatal("a stopped long poll did not return cleanly")
	}
	if n := requests.Load(); n != 0 {
		t.Fatalf("a stopped long poll sent %d requests", n)
	}
}

func TestConnectClearsStopped(t *testing.T) {
	c, _ := stoppedTestClient(t)
	c.Disconnect()
	// Connect fails here (no network), but clears the flag before trying.
	_ = c.Connect()
	if c.stopped.Load() {
		t.Fatal("Connect left the client stopped")
	}
	c.Disconnect()
}

type roundTripFunc func(*http.Request) (*http.Response, error)

func (f roundTripFunc) RoundTrip(r *http.Request) (*http.Response, error) { return f(r) }

type closeRecorder struct {
	io.Reader
	closed atomic.Bool
}

func (b *closeRecorder) Close() error {
	b.closed.Store(true)
	return nil
}

// inFlightTestClient answers the long poll with an open stream after running
// during, which stands for whatever happens while the request is in flight.
func inFlightTestClient(t *testing.T, during func(c *Client)) (*Client, *closeRecorder, *atomic.Int32) {
	t.Helper()
	c, _ := stoppedTestClient(t)
	c.AuthData.TachyonExpiry = time.Now().Add(24 * time.Hour)
	body := &closeRecorder{Reader: strings.NewReader("[[")}
	var polls atomic.Int32
	rt := roundTripFunc(func(r *http.Request) (*http.Response, error) {
		polls.Add(1)
		during(c)
		return &http.Response{StatusCode: http.StatusOK, Header: http.Header{}, Body: body, Request: r}, nil
	})
	c.http.Transport, c.lphttp.Transport = rt, rt
	return c, body, &polls
}

func TestDisconnectDuringPollRequestStopsBeforeReading(t *testing.T) {
	c, body, polls := inFlightTestClient(t, func(c *Client) { c.Disconnect() })
	if clean := c.doLongPoll(false, false, nil); !clean {
		t.Fatal("a stopped long poll did not return cleanly")
	}
	if polls.Load() != 1 || !body.closed.Load() || c.longPollingConn != nil {
		t.Fatalf("polls=%d closed=%v conn=%v", polls.Load(), body.closed.Load(), c.longPollingConn)
	}
}

func TestReconnectDuringPollRequestRetiresTheOldLoop(t *testing.T) {
	// Disconnect, then the start of the next Connect, both land while the old
	// loop waits for its response. Clearing the flag must not revive it.
	c, body, polls := inFlightTestClient(t, func(c *Client) {
		c.Disconnect()
		c.clearStopped()
	})
	if clean := c.doLongPoll(false, false, nil); !clean {
		t.Fatal("a retired long poll did not return cleanly")
	}
	if c.stopped.Load() {
		t.Fatal("the next connection was left stopped")
	}
	if polls.Load() != 1 || !body.closed.Load() || c.longPollingConn != nil {
		t.Fatalf("polls=%d closed=%v conn=%v", polls.Load(), body.closed.Load(), c.longPollingConn)
	}
}

func TestClearStoppedLeavesARunningLoopAlone(t *testing.T) {
	c, _ := stoppedTestClient(t)
	before := c.listenID
	c.clearStopped()
	if c.listenID != before {
		t.Fatal("Connect without a Disconnect retired the running loop")
	}
}
