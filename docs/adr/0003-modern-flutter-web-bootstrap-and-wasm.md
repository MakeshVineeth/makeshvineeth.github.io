# 3. Modern Flutter Web Bootstrap, Wasm Readiness, and CI/CD

Date: 2026-12-04

## Status

Accepted

## Context

Legacy `web/index.html` used the deprecated Flutter 2.x manual JS loader and placeholder metadata, with no automated CI/CD verification pipeline.

## Decision

- Use `<script src="flutter_bootstrap.js" async></script>`, `<base href="$FLUTTER_BASE_HREF" />`, SEO/Open Graph tags, `favicon.png`, `manifest.json`, and `robots.txt`.
- Keep Dart code free of `dart:html` and `dart:js` so `flutter build web --release --wasm` outputs both `dart2wasm` (`skwasm`) and `dart2js` (`canvaskit`) targets.
- Automate `flutter analyze`, `flutter test`, `--wasm` builds, and symbol pruning via `.github/workflows/deploy.yml`.

## Consequences

- Serves WebAssembly on WasmGC-capable browsers with automatic JS fallback.
- Automated quality gates guard every deployment to `gh-pages`.
