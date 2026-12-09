# OmaChat v0.6.4

This release keeps Google account pairings working while the browser is open,
makes Messenger pairing work again, and fixes the two findings from the
Marketplace review of v0.6.3. It also adds an opt-in sign-in diagnostics log
for Google Messages. It includes the fixes from v0.6.3, the Messenger limits
from v0.6.2 and v0.6.1, and all v0.6.0 features.

## Fixed

- **Google account pairing no longer drops while the browser is open.**
  **Pair with Google** uses a copy of the browser's Google sign-in cookies.
  While a Google page is open, the browser renews one of them
  (`__Secure-1PSIDTS`) about every 10 minutes, and Google refuses OmaChat's
  copy about two renewals later. v0.6.3 then asked to pair again, after 85
  minutes in the report
  ([#15](https://github.com/onelegdave/omachat/issues/15),
  [#16](https://github.com/onelegdave/omachat/pull/16)). OmaChat now follows
  the browser's renewals: each minute it checks whether the browser's cookie
  file changed, compares a fingerprint of the still-encrypted cookie without
  decrypting it, and reads the cookies only when the browser renewed it. It
  also reads the browser at startup, recovers a refused connection in place
  instead of asking to pair again, and retries refused pings and requests with
  the newer cookie. Every refusal now ends either fixed or with a pairing
  prompt; signing out of Google in the browser leads to a pairing prompt in
  about 90 seconds. Reads that OmaChat starts on its own take cookies only from
  the browser profile with the session's Google sign-in. See the
  [Google Messages guide](../services/google-messages.md#recovery-and-removal).
- **Messenger pairing works again.** Meta retired the endpoint OmaChat used to
  fetch encrypted-device identity data, so pairing failed with
  "Authentication failed: register E2EE device: failed to fetch ICDC metadata:
  unexpected status code 404". Registration no longer fetches or submits that
  identity list. This is a backport of upstream mautrix-meta
  [0896a57](https://github.com/mautrix/meta/commit/0896a5760af30731437db78f6a06052015216275)
  ([mautrix/meta#718](https://github.com/mautrix/meta/pull/718)). It removes
  the `icdc_fetch` endpoints and adds none, and the 32 MiB response cap from
  v0.6.1 still applies.
- **Signal chat views are remembered.** Selecting a Signal conversation
  reported "Could not remember chat view" because the saved settings did not
  accept Signal. Reported in the
  [Marketplace review](https://github.com/omacom/omarchy-plugin-marketplace/issues/10861#issuecomment-7296794965).
- **Telegram Refresh keeps conversations that arrive during it.** A
  conversation started by a message that arrived while a refresh was loading
  could disappear from the list until a later refresh. Refresh now keeps
  conversations that appeared after it started. Reported in the same review.

## Added

- **Opt-in sign-in diagnostics.** **Settings > Debug > Sign-in diagnostics** is
  off by default. When turned on, it writes
  `~/.local/state/omachat/auth.log` (0600) to help find out why Google
  Messages asks to pair again. It records sign-in failures, browser cookie
  reads, salted fingerprints of sign-in cookies, and connection and pairing
  events. An error response is recorded only as its status, action, content
  type, body length, whether it contains `SESSION_COOKIE_INVALID`, and the
  names of cookies it sets. Response bodies, the `WWW-Authenticate` header, and
  cookie values are never written. **Delete log** removes the log. See
  [Security](../../SECURITY.md#sign-in-diagnostics) and
  [Diagnosing repeated re-pairing](../services/google-messages.md#diagnosing-repeated-re-pairing).

## Maintenance

- The vendored libgm has two new local patches, recorded in `NOTICE`: a
  log-only cookie observer that reports the names, never the values, of
  cookies a response sets, and a `stopped` flag so that `Disconnect` stops a
  long poll even before it has connected and a stopped loop cannot resume when
  the client connects again.

## Update

```sh
omarchy plugin update onelegdave.omachat
```

Then choose **Build helper** in OmaChat and follow any shell-restart prompt.
Rebuilding is required for all of these fixes to take effect. Go 1.27.2 or
newer, Python 3, and a C compiler remain required. Dependencies are vendored,
and no helper executable is shipped. There is no account migration. Messenger
users who saw the 404 error should select **Pair from browser** again after
rebuilding.

## Credits

Thank you to [@mollymillions2035](https://github.com/mollymillions2035) for
the investigation in [#15](https://github.com/onelegdave/omachat/issues/15)
and the Google account pairing fix and sign-in diagnostics in
[#16](https://github.com/onelegdave/omachat/pull/16), included with original
commit authorship. Thank you to HANCORE-linux for the
[Signal chat-view and Telegram refresh findings](https://github.com/omacom/omarchy-plugin-marketplace/issues/10861#issuecomment-7296794965).
The Messenger fix is a backport of upstream mautrix-meta work; upstream
authorship and license notices are preserved. Claude implemented the Messenger
registration backport, the two review corrections, and the review follow-ups
to #16 under OneLegDave's direction.

## Verification and limits

Verified December 9, 2026 on Omarchy 4.6.0 with Hyprland 0.57.2,
Quickshell 0.3.2, Qt 6.12.1, and installed Go 1.27.4:

- Full Go suite and the vendored libgm and Messenger (messagix, httpclient,
  dgw) suites under the race detector: 697 top-level tests passed (814
  including subtests), 0 failed, two intended Signal skips. `go vet ./...` is
  clean.
- The Signal chat-view and Telegram refresh regression tests fail without
  their fixes.
- 80 Node tests, 64 Python tests, and the headless QML checks
  (`make test-ui-headless`).
- Offline helper build and `omarchy plugin validate .`.

The native QML fixtures (`make test-ui`) were not run for this release. On
December 9, 2026 the maintainer paired Google Messages with a Google account
and paired Messenger on the release code, both successfully. A multi-hour
Google session with the browser open was not repeated by the maintainer; the
contributor's live test in a VM kept the pairing for 150 minutes with Chromium
open, where v0.6.3 lost it after 85. The Signal and Telegram fixes were
verified with tests only, without a live account. Publication requires fresh
checks and approval for the final commit in the existing Marketplace update
request #10861.
