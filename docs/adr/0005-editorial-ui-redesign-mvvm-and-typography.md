# 5. Editorial UI Redesign, MVVM ViewModel, and Typography

Date: 2026-12-04

## Status

Accepted

## Context

The previous full-bleed blue split layout lacked visual hierarchy, category discovery, dark mode support, and modern web typography suitable for an engineering portfolio.

## Decision

- Redesign the interface as an editorial single-page portfolio (`PortfolioHomeView`) with sticky navigation (`PortfolioTopBar`), hero section (`PortfolioHeroSection`), filterable 1/2/3-column grid (`ProjectsShowcaseSection`), interactive hover/focus project cards (`PortfolioProjectCard`), and structured footer (`PortfolioFooterSection`).
- Adopt `google_fonts` pairing `Plus Jakarta Sans` (headings), `Inter` (body/UI), and `JetBrains Mono` (eyebrow/tags/metrics) with tabular figures.
- Support both Light and Dark themes via `PortfolioColors` `ThemeExtension` toggled from `PortfolioViewModel`.
- Upgrade to Dart `^3.13.0` to leverage `enum` primary constructors, `const new` constructors, and `sealed` `LaunchOutcome` pattern matching.

## Consequences

- Delivers responsive zero-overflow rendering from `320x568` mobile to `1920x1080` desktop in both Light and Dark themes.
- Updates `web/index.html` CSP to permit `https://fonts.googleapis.com` and `https://fonts.gstatic.com` for `google_fonts`.
