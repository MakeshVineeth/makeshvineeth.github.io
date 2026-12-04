import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/ui/core/widgets/entrance_fade_slide.dart';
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
  });
}
