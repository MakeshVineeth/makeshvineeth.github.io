# MakeshTech Home Page

Official Flutter Web portfolio and project hub for **MakeshTech** ([makeshvineeth.github.io](https://makeshvineeth.github.io/)).

## Featured Projects

- **PORTFOLIO** — Interactive Flutter portfolio supporting Light, Dark, and System Default themes.
- **CoWIN Track Availability** — Open-source vaccine availability tracker using CoWIN Public APIs.
- **FLUTTER CLOCK** — Online World Clock app displaying real-time data and flags via WorldTimeAPI.
- **LINE BALANCING USING RPW** — Ranked Positional Weight Method (RPW) calculator for assembly line balancing.
- **SCCL Logging** — Field-to-cloud geophysical GP logging tool for Exploration Geophysicists.
- **Solid Color Fills** — Open-source solid color device wallpaper utility.
- **Calculator Lite** — Lightweight open-source calculator with History and Currency tabs.

---

## Architecture & Engineering

Built with **Feature-First Clean Architecture**, pure-Flutter Dart 3 animations (zero legacy UI animation packages), strict Dart static analysis, OWASP Web security hardening (Content Security Policy, `strict-origin-when-cross-origin` referrer policy, and strict `https`/`mailto` URI validation), and automated architecture/unit/widget/responsive overflow tests.

### C4 Architecture Diagrams

#### System Context
![System Context Diagram](.docs/architecture/context.svg)

#### Container Diagram
![Container Diagram](.docs/architecture/container.svg)

#### Component Diagram
![Component Diagram](.docs/architecture/component.svg)

#### Deployment Diagram
![Deployment Diagram](.docs/architecture/deployment.svg)

### Architecture Decision Records (ADRs)

- [0001 — Feature-First Clean Architecture](.docs/adr/0001-feature-first-clean-architecture.md)
- [0002 — Pure-Flutter Animations & Zero Legacy Dependencies](.docs/adr/0002-pure-flutter-animations-zero-legacy-deps.md)
- [0003 — Modern Flutter Web Bootstrap, Wasm Readiness & CI/CD](.docs/adr/0003-modern-flutter-web-bootstrap-and-wasm.md)
- [0004 — Web Security Hardening & Content Security Policy](.docs/adr/0004-web-security-hardening-and-csp.md)

## Development & Verification

```bash
flutter pub get
flutter analyze
flutter test
flutter build web --release
```
