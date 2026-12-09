package daemon

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"sync"
	"sync/atomic"
	"syscall"
	"time"
	"unicode/utf8"
)

// The sign-in diagnostics log. It is opt-in (Settings > Debug), written only
// by the helper, and never receives libgm's own logging. Cookie and token
// values are reduced to salted fingerprints before they reach it, and every
// text field is scrubbed for the live credentials before it is written.
// Error responses are described by allowlisted fields only (status, action,
// content type, length, whether the body names SESSION_COOKIE_INVALID, and
// Set-Cookie names); raw response bodies and header values are never logged,
// since scrubbing only removes credentials the current session holds.

const (
	authLogMaxBytes    = 1 << 20  // rotate to auth.log.1 past this size
	authLogBodyScanCap = 64 << 10 // most of an error response read to check it; never logged
	authLogFieldCap    = 4 << 10  // largest ordinary text field
	authLogMaxLine     = 96 << 10 // largest single entry, after encoding
	authLogFPHexLen    = 8
	authLogFPNoValue   = "-"
)

// logFields is one entry's payload. Values must be JSON-encodable.
type logFields map[string]any

// fingerprint is a salted, truncated SHA-256 of a secret. Only authLog.fp
// produces one; raw secrets are never placed in log fields.
type fingerprint string

type logSalt struct {
	salt  []byte
	logID string
}

type rateWindow struct {
	start      time.Time
	count      int
	suppressed int
}

type authLog struct {
	path     string
	pathErr  error
	now      func() time.Time
	maxBytes int64

	enabled atomic.Bool
	salt    atomic.Pointer[logSalt]

	mu   sync.Mutex
	f    *os.File
	size int64
	seq  uint64
	rate map[string]*rateWindow
}

func newAuthLog(path string, pathErr error) *authLog {
	l := &authLog{path: path, pathErr: pathErr, now: time.Now, maxBytes: authLogMaxBytes}
	l.newSalt()
	return l
}

func (l *authLog) on() bool { return l != nil && l.enabled.Load() }

func (l *authLog) newSalt() {
	salt := make([]byte, 16)
	_, _ = rand.Read(salt)
	id := make([]byte, 4)
	_, _ = rand.Read(id)
	l.salt.Store(&logSalt{salt: salt, logID: hex.EncodeToString(id)})
}

func (l *authLog) logID() string { return l.salt.Load().logID }

// fp fingerprints a secret with this log's salt. Fingerprints are comparable
// within one log only; Delete log and turning logging on pick a new salt.
func (l *authLog) fp(value string) fingerprint {
	if value == "" {
		return authLogFPNoValue
	}
	s := l.salt.Load()
	h := sha256.New()
	h.Write(s.salt)
	h.Write([]byte(value))
	return fingerprint(hex.EncodeToString(h.Sum(nil))[:authLogFPHexLen])
}

func securePrivateDir(dir string) error {
	if err := os.MkdirAll(dir, 0o700); err != nil {
		return err
	}
	f, err := os.OpenFile(dir, os.O_RDONLY|syscall.O_DIRECTORY|syscall.O_NOFOLLOW, 0)
	if err != nil {
		return err
	}
	defer f.Close()
	return f.Chmod(0o700)
}

func openPrivateAppend(path string) (*os.File, int64, error) {
	f, err := os.OpenFile(path, os.O_WRONLY|os.O_APPEND|os.O_CREATE|syscall.O_NOFOLLOW, 0o600)
	if err != nil {
		return nil, 0, err
	}
	st, err := f.Stat()
	if err != nil || !st.Mode().IsRegular() {
		f.Close()
		return nil, 0, errors.New("diagnostics log must be a regular file")
	}
	if err := f.Chmod(0o600); err != nil {
		f.Close()
		return nil, 0, err
	}
	return f, st.Size(), nil
}

// enable opens the log, creating its folder (0700) and file (0600). It picks
// a new salt each time logging is switched on.
func (l *authLog) enable() error {
	if l.pathErr != nil {
		return l.pathErr
	}
	l.mu.Lock()
	defer l.mu.Unlock()
	if l.f == nil {
		if err := securePrivateDir(filepath.Dir(l.path)); err != nil {
			return fmt.Errorf("create diagnostics folder: %w", err)
		}
		f, size, err := openPrivateAppend(l.path)
		if err != nil {
			return fmt.Errorf("open diagnostics log: %w", err)
		}
		l.f, l.size = f, size
		l.newSalt()
		l.rate = make(map[string]*rateWindow)
	}
	l.enabled.Store(true)
	return nil
}

// disable stops all writing immediately and closes the file.
func (l *authLog) disable() {
	l.enabled.Store(false)
	l.mu.Lock()
	defer l.mu.Unlock()
	if l.f != nil {
		_ = l.f.Close()
		l.f = nil
	}
}

