import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/app.dart';
import 'package:makesh_gitpage/src/features/portfolio/domain/services/external_link_launcher.dart';
import 'package:material_ui/material_ui.dart';

class _NoOpLauncher implements ExternalLinkLauncher {
  @override
  Future<bool> launch(Uri uri) async => true;
}

void main() {
  const List<Size> viewports = <Size>[
    Size(320, 568),
    Size(390, 844),
    Size(673, 841),
    Size(800, 1280),
    Size(1280, 800),
    Size(1920, 1080),
  ];

  group('Cross-device responsive overflow tests', () {
    for (final Size size in viewports) {
      testWidgets(
        'renders with zero RenderFlex overflows at ${size.width.toInt()}x${size.height.toInt()}',
        (WidgetTester tester) async {
          final List<FlutterErrorDetails> errors = <FlutterErrorDetails>[];
          final void Function(FlutterErrorDetails)? originalOnError =
              FlutterError.onError;
          FlutterError.onError = (FlutterErrorDetails details) {
            errors.add(details);
          };

          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;

          addTearDown(() {
            FlutterError.onError = originalOnError;
            tester.view.reset();
          });

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(size: size, disableAnimations: true),
              child: PortfolioApp(linkLauncher: _NoOpLauncher()),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            errors,
            isEmpty,
            reason:
                'Unexpected layout/overflow errors at ${size.width}x${size.height}: '
                '${errors.map((FlutterErrorDetails e) => e.exceptionAsString()).join('\n')}',
          );
          expect(find.text('OUR PROJECTS'), findsOneWidget);
          expect(find.text('PORTFOLIO'), findsOneWidget);
        },
      );
    }
    testWidgets(
      'switches between compact Column at 599px and 1:2 Row at 600px',
      (WidgetTester tester) async {
        Future<void> pumpAtWidth(double width) async {
          final Size size = Size(width, 800);
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(size: size, disableAnimations: true),
              child: PortfolioApp(linkLauncher: _NoOpLauncher()),
            ),
          );
          await tester.pumpAndSettle();
        }

        addTearDown(tester.view.reset);

        await pumpAtWidth(599);
        final Offset compactHeading = tester.getCenter(
          find.text('OUR PROJECTS'),
        );
        final Offset compactCard = tester.getCenter(find.text('PORTFOLIO'));
        expect(compactHeading.dy, lessThan(compactCard.dy));

        await pumpAtWidth(600);
        final Offset wideHeading = tester.getCenter(find.text('OUR PROJECTS'));
        final Offset wideCard = tester.getCenter(find.text('PORTFOLIO'));
        expect(wideHeading.dx, lessThan(wideCard.dx));
      },
    );
  });
}
