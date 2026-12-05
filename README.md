# MakeshTech Home Page

Official Flutter Web engineering portfolio and project hub for **MakeshTech** ([makeshvineeth.github.io](https://makeshvineeth.github.io/)).

## App Preview

### Light Theme
![MakeshTech Hub Light Theme](docs/images/makeshtech-hub-light.png)

### Dark Theme
![MakeshTech Hub Dark Theme](docs/images/makeshtech-hub-dark.png)

## Featured Projects

### Google Play Store Releases
- **ContourGen: Survey Contour Map** — Survey contour map generator building TIN/Delaunay surfaces from Excel data with DXF, AutoLISP, and Civil 3D export.
- **Calculate RPW: Line Balancing** — Offline assembly line balancing calculator using the Helgeson-Birnie Ranked Positional Weight (RPW) method.
- **Calculator Lite** — Fast, privacy-focused open-source calculator with History and live Currency Conversion tabs.
- **Solid Color Fills** — Minimal open-source wallpaper utility for crafting custom solid color Home and Lock screens.
- **Flutter Clock** — Online World Clock displaying real-time global time zones and country flags via WorldTimeAPI.
- **SCCL Logging** — Field-to-cloud geophysical GP logging tool built for Exploration Geophysicists.

### Desktop / Windows
- **FluentPad** — Lightweight modern Notepad application built with C# and Universal Windows Platform (UWP).

## Career, Achievements & Skills

- **Experience Tab**: Animated progression timeline from 2017 to 2026 covering Saxo Bank promotions (`Student Intern` → `Junior Developer` → `Associate / Senior Associate Software Developer`), Amity University, and KL University with official organization links, logos, and quantified org-specific achievements.
- **Skills Tab**: Categorized technical stack spanning 9 engineering domains (`AI-Native Dev`, `Backend & Messaging`, `APIs & Data`, `DevOps & Platform`, `GitOps & Policy`, `Observability`, `Application Security`, `Engineering Practices`, `Frontend & Mobile`) plus certifications.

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
