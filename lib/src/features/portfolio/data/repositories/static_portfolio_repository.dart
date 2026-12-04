import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/footer_link.dart';
import '../../domain/entities/portfolio_content.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/portfolio_repository.dart';

/// Static repository providing the curated MakeshTech Hub portfolio content.
class StaticPortfolioRepository implements PortfolioRepository {
  const StaticPortfolioRepository();

  @override
  PortfolioContent getPortfolioContent() {
    return const PortfolioContent(
      appTitle: AppConstants.appTitle,
      headerMessages: <String>[
        'Welcome to MakeshTech Hub.',
        'Take a look below to find our latest works.',
        'Visit Portfolio to know more about me.',
      ],
      projectsSectionTitle: 'OUR PROJECTS',
      projects: <Project>[
        Project(
          title: 'PORTFOLIO',
          url: 'https://makeshvineeth.github.io/portfolio/',
          description:
              'Portfolio made using Flutter. Supports both Dark and Light Modes. You can even set theme to System Default by long-pressing the Theme Button.',
        ),
        Project(
          title: 'CoWIN Track Availability',
          url: 'https://github.com/MakeshVineeth/cowin_track_availability',
          description:
              'An Open-Source App that can track Vaccines in India using CoWIN APIs. Supports Vaccine Availability alerts and ability to add multiple locations to search for the vaccines. Retrieves data directly from the CoWIN Public APIs.',
        ),
        Project(
          title: 'FLUTTER CLOCK',
          url:
              'https://play.google.com/store/apps/details?id=com.makeshtech.clock',
          description:
              'A sleek looking Online World Clock App that displays real time data along with corresponding flags using the WorldTimeAPI.',
        ),
        Project(
          title: 'LINE BALANCING USING RPW',
          url: 'https://makeshvineeth.github.io/ranked_positional_weight_method',
          description:
              'An App that calculates the Ranked Positional Weight Method (RPW), it can be used to develop and balance an assembly line. Values are to be separated by spaces.',
        ),
        Project(
          title: 'SCCL Logging',
          url:
              'https://play.google.com/store/apps/details?id=com.makeshtech.sccl_logging',
          description:
              'An App designed for Exploration Geophysicists for uploading the logistic details of GP Logging directly from the field with the help of Cloud. It can be later retrieved as per management requirements.',
        ),
        Project(
          title: 'Solid Color Fills',
          url:
              'https://play.google.com/store/apps/details?id=com.makeshtech.solid_color_fills',
          description:
              'Make your device colorful using Solid Color Fills! An Open-Source app that can set your favourite color as device wallpaper.',
        ),
        Project(
          title: 'Calculator Lite',
          url:
              'https://play.google.com/store/apps/details?id=com.makeshtech.calculator_lite',
          description:
              'An Open-Source Calculator that does all the calculations for you. No bloat, just the essentials: Calculator, History & Currency Tabs.',
        ),
      ],
      footerLinks: <FooterLink>[
        FooterLink(
          label: 'Contact Us',
          url: 'mailto:makeshvineeth9@gmail.com',
        ),
        FooterLink(
          label: 'Privacy Policy',
          url: 'https://makeshvineeth.github.io/privacy_policy/',
        ),
        FooterLink(
          label: 'Play Store',
          url: 'https://play.google.com/store/apps/dev?id=6977904785627641800',
        ),
        FooterLink(
          label: 'LinkedIn',
          url: 'https://www.linkedin.com/in/makeshvineeth/',
        ),
        FooterLink(label: '© 2025 MakeshTech Inc.'),
      ],
    );
  }
}
