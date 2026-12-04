# MakeshTech Home Page

Official Flutter Web engineering portfolio and project hub for **MakeshTech** ([makeshvineeth.github.io](https://makeshvineeth.github.io/)).

## Featured Projects

- **PORTFOLIO** — Interactive Flutter portfolio supporting Light, Dark, and System Default themes.
- **CoWIN Track Availability** — Open-source vaccine availability tracker using CoWIN Public APIs.
- **FLUTTER CLOCK** — Online World Clock app displaying real-time data and flags via WorldTimeAPI.
- **LINE BALANCING USING RPW** — Ranked Positional Weight Method (RPW) calculator for assembly line balancing.
- **SCCL Logging** — Field-to-cloud geophysical GP logging tool for Exploration Geophysicists.
- **Solid Color Fills** — Open-source solid color device wallpaper utility.
- **Calculator Lite** — Lightweight open-source calculator with History and Currency tabs.

---

## Architecture & Design

Built with **Layered MVVM Architecture** (`core`, `domain`, `data`, `ui`), **Material 3** Light & Dark theming, **Google Fonts** (`Plus Jakarta Sans`, `Inter`, `JetBrains Mono`), pure-Flutter reduced-motion-aware animations, `dart2wasm` + `dart2js` Web compilation, and OWASP Web security hardening.

### C4 Architecture Model

Structurizr DSL definitions live in [docs/architecture/c4/](docs/architecture/c4/workspace.dsl).

#### System Context
![C4 System Context Diagram](docs/architecture/images/c4-context.png)

#### Container Diagram
![C4 Container Diagram](docs/architecture/images/c4-container.png)

#### Component Diagram
![C4 Component Diagram](docs/architecture/images/c4-component.png)

#### Deployment Diagram
![C4 Deployment Diagram](docs/architecture/images/c4-deployment.png)

### Documentation (MkDocs)

- [Documentation Home](docs/index.md) (`mkdocs.yml`)
- [C4 Overview & Structurizr DSLs](docs/architecture/index.md)
- [Architecture Decision Records (ADRs)](docs/adr/index.md)
- [Design System & Typography](docs/design-system.md)
- [Web Security & Hardening](docs/security.md)
- [Development, Testing & Skills](docs/development.md)

### Workspace Agent Skills

- [Conventional Commits Skill](.agents/skills/conventional-commits/SKILL.md)
- [PII & Secrets Scan Skill](.agents/skills/pii-scan/SKILL.md)

## Development & Verification

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test --coverage
flutter build web --release --wasm
```
