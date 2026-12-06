import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makesh_gitpage/src/app.dart';
import 'package:makesh_gitpage/src/domain/models/launch_outcome.dart';
import 'package:makesh_gitpage/src/domain/services/external_link_gateway.dart';
import 'package:material_ui/material_ui.dart';

class _NoOpGateway implements ExternalLinkGateway {
  @override
  Future<LaunchOutcome> openExternalUri(Uri uri) async => LaunchSucceeded(uri);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  const List<Size> viewports = <Size>[
    Size(320, 568),
    Size(390, 844),
    Size(673, 841),
    Size(800, 1280),
    Size(1280, 800),
    Size(1920, 1080),
  ];

  group('Cross-device responsive layout & theme matrix', () {
    for (final ThemeMode themeMode in <ThemeMode>[
      ThemeMode.light,
      ThemeMode.dark,
    ]) {
      for (final Size size in viewports) {
        testWidgets(
          'renders without overflow at ${size.width.toInt()}x${size.height.toInt()} (${themeMode.name})',
          (WidgetTester tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(size: size, disableAnimations: true),
                child: PortfolioApp(
                  linkGateway: _NoOpGateway(),
                  initialThemeMode: themeMode,
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('MakeshTech Hub'), findsOneWidget);

            final Finder scrollable = find.byType(Scrollable).first;
            await tester.scrollUntilVisible(
              find.text('Our projects'),
              300,
              scrollable: scrollable,
            );
            await tester.pumpAndSettle();
            expect(find.text('Our projects'), findsOneWidget);

            final String copyrightText =
                '© ${DateTime.now().year} MakeshTech Inc.';
            await tester.scrollUntilVisible(
              find.text(copyrightText),
              400,
              scrollable: scrollable,
            );
            await tester.pumpAndSettle();
            expect(find.text(copyrightText), findsOneWidget);

            final String expKey = size.width >= 860
                ? 'nav-tab-experience'
                : 'bottom-tab-experience';
            await tester.tap(find.byKey(ValueKey<String>(expKey)));
            await tester.pumpAndSettle();
            expect(find.text('Vineeth Makesh'), findsOneWidget);
            if (size.width < 820) {
              expect(
                find.byKey(
                  const ValueKey<String>(
                    'mobile-timeline-node-saxo-senior-associate',
                  ),
                ),
                findsOneWidget,
              );
            }

            final String skillsKey = size.width >= 860
                ? 'nav-tab-skills'
                : 'bottom-tab-skills';
            await tester.tap(find.byKey(ValueKey<String>(skillsKey)));
            await tester.pumpAndSettle();
            expect(find.text('AI-Native Dev'), findsOneWidget);

            final String quickFactsKey = size.width >= 860
                ? 'nav-tab-quickFacts'
                : 'bottom-tab-quickFacts';
            await tester.tap(find.byKey(ValueKey<String>(quickFactsKey)));
            await tester.pumpAndSettle();
            expect(
              find.text('Profile & preferences at a glance'),
              findsOneWidget,
            );

            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