// remove deletes auth.log and auth.log.1. With logging on, it starts a new
// log with a new salt and reports true.
func (l *authLog) remove() (bool, error) {
	if l.pathErr != nil {
		return false, l.pathErr
	}
	l.mu.Lock()
	defer l.mu.Unlock()
	if l.f != nil {
		_ = l.f.Close()
		l.f = nil
	}
	var firstErr error
	for _, path := range []string{l.path, l.path + ".1"} {
		if err := os.Remove(path); err != nil && !errors.Is(err, os.ErrNotExist) && firstErr == nil {
			firstErr = err
		}
	}
	l.newSalt()
	l.rate = make(map[string]*rateWindow)
	if !l.enabled.Load() {
		return false, firstErr
	}
	f, size, err := openPrivateAppend(l.path)
	if err != nil {
		l.enabled.Store(false)
		if firstErr == nil {
			firstErr = err
		}
		return false, firstErr
	}
	l.f, l.size = f, size
	return true, firstErr
}

func (l *authLog) write(kind string, fields logFields) {
	if !l.on() {
		return
	}
	defer func() { _ = recover() }()
	l.mu.Lock()
	defer l.mu.Unlock()
	l.writeLocked(kind, fields)
}

// writeLimited allows `limit` entries per key per window. Suppressed entries
// are summarized when the next window opens.
func (l *authLog) writeLimited(key string, limit int, window time.Duration, kind string, fields logFields) {
	if !l.on() {
		return
	}
	defer func() { _ = recover() }()
	l.mu.Lock()
	defer l.mu.Unlock()
	now := l.now()
	w := l.rate[key]
	if w == nil || now.Sub(w.start) >= window {
		if w != nil && w.suppressed > 0 {
			l.writeLocked("suppressed", logFields{"key": key, "count": w.suppressed, "since": w.start.UTC().Format(time.RFC3339Nano)})
		}
		w = &rateWindow{start: now}
		if l.rate == nil {
			l.rate = make(map[string]*rateWindow)
		}
		l.rate[key] = w
	}
	if w.count >= limit {
		w.suppressed++
		return
	}
	w.count++
	l.writeLocked(kind, fields)
}

func (l *authLog) writeLocked(kind string, fields logFields) {
	if l.f == nil || !l.enabled.Load() {
		return
	}
	l.seq++
	entry := make(map[string]any, len(fields)+4)
	for k, v := range fields {
		entry[k] = capField(v)
	}
	entry["t"] = l.now().UTC().Format(time.RFC3339Nano)
	entry["seq"] = l.seq
	entry["kind"] = kind
	entry["log"] = l.logID()
	line, err := json.Marshal(entry)
	if err != nil {
		line, _ = json.Marshal(map[string]any{"t": entry["t"], "seq": l.seq, "kind": kind, "log": entry["log"], "encodeError": err.Error()})
	}
	if len(line)+1 > authLogMaxLine {
		line, _ = json.Marshal(map[string]any{"t": entry["t"], "seq": l.seq, "kind": kind, "log": entry["log"], "dropped": "entry too large", "len": len(line)})
	}
	line = append(line, '\n')
	if l.size > 0 && l.size+int64(len(line)) > l.maxBytes {
		l.rotateLocked()
		if l.f == nil {
			return
		}
	}
	n, _ := l.f.Write(line)
	l.size += int64(n)
}

func (l *authLog) rotateLocked() {
	_ = l.f.Close()
	l.f = nil
	_ = os.Rename(l.path, l.path+".1")
	f, size, err := openPrivateAppend(l.path)
	if err != nil {
		l.enabled.Store(false)
		return
	}
	l.f, l.size = f, size
}

func capString(s string) string {
	if len(s) <= authLogFieldCap {
		return s
	}
	cut := authLogFieldCap
	for cut > 0 && !utf8.RuneStart(s[cut]) {
		cut--
	}
	return s[:cut] + fmt.Sprintf("…[%d bytes truncated]", len(s)-cut)
}

func capField(v any) any {
	switch t := v.(type) {
	case string:
		return capString(t)
	case []string:
		out := make([]string, len(t))
		for i, s := range t {
			out[i] = capString(s)
		}
		return out
	case logFields:
		out := make(logFields, len(t))
		for k, inner := range t {
			out[k] = capField(inner)
		}
		return out
	case []logFields:
		out := make([]logFields, len(t))
		for i, inner := range t {
			out[i] = capField(inner).(logFields)
		}
		return out
	default:
		return v
	}
}

// describeBody describes an error response by allowlisted fields only: its
// length, content type, and whether it names SESSION_COOKIE_INVALID. The body
// itself is never logged; people paste this log into public issues, and the
// scrubber only knows the credentials the current session holds.
func describeBody(body []byte, contentType string, knownLen int) logFields {
	return describeResponse(contentType, knownLen, containsFold(body, "SESSION_COOKIE_INVALID"))
}

// describeResponse is describeBody for a response whose body was already
// checked and dropped.
func describeResponse(contentType string, bodyLen int, sessionCookieInvalid bool) logFields {
	f := logFields{"bodyLen": bodyLen}
	if contentType != "" {
		f["contentType"] = contentType
	}
	f["bodyContainsSessionCookieInvalid"] = sessionCookieInvalid
	return f
}

func containsFold(body []byte, needle string) bool {
	if len(body) < len(needle) {
		return false
	}
	n := []byte(needle)
	for i := 0; i+len(n) <= len(body); i++ {
		match := true
		for j := range n {
			c := body[i+j]
			if c >= 'a' && c <= 'z' {
				c -= 'a' - 'A'
			}
			if c != n[j] {
				match = false
				break
			}
		}
		if match {
			return true
		}
	}
	return false
}
