---
name: add-project
description: End-to-end guide to adding a new Google Play or open-source project to MakeshTech Hub with real screenshots, release dates, impact ranking, tests, and version sync.
---

# Add Portfolio Project Skill

## Workflow

Follow these steps whenever adding or updating a flagship project in MakeshTech Hub:

1. **Gather Live Metadata**:
   - **Google Play Store**: Fetch the app listing (`https://play.google.com/store/apps/details?id=<package>&hl=en`) to read the official **Updated on** date (`MMM d, yyyy`) -> set `lastUpdatedLabel` and numeric `lastUpdatedSortKey` (`YYYYMMDD`).
   - **Open Source / GitHub**: Check the repository's latest `pushed_at` timestamp via the GitHub REST API (`https://api.github.com/repos/MakeshVineeth/<repo>`). For projects without a Play Store listing, use the latest commit/release date.
2. **Capture Real Screenshots**:
   - Collect real unedited app captures in Light and Dark themes (never use AI-generated or synthetic mockups). Single-theme apps use their real theme captures and fall back gracefully.
   - Optimize as `.webp` under `assets/screenshots/<project-slug>-<light|dark>-0N.webp` (max 1200px, quality ~86).
   - For desktop/windowed apps with critical top menus or headers, set `alignTop: true` on `ProjectScreenshot` so cards crop from the top edge.
3. **Author Recruiter-Focused Copy & Ordering**:
   - Add the `ProjectEntry` to `CuratedPortfolioRepository.loadPortfolio()` with concise, impact-oriented copy highlighting engineering outcomes and real technologies.
   - Assign a unique `impactRank` (`1` = flagship highest impact) for the **Most Impactful** sort mode.
   - Never hardcode counts in UI widgets — `PortfolioSnapshot` and `PortfolioViewModel` compute category, Play Store, and open-source totals dynamically.
4. **Update Tests & Release Status**:
   - Update expected project counts and asset checks in `test/src/data/repositories/curated_portfolio_repository_test.dart`, `test/src/ui/features/portfolio/view_models/portfolio_view_model_test.dart`, and `test/src/ui/features/portfolio/views/portfolio_home_view_test.dart`.
   - Run `.agents/skills/update-release-status/SKILL.md` to bump the site version and date.
   - Run `.agents/skills/pii-scan/SKILL.md`, `dart format`, `flutter analyze --fatal-infos`, `flutter test --coverage`, and `flutter build web --release --wasm`.
