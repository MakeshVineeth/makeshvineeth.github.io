# 3. Modern Flutter Web Bootstrap, Wasm Readiness, and CI/CD

Date: 2026-12-04

## Status

Accepted

## Context

`web/index.html` used the deprecated Flutter 2.x manual `serviceWorkerVersion = null` and `loadMainDartJs()` loader, contained placeholder metadata (`"A new Flutter project."`), left `favicon.png` unlinked, and used generic `manifest.json` defaults. No automated CI/CD pipeline existed on `master`; builds were previously pushed manually to `gh-pages`.

## Decision

- Upgrade `web/index.html` to `<script src="flutter_bootstrap.js" async></script>` with `<base href="$FLUTTER_BASE_HREF" />`, `lang="en"`, responsive viewport metadata, `favicon.png`, Open Graph/Twitter metadata, and the preserved `.loading`/`.loader` CSS preloader (with `prefers-reduced-motion` support).
- Update `web/manifest.json` with accurate `MakeshTech Hub` branding and add `web/robots.txt`.
- Keep all Dart code free of `dart:html` and `dart:js` so both JS (`flutter build web --release`) and WebAssembly (`flutter build web --release --wasm`) targets compile cleanly.
- Add `.github/workflows/deploy.yml` to run `flutter analyze`, `flutter test`, `flutter build web --release`, and deploy to `gh-pages` on pushes to `master`.

## Consequences

- Eliminates deprecated Flutter web bootstrap warnings and unlocks Wasm/modern service-worker caching.
- Automates quality gates before every production GitHub Pages deployment.
