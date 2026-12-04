import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/app.dart';
import 'package:makesh_gitpage/src/features/portfolio/domain/services/external_link_launcher.dart';
import 'package:material_ui/material_ui.dart';

class _SpyLinkLauncher implements ExternalLinkLauncher {
  final List<Uri> launched = <Uri>[];

  @override
  Future<bool> launch(Uri uri) async {
    launched.add(uri);
    return true;
  }
}

void main() {
  group('HomeScreen widget & fidelity tests', () {
    testWidgets(
      'renders exact portfolio sections, 7 projects, and 5 footer items without unrequested UI',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final _SpyLinkLauncher spyLauncher = _SpyLinkLauncher();
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(1280, 800),
              disableAnimations: true,
            ),
            child: PortfolioApp(linkLauncher: spyLauncher),
          ),
        );
        await tester.pumpAndSettle();

        // Header & section title
        expect(find.text('Visit Portfolio to know more about me.'), findsOneWidget);
        expect(find.text('OUR PROJECTS'), findsOneWidget);

        // All 7 projects rendered in uppercase
        expect(find.text('PORTFOLIO'), findsOneWidget);
        expect(find.text('COWIN TRACK AVAILABILITY'), findsOneWidget);
        expect(find.text('FLUTTER CLOCK'), findsOneWidget);
        expect(find.text('LINE BALANCING USING RPW'), findsOneWidget);
        expect(find.text('SCCL LOGGING'), findsOneWidget);
        expect(find.text('SOLID COLOR FILLS'), findsOneWidget);
        expect(find.text('CALCULATOR LITE'), findsOneWidget);

        // Footer items
        expect(find.text('Contact Us'), findsOneWidget);
        expect(find.text('Privacy Policy'), findsOneWidget);
        expect(find.text('Play Store'), findsOneWidget);
        expect(find.text('LinkedIn'), findsOneWidget);
        expect(find.text('© 2025 MakeshTech Inc.'), findsOneWidget);

        // Negative assertions: zero unrequested features
        expect(find.byType(AppBar), findsNothing);
        expect(find.byType(Drawer), findsNothing);
        expect(find.byType(TextField), findsNothing);
        expect(find.byType(FloatingActionButton), findsNothing);
        expect(find.byType(BottomNavigationBar), findsNothing);
        expect(find.byType(NavigationBar), findsNothing);

        // Tapping a project card launches its HTTPS URL
        await tester.tap(
          find.ancestor(
            of: find.text('PORTFOLIO'),
            matching: find.byType(InkWell),
          ),
        );
        await tester.pump();
        expect(spyLauncher.launched.length, 1);
        expect(
          spyLauncher.launched.single.toString(),
          'https://makeshvineeth.github.io/portfolio/',
        );

        // Tapping a clickable footer link launches it
        await tester.tap(find.text('Contact Us'));
        await tester.pump();
        expect(spyLauncher.launched.length, 2);
        expect(
          spyLauncher.launched.last.toString(),
          'mailto:makeshvineeth9@gmail.com',
        );

        // Tapping non-clickable copyright does NOT launch anything
        await tester.tap(find.text('© 2025 MakeshTech Inc.'));
        await tester.pump();
        expect(spyLauncher.launched.length, 2);
      },
    );
  });
}
