# 4. Web Security Hardening and Content Security Policy

Date: 2026-12-04

## Status

Accepted

## Context

The legacy app passed raw strings directly to `Uri.parse(url)` and `launchUrl(uri)` without scheme validation, length bounds, or tab isolation, and `web/index.html` lacked a Content Security Policy (CSP) or `Referrer-Policy`. Furthermore, `android/build/reports/problems/problems-report.html` had been accidentally committed to git.

## Decision

- Introduce pure-Dart `UrlValidator.tryParseAllowed` enforcing an explicit scheme allowlist (`https` with non-empty host and no `userInfo`, and RFC-validated `mailto`), rejecting control characters and URIs exceeding 2048 characters.
- Launch external `https` links in `UrlLauncherService` with `webOnlyWindowName: '_blank'`.
- Add a Flutter-Web-compatible Content Security Policy `<meta>` tag (`object-src 'none'`, `base-uri 'self'`, `form-action 'none'`, strict `script-src`/`connect-src`) and `<meta name="referrer" content="strict-origin-when-cross-origin" />` to `web/index.html`.
- Replace raw `print()` usage with `kDebugMode`-guarded `AppLogger`, remove unused `android/` artifacts, and harden `.gitignore`.

## Consequences

- Protects portfolio visitors against unsafe URI injection, reverse-tabnabbing/referrers, and unintended script/object execution while remaining compatible with Flutter Web CanvasKit/Wasm and GitHub Pages static hosting.
