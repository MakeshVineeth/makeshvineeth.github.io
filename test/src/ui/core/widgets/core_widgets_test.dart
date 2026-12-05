import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/ui/core/widgets/entrance_fade_slide.dart';
import 'package:makesh_gitpage/src/ui/core/widgets/smooth_asset_image.dart';
import 'package:makesh_gitpage/src/ui/core/widgets/typewriter_tagline.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Core UI widgets', () {
    testWidgets('EntranceFadeSlide settles cleanly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: EntranceFadeSlide(index: 1, child: Text('Showcase Item')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Showcase Item'), findsOneWidget);
    });

    testWidgets('TypewriterTagline reveals full message on tap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TypewriterTagline(
              messages: <String>['Hello MakeshTech'],
              characterInterval: Duration(milliseconds: 100),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('Hello MakeshTech'), findsNothing);

      await tester.tap(find.byType(TypewriterTagline));
      await tester.pump();
      expect(find.text('Hello MakeshTech'), findsOneWidget);
    });

    testWidgets(
      'TypewriterTagline shows first message when animations disabled',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: MaterialApp(
              home: Scaffold(
                body: TypewriterTagline(
                  messages: <String>['First Tagline', 'Second Tagline'],
                ),
              ),
            ),
          ),
        );
        expect(find.text('First Tagline'), findsOneWidget);
      },
    );

    testWidgets(
      'SmoothAssetImage loads cleanly without progress spinners or bars',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 320,
                height: 200,
                child: SmoothAssetImage(
                  assetPath: 'assets/screenshots/contourgen-dark-01.webp',
                ),
              ),
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(Image), findsOneWidget);
      },
    );
  });
}
