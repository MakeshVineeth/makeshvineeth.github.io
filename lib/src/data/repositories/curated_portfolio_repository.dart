import '../../domain/models/portfolio_snapshot.dart';
import '../../domain/models/project_category.dart';
import '../../domain/models/project_entry.dart';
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
          label: '© 2025 MakeshTech Inc.',
          kind: SocialLinkKind.copyright,
        ),
      ],
    );
  }
}
