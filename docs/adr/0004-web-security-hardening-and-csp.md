# 4. Web Security Hardening and Content Security Policy

Date: 2026-12-04

## Status

Accepted

## Context

Static GitHub Pages hosting relies on client-side controls and `<meta>` security headers to prevent unsafe URI injection, tab-opener leaks, and unintended script execution.

## Decision

- Enforce `UrlSecurityPolicy.parseAllowedUri` (`https` with non-empty host and no `userInfo`; strict `mailto` with no authority, query, fragment, or `..`) across both `PortfolioViewModel` and `UrlLauncherGateway`.
- Launch external `https` links with `webOnlyWindowName: '_blank'`.
- Maintain strict CSP (`default-src 'self'`, `object-src 'none'`, `base-uri 'self'`, `form-action 'none'`, no `script-src 'unsafe-inline'`) and `strict-origin-when-cross-origin` referrer policy in `web/index.html`.
- Enforce PII & secrets scanning via `.agents/skills/pii-scan/SKILL.md`.

## Consequences

- Prevents unsafe scheme execution (`javascript:`, `data:`, `http:`) and protects repository hygiene.
