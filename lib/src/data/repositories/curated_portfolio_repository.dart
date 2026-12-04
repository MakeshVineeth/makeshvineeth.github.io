import '../../domain/models/portfolio_snapshot.dart';
import '../../domain/models/project_category.dart';
import '../../domain/models/project_entry.dart';
import '../../domain/models/social_link.dart';
import '../../domain/repositories/portfolio_catalog_repository.dart';

/// Static repository serving the curated MakeshTech Hub engineering portfolio.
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
      subtitle: 'Flutter applications, cloud-connected field tools, and open-source utilities built with clean architecture.',
      taglineMessages: <String>[
        'Welcome to MakeshTech Hub.',
        'Take a look below to find our latest works.',
        'Visit Portfolio to know more about me.',
      ],
      projects: <ProjectEntry>[
        ProjectEntry(
          id: 'portfolio',
          title: 'PORTFOLIO',
          summary: 'Portfolio made using Flutter. Supports both Dark and Light Modes. You can even set theme to System Default by long-pressing the Theme Button.',
          url: 'https://makeshvineeth.github.io/portfolio/',
          category: ProjectCategory.webApps,
          tags: <String>['Flutter Web', 'Theming'],
          platformLabel: 'Web App',
          isFeatured: true,
        ),
        ProjectEntry(
          id: 'cowin-tracker',
          title: 'CoWIN Track Availability',
          summary: 'An Open-Source App that can track Vaccines in India using CoWIN APIs. Supports Vaccine Availability alerts and ability to add multiple locations to search for the vaccines. Retrieves data directly from the CoWIN Public APIs.',
          url: 'https://github.com/MakeshVineeth/cowin_track_availability',
          category: ProjectCategory.openSource,
          tags: <String>['Open Source', 'CoWIN API'],
          platformLabel: 'GitHub',
          isFeatured: true,
        ),
        ProjectEntry(
          id: 'flutter-clock',
          title: 'FLUTTER CLOCK',
          summary: 'A sleek looking Online World Clock App that displays real time data along with corresponding flags using the WorldTimeAPI.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.clock',
          category: ProjectCategory.mobileApps,
          tags: <String>['Play Store', 'WorldTimeAPI'],
          platformLabel: 'Play Store',
        ),
        ProjectEntry(
          id: 'rpw-line-balancing',
          title: 'LINE BALANCING USING RPW',
          summary: 'An App that calculates the Ranked Positional Weight Method (RPW), it can be used to develop and balance an assembly line. Values are to be separated by spaces.',
          url:
              'https://makeshvineeth.github.io/ranked_positional_weight_method',
          category: ProjectCategory.webApps,
          tags: <String>['Web App', 'RPW Algorithm'],
          platformLabel: 'Web App',
        ),
        ProjectEntry(
          id: 'sccl-logging',
          title: 'SCCL Logging',
          summary: 'An App designed for Exploration Geophysicists for uploading the logistic details of GP Logging directly from the field with the help of Cloud. It can be later retrieved as per management requirements.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.sccl_logging',
          category: ProjectCategory.mobileApps,
          tags: <String>['Play Store', 'Cloud Field App'],
          platformLabel: 'Play Store',
          isFeatured: true,
        ),
        ProjectEntry(
          id: 'solid-color-fills',
          title: 'Solid Color Fills',
          summary: 'Make your device colorful using Solid Color Fills! An Open-Source app that can set your favourite color as device wallpaper.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.solid_color_fills',
          category: ProjectCategory.openSource,
          tags: <String>['Open Source', 'Play Store'],
          platformLabel: 'Play Store',
        ),
        ProjectEntry(
          id: 'calculator-lite',
          title: 'Calculator Lite',
          summary: 'An Open-Source Calculator that does all the calculations for you. No bloat, just the essentials: Calculator, History & Currency Tabs.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.calculator_lite',
          category: ProjectCategory.openSource,
          tags: <String>['Open Source', 'Play Store'],
          platformLabel: 'Play Store',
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
