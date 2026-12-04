# Web Security & Hardening

MakeshTech Hub applies defense-in-depth for static Flutter Web delivery on GitHub Pages.

## Outbound URI Validation

- `UrlSecurityPolicy.parseAllowedUri` trims input, rejects ASCII control characters and strings longer than 2048 characters, and enforces an explicit scheme allowlist (`https`, `mailto`).
- `https` URIs require a non-empty host and no embedded `userInfo`.
- `mailto` URIs reject authority components, query strings, fragments, and consecutive dots (`..`), and match a strict email regex.
- `UrlLauncherGateway` re-validates every `Uri` and opens `https` links with `webOnlyWindowName: '_blank'`.

## Browser Policies (`web/index.html`)

- **Content Security Policy**: Restricts `default-src 'self'`, `object-src 'none'`, `base-uri 'self'`, `form-action 'none'`, and omits `script-src 'unsafe-inline'`. Permits `https://www.gstatic.com` (CanvasKit/Skwasm), `https://fonts.googleapis.com` / `https://fonts.gstatic.com` (`google_fonts`), and `blob:` workers for `skwasm`.
- **Referrer Policy**: `<meta name="referrer" content="strict-origin-when-cross-origin" />`.

## PII & Secrets Hygiene

Run the `.agents/skills/pii-scan/SKILL.md` checks before every commit to verify zero credentials, private keys, or unintended personal data exist in tracked files.
