---
name: security-flutter
description: Flutter security rules for {{PROJECT}} — use when reviewing security, implementing auth/session/token/storage/logging/network code, touching permissions, preparing release builds, or hardening. Grounded in constitution §4 and engineering §2/§6/§6a.
---

# Flutter security

Project rules win over generic advice. This skill links its sources instead of restating them: `constitution.md` §4, `engineering.md` §2 / §6 / §6a, `architecture.md` §4, the release runbook, and the security `D-nnn` entries. When a source changes, the source wins — update this checklist in the same change.

## Credentials and storage

- Tokens only in the auth SDK cache or `flutter_secure_storage` (Keychain/Keystore), written and read in **one** place in the auth layer. Never SharedPreferences, files, logs, URLs, or the repo. Passwords are never stored.
- Bearer attached only by the backend's auth interceptor. Define (as `D-nnn` + spec rules) what 401, 403, refresh failure, and offline do — 403 ≠ logout. One refresh on 401, single-flight.
- File/media hosts get no token (plain `Dio`).
- Sign-out wipes session data and caches; keeps locale/preferences.
- Features never import auth-SDK or transport types.

## Secrets and config

- Public client (PKCE, no `client_secret`). `*Config` files ship in the binary — `engineering.md` §6a lists what's allowed.
- `.env*` gitignored and denied to the agent; config via static `*Config` files.

## Network

- HTTPS only (LAN `http://` only in `DevConfig` for local machines).
- All HTTP via the backend's `*_service` + path catalog + shared error mapper; timeouts set.
- Never a `badCertificateCallback` that returns true. Certificate pinning only as a decision — ask first.

## Logging and privacy

- Production logs: no tokens, `Authorization`/`Cookie` headers, coordinates, or emails (exceptions only as `D-nnn`).
- Location captured only when the feature needs it; documents not stored permanently on device.
- Repo samples fictional only; live dumps to `reference/local/` / `*.live.json`; check with `bash scripts/sdd/docs_privacy_scan.sh`. Real identities that must never return → `scripts/sdd/privacy-banned.local.txt`.

## Auth UX

No embedded WebView login. Biometrics are a second layer, never an identity provider. Client checks are UX only; security/money rules are re-enforced server-side.

## Release

Prod: Dart `--obfuscate --split-debug-info=<dir outside the listing>` + Android R8 minify/shrink with ProGuard rules; keep debug-info for crash symbolication. Keystores and signing files never committed.

## Review checklist

- [ ] Tokens only in secure storage / auth SDK cache, one read/write place
- [ ] No secrets in `*Config`, assets, or prod dart-defines
- [ ] HTTPS only; prod network logging off
- [ ] No PII/tokens/coordinates in logs or committed samples (privacy scan green)
- [ ] Minimal Android/iOS permissions, requested only when needed
- [ ] Error messages mapped from codes (`error_message_lint.sh` green)
- [ ] Prod build obfuscated + R8

For a diff-based pass also run the built-in `/security-review`.
