# Credits and third-party notices

OmaChat is a Native Omarchy Plugin created and maintained by OneLegDave.
It builds on the work of the following projects and their contributors.

| Project | Contribution to OmaChat | License or source notice |
| --- | --- | --- |
| [Marc Ford's gmessages-omarchy-plugin](https://github.com/MarcFord/gmessages-omarchy-plugin) | Original protocol-helper adaptation | MIT; Marc Ford's copyright is retained in [LICENSE-MIT](LICENSE-MIT) |
| [mautrix-gmessages / libgm](https://github.com/mautrix/gmessages) | Google Messages protocol client | [GNU AGPL v3](vendor/go.mau.fi/mautrix-gmessages/LICENSE) and [upstream exceptions](vendor/go.mau.fi/mautrix-gmessages/LICENSE.exceptions) |
| [whatsmeow](https://github.com/tulir/whatsmeow) | WhatsApp protocol and linked-device client | [MPL-2.0](vendor/go.mau.fi/whatsmeow/LICENSE) |
| [gotd/td](https://github.com/gotd/td) | Telegram MTProto client | [MIT](vendor/github.com/gotd/td/LICENSE), copyright Aleksandr Razumov |
| [mautrix-meta](https://github.com/mautrix/meta) | Facebook Messenger client, including encrypted conversations | [GNU AGPL v3](vendor/go.mau.fi/mautrix-meta/LICENSE) and [upstream exceptions](vendor/go.mau.fi/mautrix-meta/LICENSE.exceptions) |
| [Emojibase](https://github.com/milesj/emojibase), [Unicode](https://www.unicode.org/), [CLDR](https://cldr.unicode.org/), and [JoyPixels](https://github.com/joypixels/emoji-toolkit) | Offline English emoji names, keywords, and aliases; no third-party artwork | [Dataset provenance and retained MIT/Unicode notices](docs/emoji-data.md) |
| [go-sqlite3](https://github.com/mattn/go-sqlite3) | WhatsApp device database adapter | [MIT](vendor/github.com/mattn/go-sqlite3/LICENSE), copyright Yasuhiro Matsumoto; bundled SQLite notices retained upstream |
| [Omarchy](https://github.com/basecamp/omarchy) | Shell lifecycle, native UI components, and theme system | Supplied by the user's Omarchy installation |
| [Quickshell](https://quickshell.org/) and [Qt](https://www.qt.io/) | QML rendering and desktop integration | Supplied by the user's desktop installation |
| [FFmpeg](https://ffmpeg.org/) | Optional external recording and playback | Supplied and installed separately by the user |
| [signal-cli](https://github.com/AsamK/signal-cli) | Optional external Signal linked-device client, accessed over JSON-RPC | GPL-3.0; installed separately by the user and not bundled with OmaChat |

OmaChat v0.4.3 and later is offered under [AGPL-3.0-or-later](LICENSE) so the
combined helper follows the copyleft terms of its Google Messages and Messenger
dependencies. OmaChat releases published before v0.4.3 retain their original
[MIT grant](LICENSE-MIT), as does Marc Ford's adapted code. Third-party source
retains its own license; the WhatsApp dependency includes MPL terms. See the actual license files and
[NOTICE](NOTICE) for local upstream modifications.

Other vendored contributors include the Go authors, Google, Uber, the
OpenTelemetry authors, and the maintainers of the modules listed in
[vendor/modules.txt](vendor/modules.txt). Their copyright and license files
remain alongside their code in [vendor/](vendor/). The inventory below links
the retained notices directly.

Created and maintained by [OneLegDave](https://www.onelegdave.dev/)
([GitHub](https://github.com/onelegdave) · [X](https://x.com/OneLegDavePDX)), with AI assistance from Claude and Codex.

## Community contributors

Thank you to the people contributing code, testing, and useful bug reports.
Contributions prepared on a development branch are not a released feature until
they complete verification and release review.

| Contributor | Contribution | Current status |
| --- | --- | --- |
| [Andrew Birklid (@tumbleweedlabs)](https://github.com/tumbleweedlabs) | Original [empty-thread unread fix](https://github.com/onelegdave/omachat/pull/2), [Git-independent build fix](https://github.com/onelegdave/omachat/pull/3), and [Messenger read-state fix](https://github.com/onelegdave/omachat/pull/5); [automatic pop-out](https://github.com/onelegdave/omachat/pull/7); [Signal support](https://github.com/onelegdave/omachat/pull/4) and [direct and group conversation creation](https://github.com/onelegdave/omachat/pull/6) | Build, unread/read-state, and pop-out changes included in v0.5.0; Signal and conversation creation included in v0.6.0; all with original commit authorship |
| [Alex Vlissidis (@alexvlis)](https://github.com/alexvlis) | [Chat restoration, sidebar controls, desktop notifications, and Telegram photos](https://github.com/onelegdave/omachat/pull/8), including reopening at the latest messages | Included in v0.5.0 with original commit authorship |
| [Matthias MB (@Hizoul)](https://github.com/Hizoul) | [Combined contribution branch and additional keyboard, emoji, history, photo, and unified-inbox work](https://github.com/onelegdave/omachat/pull/9), including the WhatsApp status and story filter; [Signal testing feedback](https://github.com/onelegdave/omachat/pull/4#issuecomment-5893757340) | Keyboard, offline emoji, bounded WhatsApp history/photos, and optional unified inbox included in v0.5.0; status filter and formatting fixes included in v0.6.0; all with original authorship; shared work remains credited to its original contributors |
| [@ozz1ee-dev](https://github.com/ozz1ee-dev) | [Detailed build-loop reproduction and proposed staging approach](https://github.com/onelegdave/omachat/issues/1) | Report informed the build fix included in v0.5.0 and its follow-up in v0.6.0 |
| [HANCORE-linux](https://github.com/HANCORE-linux) | [Native Wayland clipboard resource-exhaustion finding](https://github.com/omacom/omarchy-plugin-marketplace/issues/10861#issuecomment-6104289546), follow-up editor guidance, [attachment-download limit bypass](https://github.com/omacom/omarchy-plugin-marketplace/issues/10861#issuecomment-6122021629), [notification text exposure](https://github.com/omacom/omarchy-plugin-marketplace/issues/10861#issuecomment-6128565247), [PNG text-chunk memory exhaustion](https://github.com/omacom/omarchy-plugin-marketplace/issues/10861#issuecomment-6137173525), [unbounded Messenger HTTP responses](https://github.com/omacom/omarchy-plugin-marketplace/issues/10861#issuecomment-6314053857), [unbounded Messenger WebSocket messages](https://github.com/omacom/omarchy-plugin-marketplace/issues/10861#issuecomment-6403016904), and [Signal chat-view and Telegram refresh findings](https://github.com/omacom/omarchy-plugin-marketplace/issues/10861#issuecomment-7296794965) during Marketplace review | Clipboard corrections included in v0.5.1/v0.5.2; attachment correction included in v0.5.3; notification correction included in v0.5.4/v0.5.5; image correction included in v0.6.0; Messenger HTTP response correction included in v0.6.1; WebSocket correction included in v0.6.2; Signal chat-view and Telegram refresh corrections included in v0.6.4 |
| [@mollymillions2035](https://github.com/mollymillions2035) | [Pop-out reopen report](https://github.com/onelegdave/omachat/issues/10) with cause analysis, [its fix](https://github.com/onelegdave/omachat/pull/11), and [native test fixture fixes](https://github.com/onelegdave/omachat/pull/12); [Google account pairing investigation](https://github.com/onelegdave/omachat/issues/15) and [its fix with opt-in sign-in diagnostics](https://github.com/onelegdave/omachat/pull/16) | Pop-out and fixture fixes included in v0.6.3; Google account pairing fix and diagnostics included in v0.6.4; all with original commit authorship |
| [@BZachHuff](https://github.com/BZachHuff) | [Detailed Google Messages report](https://github.com/onelegdave/omachat/issues/14) identifying the empty conversation ID and the upstream change | Report informed the nested-ID fix included in v0.6.3 |
| [@jotapesse](https://github.com/jotapesse) | [Telegram two-step verification report](https://github.com/onelegdave/omachat/issues/13) | Report informed the cloud password sign-in included in v0.6.3 |

Original contributor commits are retained in the integration history. Release
notes name contributors whose work is included in each release. OneLegDave
remains the maintainer. Claude and Codex provided AI assistance with development,
review, and security audits. Codex implemented the Messenger HTTP response and
WebSocket receive limits and their regression tests. Claude implemented the
v0.6.3 Google Messages nested-ID backport, Telegram cloud password sign-in, and
OpenTelemetry update, and the v0.6.4 Messenger registration backport, the
Signal chat-view and Telegram refresh corrections, and the review follow-ups to
the Google account pairing fix; see
[AI assistance](README.md#ai-assistance).
Earlier assistance and upstream copyright notices remain credited.

The maintainer reports successful fresh-install use with Google Messages disabled.
Google Messages was not tested in this acceptance pass. The unified-inbox status
quirk found in that pass is covered by enabled-service and native-panel fixtures.
This feedback does not establish every provider or recovery scenario.

## Vendored license inventory

- [filippo.io/edwards25519/LICENSE](vendor/filippo.io/edwards25519/LICENSE)
- [github.com/andybalholm/brotli/LICENSE](vendor/github.com/andybalholm/brotli/LICENSE)
- [github.com/andybalholm/brotli/flate/LICENSE](vendor/github.com/andybalholm/brotli/flate/LICENSE)
- [github.com/beeper/argo-go/LICENSE](vendor/github.com/beeper/argo-go/LICENSE)
- [github.com/cenkalti/backoff/v4/LICENSE](vendor/github.com/cenkalti/backoff/v4/LICENSE)
- [github.com/cespare/xxhash/v2/LICENSE.txt](vendor/github.com/cespare/xxhash/v2/LICENSE.txt)
- [github.com/coder/websocket/LICENSE.txt](vendor/github.com/coder/websocket/LICENSE.txt)
- [github.com/coreos/go-systemd/v22/LICENSE](vendor/github.com/coreos/go-systemd/v22/LICENSE)
- [github.com/coreos/go-systemd/v22/NOTICE](vendor/github.com/coreos/go-systemd/v22/NOTICE)
- [github.com/dlclark/regexp2/LICENSE](vendor/github.com/dlclark/regexp2/LICENSE)
- [github.com/elliotchance/orderedmap/v3/LICENSE](vendor/github.com/elliotchance/orderedmap/v3/LICENSE)
- [github.com/fatih/color/LICENSE.md](vendor/github.com/fatih/color/LICENSE.md)
- [github.com/ghodss/yaml/LICENSE](vendor/github.com/ghodss/yaml/LICENSE)
- [github.com/go-faster/errors/LICENSE](vendor/github.com/go-faster/errors/LICENSE)
- [github.com/go-faster/jx/LICENSE](vendor/github.com/go-faster/jx/LICENSE)
- [github.com/go-faster/xor/LICENSE](vendor/github.com/go-faster/xor/LICENSE)
- [github.com/go-faster/yaml/LICENSE-APACHE](vendor/github.com/go-faster/yaml/LICENSE-APACHE)
- [github.com/go-faster/yaml/LICENSE-MIT](vendor/github.com/go-faster/yaml/LICENSE-MIT)
- [github.com/go-faster/yaml/NOTICE](vendor/github.com/go-faster/yaml/NOTICE)
- [github.com/godbus/dbus/v5/LICENSE](vendor/github.com/godbus/dbus/v5/LICENSE)
- [github.com/google/go-querystring/LICENSE](vendor/github.com/google/go-querystring/LICENSE)
- [github.com/google/uuid/LICENSE](vendor/github.com/google/uuid/LICENSE)
- [github.com/gotd/ige/LICENSE](vendor/github.com/gotd/ige/LICENSE)
- [github.com/gotd/log/LICENSE](vendor/github.com/gotd/log/LICENSE)
- [github.com/gotd/neo/LICENSE](vendor/github.com/gotd/neo/LICENSE)
- [github.com/gotd/td/LICENSE](vendor/github.com/gotd/td/LICENSE)
- [github.com/icholy/digest/LICENSE](vendor/github.com/icholy/digest/LICENSE)
- [github.com/imroc/req/v3/LICENSE](vendor/github.com/imroc/req/v3/LICENSE)
- [github.com/klauspost/compress/LICENSE](vendor/github.com/klauspost/compress/LICENSE)
- [github.com/klauspost/compress/internal/snapref/LICENSE](vendor/github.com/klauspost/compress/internal/snapref/LICENSE)
- [github.com/klauspost/compress/zstd/internal/xxhash/LICENSE.txt](vendor/github.com/klauspost/compress/zstd/internal/xxhash/LICENSE.txt)
- [github.com/mattn/go-colorable/LICENSE](vendor/github.com/mattn/go-colorable/LICENSE)
- [github.com/mattn/go-isatty/LICENSE](vendor/github.com/mattn/go-isatty/LICENSE)
- [github.com/mattn/go-sqlite3/LICENSE](vendor/github.com/mattn/go-sqlite3/LICENSE)
- [github.com/ogen-go/ogen/LICENSE](vendor/github.com/ogen-go/ogen/LICENSE)
- [github.com/petermattis/goid/LICENSE](vendor/github.com/petermattis/goid/LICENSE)
- [github.com/quic-go/qpack/LICENSE.md](vendor/github.com/quic-go/qpack/LICENSE.md)
- [github.com/quic-go/quic-go/LICENSE](vendor/github.com/quic-go/quic-go/LICENSE)
- [github.com/refraction-networking/utls/LICENSE](vendor/github.com/refraction-networking/utls/LICENSE)
- [github.com/refraction-networking/utls/dicttls/LICENSE](vendor/github.com/refraction-networking/utls/dicttls/LICENSE)
- [github.com/rs/xid/LICENSE](vendor/github.com/rs/xid/LICENSE)
- [github.com/rs/zerolog/LICENSE](vendor/github.com/rs/zerolog/LICENSE)
- [github.com/rs/zerolog/hlog/internal/mutil/LICENSE](vendor/github.com/rs/zerolog/hlog/internal/mutil/LICENSE)
- [github.com/segmentio/asm/LICENSE](vendor/github.com/segmentio/asm/LICENSE)
- [github.com/shopspring/decimal/LICENSE](vendor/github.com/shopspring/decimal/LICENSE)
- [github.com/tidwall/gjson/LICENSE](vendor/github.com/tidwall/gjson/LICENSE)
- [github.com/tidwall/match/LICENSE](vendor/github.com/tidwall/match/LICENSE)
- [github.com/tidwall/pretty/LICENSE](vendor/github.com/tidwall/pretty/LICENSE)
- [github.com/tidwall/sjson/LICENSE](vendor/github.com/tidwall/sjson/LICENSE)
- [github.com/vektah/gqlparser/v2/LICENSE](vendor/github.com/vektah/gqlparser/v2/LICENSE)
- [github.com/yuin/goldmark/LICENSE](vendor/github.com/yuin/goldmark/LICENSE)
- [go.mau.fi/libsignal/LICENSE](vendor/go.mau.fi/libsignal/LICENSE)
- [go.mau.fi/mautrix-gmessages/LICENSE](vendor/go.mau.fi/mautrix-gmessages/LICENSE)
- [go.mau.fi/mautrix-gmessages/LICENSE.exceptions](vendor/go.mau.fi/mautrix-gmessages/LICENSE.exceptions)
- [go.mau.fi/mautrix-meta/LICENSE](vendor/go.mau.fi/mautrix-meta/LICENSE)
- [go.mau.fi/mautrix-meta/LICENSE.exceptions](vendor/go.mau.fi/mautrix-meta/LICENSE.exceptions)
- [go.mau.fi/util/LICENSE](vendor/go.mau.fi/util/LICENSE)
- [go.mau.fi/whatsmeow/LICENSE](vendor/go.mau.fi/whatsmeow/LICENSE)
- [go.mau.fi/zeroconfig/LICENSE](vendor/go.mau.fi/zeroconfig/LICENSE)
- [go.opentelemetry.io/otel/LICENSE](vendor/go.opentelemetry.io/otel/LICENSE)
- [go.opentelemetry.io/otel/metric/LICENSE](vendor/go.opentelemetry.io/otel/metric/LICENSE)
- [go.opentelemetry.io/otel/trace/LICENSE](vendor/go.opentelemetry.io/otel/trace/LICENSE)
- [go.uber.org/atomic/LICENSE.txt](vendor/go.uber.org/atomic/LICENSE.txt)
- [go.uber.org/multierr/LICENSE.txt](vendor/go.uber.org/multierr/LICENSE.txt)
- [go.uber.org/zap/LICENSE](vendor/go.uber.org/zap/LICENSE)
- [golang.org/x/crypto/LICENSE](vendor/golang.org/x/crypto/LICENSE)
- [golang.org/x/exp/LICENSE](vendor/golang.org/x/exp/LICENSE)
- [golang.org/x/image/LICENSE](vendor/golang.org/x/image/LICENSE)
- [golang.org/x/mod/LICENSE](vendor/golang.org/x/mod/LICENSE)
- [golang.org/x/net/LICENSE](vendor/golang.org/x/net/LICENSE)
- [golang.org/x/sync/LICENSE](vendor/golang.org/x/sync/LICENSE)
- [golang.org/x/sys/LICENSE](vendor/golang.org/x/sys/LICENSE)
- [golang.org/x/text/LICENSE](vendor/golang.org/x/text/LICENSE)
- [golang.org/x/tools/LICENSE](vendor/golang.org/x/tools/LICENSE)
- [google.golang.org/protobuf/LICENSE](vendor/google.golang.org/protobuf/LICENSE)
- [gopkg.in/natefinch/lumberjack.v2/LICENSE](vendor/gopkg.in/natefinch/lumberjack.v2/LICENSE)
- [gopkg.in/yaml.v2/LICENSE](vendor/gopkg.in/yaml.v2/LICENSE)
- [gopkg.in/yaml.v2/LICENSE.libyaml](vendor/gopkg.in/yaml.v2/LICENSE.libyaml)
- [gopkg.in/yaml.v2/NOTICE](vendor/gopkg.in/yaml.v2/NOTICE)
- [gopkg.in/yaml.v3/LICENSE](vendor/gopkg.in/yaml.v3/LICENSE)
- [gopkg.in/yaml.v3/NOTICE](vendor/gopkg.in/yaml.v3/NOTICE)
- [maunium.net/go/mautrix/LICENSE](vendor/maunium.net/go/mautrix/LICENSE)
- [rsc.io/qr/LICENSE](vendor/rsc.io/qr/LICENSE)
