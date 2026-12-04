import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makesh_gitpage/src/app.dart';
import 'package:makesh_gitpage/src/domain/models/launch_outcome.dart';
import 'package:makesh_gitpage/src/domain/services/external_link_gateway.dart';
import 'package:material_ui/material_ui.dart';

class _SpyExternalLinkGateway implements ExternalLinkGateway {
  final List<Uri> launched = <Uri>[];

  @override
  Future<LaunchOutcome> openExternalUri(Uri uri) async {
    launched.add(uri);
    return LaunchSucceeded(uri);
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('PortfolioHomeView widget & interaction tests', () {
    testWidgets(
      'renders hero, projects, category filters, theme toggle, and footer links',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final _SpyExternalLinkGateway spyGateway = _SpyExternalLinkGateway();
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(1280, 900),
              disableAnimations: true,
            ),
            child: PortfolioApp(linkGateway: spyGateway),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('MakeshTech Hub'), findsOneWidget);
        expect(find.text('OUR PROJECTS'), findsOneWidget);
        expect(find.text('PORTFOLIO'), findsOneWidget);
        expect(find.text('CoWIN Track Availability'), findsOneWidget);
        expect(find.text('Calculator Lite'), findsOneWidget);

        // Filter by Web Apps
        await tester.tap(find.byKey(const ValueKey<String>('filter-webApps')));
        await tester.pumpAndSettle();
        expect(find.text('PORTFOLIO'), findsOneWidget);
        expect(find.text('LINE BALANCING USING RPW'), findsOneWidget);
        expect(find.text('Calculator Lite'), findsNothing);

        // Reset filter to All
        await tester.tap(find.byKey(const ValueKey<String>('filter-all')));
        await tester.pumpAndSettle();
        expect(find.text('Calculator Lite'), findsOneWidget);

        // Toggle dark theme
        expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
        await tester.tap(find.byIcon(Icons.dark_mode_rounded));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

        // Tap project card to launch URI
        final Finder portfolioCard = find.byKey(
          const ValueKey<String>('project-card-portfolio'),
        );
        await tester.ensureVisible(portfolioCard);
        await tester.pumpAndSettle();
        await tester.tap(portfolioCard);
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'https://makeshvineeth.github.io/portfolio/',
        );

        // Scroll to footer and tap Contact Us (non-clickable copyright stays passive)
        await tester.scrollUntilVisible(
          find.text('Contact Us'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Contact Us'));
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'mailto:makeshvineeth9@gmail.com',
        );

        await tester.scrollUntilVisible(
          find.text('© 2025 MakeshTech Inc.'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        final int launchedBeforeCopyright = spyGateway.launched.length;
        await tester.tap(find.text('© 2025 MakeshTech Inc.'));
        await tester.pump();
        expect(spyGateway.launched.length, launchedBeforeCopyright);

        // WCAG accessibility guidelines (tap targets, labels, text contrast)
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      },
    );
  });
}
