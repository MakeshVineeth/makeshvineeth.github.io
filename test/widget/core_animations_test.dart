import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/core/widgets/fade_in_box.dart';
import 'package:makesh_gitpage/src/core/widgets/staggered_slide_fade.dart';
import 'package:makesh_gitpage/src/core/widgets/typer_text.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Core animation widgets', () {
    testWidgets('FadeInBox animates to full opacity and disposes cleanly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FadeInBox(
            duration: Duration(milliseconds: 200),
            child: Text('Faded'),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Faded'), findsOneWidget);
    });

    testWidgets('StaggeredSlideFade animates staggered items cleanly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Column(
            children: <Widget>[
              StaggeredSlideFade(
                position: 0,
                duration: Duration(milliseconds: 180),
                horizontalOffset: 100,
                child: Text('Item 0'),
              ),
              StaggeredSlideFade(
                position: 1,
                duration: Duration(milliseconds: 180),
                horizontalOffset: 100,
                child: Text('Item 1'),
              ),
            ],
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Item 0'), findsOneWidget);
      expect(find.text('Item 1'), findsOneWidget);
    });

    testWidgets('TyperText reveals full text on tap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TyperText(
              texts: <String>['Hello MakeshTech'],
              speed: Duration(milliseconds: 100),
              isRepeating: false,
              displayFullTextOnTap: true,
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Hello MakeshTech'), findsNothing);

      await tester.tap(find.byType(TyperText));
      await tester.pump();
      expect(find.text('Hello MakeshTech'), findsOneWidget);
    });

    testWidgets('TyperText shows final text immediately when animations are disabled', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: TyperText(
                texts: <String>['First', 'Second'],
                speed: Duration(milliseconds: 100),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Second'), findsOneWidget);
    });
  });
}
