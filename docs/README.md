# OmaChat documentation

The current stable release is OmaChat v0.6.4, which keeps Google account
pairings working while the browser is open, adds opt-in Google Messages
sign-in diagnostics, makes Messenger pairing work again, and fixes remembering
Signal chat views and Telegram conversations that arrive during a refresh. See
the [v0.6.4 release notes](history/RELEASE-0.6.4.md). It includes the Google
Messages nested-ID fix, Telegram two-step verification, and pop-out fix from
[v0.6.3](history/RELEASE-0.6.3.md). It retains the incoming
Messenger WebSocket limit from [v0.6.2](history/RELEASE-0.6.2.md) and
[WebSocket safety](messenger-websocket-safety.md), and the decoded
Messenger HTTP limits from [v0.6.1](history/RELEASE-0.6.1.md) and
[response safety](messenger-response-safety.md). It includes v0.6.0, which adds
optional Signal support
and starting new direct and group chats, and keeps remote images, names, and
messages away from the shell's decoders. See the
[v0.6.0 release notes](history/RELEASE-0.6.0.md) and
[remote content and the shell](shell-content-safety.md). The
[v0.5.5](history/RELEASE-0.5.5.md) and [v0.5.4](history/RELEASE-0.5.4.md)
release notes cover desktop notification privacy. The
[v0.5.3 release notes](history/RELEASE-0.5.3.md) and
[download safety](media-download-safety.md) cover attachment download limits. The
[v0.5.2](history/RELEASE-0.5.2.md) and [v0.5.1](history/RELEASE-0.5.1.md)
notes cover the clipboard safety fixes, and the
[v0.5.0 release notes](history/RELEASE-0.5.0.md) cover included contributions
and verification limits.

- [Theme screenshots with fictional chats](screenshots/README.md)
- [Marketplace readiness and review limits](marketplace-readiness.md)
- [Release handoff and previous verification records](release-handoff.md)
- [Oldsmaru acceptance record](oldsmaru-checklist.md)

- [Overview, installation, features, and removal](../README.md)
- [Dependencies and optional features](dependencies.md)
- [Google Messages setup and recovery](services/google-messages.md)
- [WhatsApp setup and recovery](services/whatsapp.md)
- [Telegram setup and recovery](services/telegram.md)
- [Messenger setup, limitations, and recovery](services/messenger.md)
- [Signal setup and experimental scope](services/signal.md)
- [Development and release workflow](../CONTRIBUTING.md)
- [Security and local data](../SECURITY.md)
- [Vendored API-key alerts](vendored-key-alerts.md)
- [Credits and third-party notices](../CREDITS.md)
- [Optional service selection proposal](service-selection-plan.md) (historical design; service selection is implemented)
- [Release notes](https://github.com/onelegdave/omachat/releases)
- [Functionality follow-up](feature-roadmap.md)
- [Historical reviews and verification](history/README.md)
