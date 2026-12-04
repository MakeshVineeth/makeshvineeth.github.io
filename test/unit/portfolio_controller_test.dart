import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/features/portfolio/data/repositories/static_portfolio_repository.dart';
import 'package:makesh_gitpage/src/features/portfolio/domain/entities/portfolio_content.dart';
import 'package:makesh_gitpage/src/features/portfolio/domain/services/external_link_launcher.dart';
import 'package:makesh_gitpage/src/features/portfolio/presentation/controllers/portfolio_controller.dart';

class _FakeExternalLinkLauncher implements ExternalLinkLauncher {
  final List<Uri> launchedUris = <Uri>[];
  bool resultToReturn = true;

  @override
  Future<bool> launch(Uri uri) async {
    launchedUris.add(uri);
    return resultToReturn;
  }
}

void main() {
  group('StaticPortfolioRepository', () {
    test('returns exact curated portfolio content', () {
      const StaticPortfolioRepository repository = StaticPortfolioRepository();
      final PortfolioContent content = repository.getPortfolioContent();

      expect(content.appTitle, 'MakeshTech Hub');
      expect(content.projectsSectionTitle, 'OUR PROJECTS');
      expect(content.headerMessages, const <String>[
        'Welcome to MakeshTech Hub.',
        'Take a look below to find our latest works.',
        'Visit Portfolio to know more about me.',
      ]);
      expect(content.projects.length, 7);
      expect(content.projects.first.title, 'PORTFOLIO');
      expect(content.projects.last.title, 'Calculator Lite');
      expect(content.footerLinks.length, 5);
      expect(content.footerLinks.first.isClickable, isTrue);
      expect(content.footerLinks.last.label, '© 2025 MakeshTech Inc.');
      expect(content.footerLinks.last.isClickable, isFalse);
    });
  });

  group('PortfolioController', () {
    test('launches valid https and mailto URLs through ExternalLinkLauncher', () async {
      final _FakeExternalLinkLauncher launcher = _FakeExternalLinkLauncher();
      final PortfolioController controller = PortfolioController(
        repository: const StaticPortfolioRepository(),
        linkLauncher: launcher,
      );

      final bool openedHttps = await controller.openUrl(
        'https://makeshvineeth.github.io/portfolio/',
      );
      final bool openedMail = await controller.openUrl(
        'mailto:makeshvineeth9@gmail.com',
      );

      expect(openedHttps, isTrue);
      expect(openedMail, isTrue);
      expect(launcher.launchedUris.length, 2);
      expect(
        launcher.launchedUris[0].toString(),
        'https://makeshvineeth.github.io/portfolio/',
      );
      expect(
        launcher.launchedUris[1].toString(),
        'mailto:makeshvineeth9@gmail.com',
      );
    });

    test('blocks empty and unsafe URLs before reaching launcher', () async {
      final _FakeExternalLinkLauncher launcher = _FakeExternalLinkLauncher();
      final PortfolioController controller = PortfolioController(
        repository: const StaticPortfolioRepository(),
        linkLauncher: launcher,
      );

      expect(await controller.openUrl(''), isFalse);
      expect(await controller.openUrl('http://insecure.example.com'), isFalse);
      expect(await controller.openUrl('javascript:alert(1)'), isFalse);
      expect(launcher.launchedUris, isEmpty);
    });

    test('refresh notifies listeners', () {
      final _FakeExternalLinkLauncher launcher = _FakeExternalLinkLauncher();
      final PortfolioController controller = PortfolioController(
        repository: const StaticPortfolioRepository(),
        linkLauncher: launcher,
      );

      int notifications = 0;
      controller.addListener(() {
        notifications++;
      });

      controller.refresh();
      expect(notifications, 1);
      controller.dispose();
    });
  });
}
