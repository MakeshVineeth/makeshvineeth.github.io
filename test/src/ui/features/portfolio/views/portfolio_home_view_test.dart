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
      'renders hero, 7 flagship projects, category filters, secondary links, and a11y guidelines',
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
        expect(find.text('6 Apps'), findsOneWidget);
        expect(find.text('6 Open Source'), findsOneWidget);
        expect(find.text('OUR PROJECTS'), findsOneWidget);
        expect(find.text('ContourGen: Survey Contour Map'), findsOneWidget);
        expect(find.text('Calculate RPW: Line Balancing'), findsOneWidget);

        // Negative assertions: removed unmaintained side projects must not appear
        expect(find.text('CoWIN Track Availability'), findsNothing);
        expect(find.text('WikiPreview Fluent Plugin'), findsNothing);
        expect(find.text('DuckDuckGo Fluent Plugin'), findsNothing);
        expect(find.text('UsbEject Fluent Plugin'), findsNothing);
        expect(find.text('Grade Calculator'), findsNothing);

        // Filter by Utilities (Calculator Lite, Solid Color Fills, Flutter Clock, FluentPad)
        await tester.tap(
          find.byKey(const ValueKey<String>('filter-utilities')),
        );
        await tester.pumpAndSettle();
        final Finder scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('FluentPad'),
          250,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('Calculator Lite'), findsOneWidget);
        expect(find.text('Solid Color Fills'), findsOneWidget);
        expect(find.text('Flutter Clock'), findsOneWidget);
        expect(find.text('FluentPad'), findsOneWidget);
        expect(find.text('ContourGen: Survey Contour Map'), findsNothing);

        // Reset filter to All
        final Finder allFilter = find.byKey(
          const ValueKey<String>('filter-all'),
        );
        await tester.scrollUntilVisible(
          allFilter,
          -250,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(allFilter);
        await tester.pumpAndSettle();
        expect(find.text('ContourGen: Survey Contour Map'), findsOneWidget);

        // Toggle dark theme
        expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
        await tester.tap(find.byIcon(Icons.dark_mode_rounded));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

        // Tap primary Play Store card link
        final Finder contourCard = find.byKey(
          const ValueKey<String>('project-card-contourgen'),
        );
        await tester.ensureVisible(contourCard);
        await tester.pumpAndSettle();
        await tester.tap(contourCard);
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'https://play.google.com/store/apps/details?id=com.makeshtech.survey_contour_generator',
        );

        // Tap secondary GitHub link on the same card
        await tester.tap(
          find.byKey(const ValueKey<String>('secondary-link-contourgen')),
        );
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'https://github.com/MakeshVineeth/survey-contour-generator',
        );

        // Scroll to footer and tap Contact Us (copyright notice stays passive)
        await tester.scrollUntilVisible(
          find.text('Contact Us'),
          400,
          scrollable: scrollable,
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
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        final int launchedBeforeCopyright = spyGateway.launched.length;
        await tester.tap(find.text('© 2025 MakeshTech Inc.'));
        await tester.pump();
        expect(spyGateway.launched.length, launchedBeforeCopyright);

        // WCAG accessibility guidelines
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      },
    );
  });
}
