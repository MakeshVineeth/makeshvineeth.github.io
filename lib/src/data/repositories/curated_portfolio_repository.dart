import '../../domain/models/portfolio_snapshot.dart';
import '../../domain/models/project_category.dart';
import '../../domain/models/project_entry.dart';
import '../../domain/models/project_screenshot.dart';
import '../../domain/models/social_link.dart';
import '../../domain/repositories/portfolio_catalog_repository.dart';

/// Static repository serving MakeshTech Hub's curated Google Play releases.
class CuratedPortfolioRepository implements PortfolioCatalogRepository {
  /// Creates a [CuratedPortfolioRepository].
  const CuratedPortfolioRepository();

  @override
  PortfolioSnapshot loadPortfolio() {
    return const PortfolioSnapshot(
      appTitle: 'MakeshTech Hub',
      brandName: 'MakeshTech',
      eyebrowLabel: 'SOFTWARE ENGINEERING PORTFOLIO',
      headline: 'MakeshTech Hub',
      subtitle: 'Production Google Play releases, engineering calculators, and open-source Flutter & Windows apps built with clean architecture.',
      taglineMessages: <String>[
        'Welcome to MakeshTech Hub.',
        'Explore our production Google Play & open-source Flutter apps.',
        'Built for engineers, surveyors, and everyday utility.',
      ],
      projects: <ProjectEntry>[
        ProjectEntry(
          id: 'contourgen',
          title: 'ContourGen: Survey Contour Map',
          summary: 'Survey contour map generator building TIN and Delaunay surfaces from Excel data with DXF, AutoLISP, and Civil 3D export.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.survey_contour_generator',
          primaryCategory: ProjectCategory.engineering,
          categories: <ProjectCategory>{
            ProjectCategory.engineering,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'TIN/Delaunay', 'DXF Export'],
          platformLabel: 'Play Store',
          secondaryUrl:
              'https://github.com/MakeshVineeth/survey-contour-generator',
          secondaryLabel: 'GitHub',
          isFeatured: true,
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/contourgen-dark-01.webp',
              caption:
                  'Interactive TIN & contour canvas with borehole elevations',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/contourgen-dark-02.webp',
              caption: 'Terrain slope overview and live Delaunay visualizer',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/contourgen-dark-03.webp',
              caption: 'AutoLISP, Civil 3D, DXF R12, and PNG export dialog',
            ),
          ],
        ),
        ProjectEntry(
          id: 'rpw-line-balancing',
          title: 'Calculate RPW: Line Balancing',
          summary: 'Offline assembly line balancing calculator using the Helgeson-Birnie Ranked Positional Weight (RPW) method for Android, Web, and Desktop.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.rpw',
          primaryCategory: ProjectCategory.engineering,
          categories: <ProjectCategory>{
            ProjectCategory.engineering,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'RPW Method', 'Offline'],
          platformLabel: 'Play Store',
          secondaryUrl:
              'https://makeshvineeth.github.io/ranked_positional_weight_method',
          secondaryLabel: 'Web App',
          isFeatured: true,
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-light-01.webp',
              caption:
                  'Two-pane tablet view for inputs and balanced workstations',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-light-02.webp',
              caption: 'Offline help guide and RPW engineering definitions',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-light-03.webp',
              caption: 'Mobile workstation results and efficiency summary',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-dark-01.webp',
              caption:
                  'High-contrast dark tablet mode with one-tap report export',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-dark-02.webp',
              caption: 'Dark Material 3 results summary on mobile',
            ),
          ],
        ),
        ProjectEntry(
          id: 'calculator-lite',
          title: 'Calculator Lite',
          summary: 'Fast, privacy-focused open-source calculator with Calculator, History, and live Currency Conversion tabs.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.calculator_lite',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'Open Source', 'Currency'],
          platformLabel: 'Play Store',
          secondaryUrl: 'https://github.com/MakeshVineeth/calculator_lite',
          secondaryLabel: 'GitHub',
          isFeatured: true,
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/calculator-lite-light-01.webp',
              caption:
                  'Unified 8-column scientific keypad on widescreen tablets',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/calculator-lite-light-02.webp',
              caption: 'Live exchange rates across 180+ world currencies',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/calculator-lite-light-03.webp',
              caption:
                  'Searchable calculation history with Excel (.xlsx) export',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/calculator-lite-dark-01.webp',
              caption: 'True AMOLED dark scientific keypad in landscape',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/calculator-lite-dark-02.webp',
              caption: 'Dark blurred currency selector with country flags',
            ),
          ],
        ),
        ProjectEntry(
          id: 'solid-color-fills',
          title: 'Solid Color Fills',
          summary: 'Minimal open-source wallpaper utility to craft and apply custom solid colors to Home and Lock screens.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.solid_color_fills',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'Open Source', 'Wallpapers'],
          platformLabel: 'Play Store',
          secondaryUrl: 'https://github.com/MakeshVineeth/solid_color_fills',
          secondaryLabel: 'GitHub',
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/solid-color-fills-light-01.webp',
              caption: 'Adaptive tablet collections grid with live search',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/solid-color-fills-light-02.webp',
              caption: 'Large-screen 4-column wallpaper swatch library',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/solid-color-fills-dark-01.webp',
              caption: 'True AMOLED dark collections browser',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/solid-color-fills-dark-02.webp',
              caption: 'Material tone studio with instant color swatches',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/solid-color-fills-dark-03.webp',
              caption: 'Infinite random solid-color feed in dark theme',
            ),
          ],
        ),
        ProjectEntry(
          id: 'flutter-clock',
          title: 'Flutter Clock',
          summary: 'Online World Clock displaying real-time global time zones and corresponding country flags via WorldTimeAPI.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.clock',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'WorldTimeAPI', 'Open Source'],
          platformLabel: 'Play Store',
          secondaryUrl: 'https://github.com/MakeshVineeth/world_clock',
          secondaryLabel: 'GitHub',
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/flutter-clock-light-01.webp',
              caption: 'Daytime sunset lake scene with bold tabular numerals',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/flutter-clock-light-02.webp',
              caption: 'Searchable global timezone list with crisp SVG country flags',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/flutter-clock-dark-01.webp',
              caption: 'Starry mountain nightstand display after sunset',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/flutter-clock-dark-02.webp',
              caption: 'High-contrast dark world clock across time zones',
            ),
          ],
        ),
        ProjectEntry(
          id: 'sccl-logging',
          title: 'SCCL Logging',
          summary: 'Field-to-cloud geophysical GP logging tool built for Exploration Geophysicists to capture and retrieve operational logistics.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.sccl_logging',
          primaryCategory: ProjectCategory.engineering,
          categories: <ProjectCategory>{ProjectCategory.engineering},
          tags: <String>['Flutter', 'Cloud', 'Geophysics'],
          platformLabel: 'Play Store',
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-light-01.webp',
              caption: 'Tablet borehole logging form with validation and area picker',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-light-02.webp',
              caption: 'Two-column searchable Cloud Firestore logging history',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-light-03.webp',
              caption:
                  'Desktop & Chromebook workspace layout with navigation rail',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-dark-01.webp',
              caption:
                  'Dark export summary with date range filters and live totals',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-dark-02.webp',
              caption: 'Low-glare dark borehole logging form for field work',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-dark-03.webp',
              caption: 'Dark multi-column history explorer with search',
            ),
          ],
        ),
        ProjectEntry(
          id: 'fluent-pad',
          title: 'FluentPad',
          summary: 'Lightweight modern Notepad application built with C# and Universal Windows Platform (UWP).',
          url: 'https://github.com/MakeshVineeth/FluentPad',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['C#', 'UWP', 'Desktop'],
          platformLabel: 'GitHub',
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/fluent-pad-dark-01.webp',
              caption:
                  'Fluent Design UWP Notepad interface in dark Acrylic mode',
            ),
          ],
        ),
      ],
      socialLinks: <SocialLink>[
        SocialLink(
          label: 'Contact Us',
          kind: SocialLinkKind.email,
          url: 'mailto:makeshvineeth9@gmail.com',
        ),
        SocialLink(
          label: 'Privacy Policy',
          kind: SocialLinkKind.privacy,
          url: 'https://makeshvineeth.github.io/privacy_policy/',
        ),
        SocialLink(
          label: 'Play Store',
          kind: SocialLinkKind.playStore,
          url: 'https://play.google.com/store/apps/dev?id=6977904785627641800',
        ),
        SocialLink(
          label: 'LinkedIn',
          kind: SocialLinkKind.linkedIn,
          url: 'https://www.linkedin.com/in/makeshvineeth/',
        ),
        SocialLink(
          label: '© 2026 MakeshTech Inc.',
          kind: SocialLinkKind.copyright,
        ),
      ],
    );
  }
}
