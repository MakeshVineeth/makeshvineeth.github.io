# Design System & Typography

MakeshTech Hub uses a cohesive Material 3 editorial palette (`PortfolioColors`) and three-font typographic scale (`PortfolioTypography`) loaded via `google_fonts`.

## Color Palette

| Token | Light Mode | Dark Mode | Role |
|---|---|---|---|
| `canvas` | `#F8FAFC` | `#0B1120` | Primary scaffold background |
| `surface` | `#FFFFFF` | `#111827` | Hero container and project cards |
| `surfaceMuted` | `#F1F5F9` | `#1E293B` | Tag chips and icon button surfaces |
| `border` | `#E2E8F0` | `#1E293B` | Card and hairline dividers |
| `inkPrimary` | `#0F172A` | `#F8FAFC` | Headings and primary labels |
| `inkSecondary` | `#475569` | `#CBD5E1` | Descriptions and metadata |
| `accent` | `#2563EB` | `#38BDF8` | Brand highlights, active filters, CTAs |
| `footerBg` | `#0F172A` | `#060913` | Footer band surface |

## Typography (`google_fonts`)

- **Display & Headings**: `Plus Jakarta Sans` (Weights `700`–`800`, tight tracking).
- **Body & UI Controls**: `Inter` (Weights `400`–`600`, `FontFeature.tabularFigures()`).
- **Eyebrows, Tags & Counters**: `JetBrains Mono` (Weights `500`–`700`, `FontFeature.tabularFigures()`).

## Responsive Breakpoints

- `< 640px`: Single-column project stack, compact padding (`20px`), compact hero scale.
- `640px – 1039px`: 2-column equal-height card rows (`IntrinsicHeight`), `32px` padding.
- `>= 1040px`: 3-column equal-height card rows within `1160px` max width (`MaxWidthSection`).
