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
        tester.view.physicalSize = const Size(1280, 1000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final _SpyExternalLinkGateway spyGateway = _SpyExternalLinkGateway();
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(1280, 1000),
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

        // Default System theme follows test light brightness:
        // RPW shows real light screenshots, while dark-only ContourGen omits a preview.
        expect(find.byIcon(Icons.brightness_auto_rounded), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('preview-screenshots-contourgen')),
          findsNothing,
        );
        await tester.ensureVisible(
          find.byKey(
            const ValueKey<String>('preview-screenshots-rpw-line-balancing'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(
            const ValueKey<String>('preview-screenshots-rpw-line-balancing'),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Two-pane tablet view for inputs and balanced workstations',
          ),
          findsOneWidget,
        );
        expect(find.text('1 / 3'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('gallery-next-button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('2 / 3'), findsOneWidget);
        expect(
          find.text('Offline help guide and RPW engineering definitions'),
          findsOneWidget,
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.tap(
          find.byKey(const ValueKey<String>('gallery-close-button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('2 / 3'), findsNothing);

        // Switch via 3-state menu to Dark theme: dark ContourGen screenshots appear
        await tester.tap(
          find.byKey(const ValueKey<String>('theme-mode-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('theme-mode-dark')));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('preview-screenshots-contourgen')),
          findsOneWidget,
        );

        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('preview-screenshots-contourgen')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('preview-screenshots-contourgen')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Interactive TIN & contour canvas with borehole elevations',
          ),
          findsOneWidget,
        );
        expect(find.text('1 / 3'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('gallery-close-button')),
        );
        await tester.pumpAndSettle();

        // Tap primary Play Store card link (Dark mode keeps footer aligned with 2026)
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

        // Scroll cleanly to the footer bottom and tap Contact Us (copyright stays passive)
        await tester.drag(scrollable, const Offset(0, -1400));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Contact Us'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Contact Us'));
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'mailto:makeshvineeth9@gmail.com',
        );

        await tester.ensureVisible(find.text('© 2026 MakeshTech Inc.'));
        await tester.pumpAndSettle();
        final int launchedBeforeCopyright = spyGateway.launched.length;
        await tester.tap(find.text('© 2026 MakeshTech Inc.'));
        await tester.pump();
        expect(spyGateway.launched.length, launchedBeforeCopyright);

        // WCAG accessibility guidelines across visible showcase cards & footer
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      },
    );
  });
}
