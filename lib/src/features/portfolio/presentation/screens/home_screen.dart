import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/fade_in_box.dart';
import '../widgets/footer_section.dart';
import '../widgets/header_section.dart';
import '../widgets/projects_section.dart';

/// Main portfolio landing screen preserving the 1:4:fixed-60 vertical layout.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: FadeInBox(
        duration: AppConstants.scaffoldFadeDuration,
        child: Column(
          children: <Widget>[
            Expanded(child: HeaderSection()),
            Expanded(flex: 4, child: ProjectsSection()),
            SizedBox(
              height: AppConstants.footerHeight,
              child: FooterSection(),
            ),
          ],
        ),
      ),
    );
  }
}
