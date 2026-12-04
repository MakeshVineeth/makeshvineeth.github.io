import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/typer_text.dart';
import '../controllers/portfolio_controller.dart';

/// Top banner displaying animated typewriter welcome messages.
class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> messages = context.select(
      (PortfolioController controller) => controller.content.headerMessages,
    );

    return Semantics(
      header: true,
      child: Container(
        width: double.infinity,
        color: AppConstants.backgroundColor,
        padding: const EdgeInsets.all(AppConstants.sectionPadding),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: TyperText(
              texts: messages,
              speed: AppConstants.headerTypeSpeed,
              pause: AppConstants.headerPauseDuration,
              totalRepeatCount: AppConstants.headerRepeatCount,
              displayFullTextOnTap: true,
              textStyle: const TextStyle(
                color: AppConstants.brandBlue,
                fontWeight: FontWeight.bold,
                fontSize: AppConstants.headerFontSize,
                letterSpacing: AppConstants.letterSpacing,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
