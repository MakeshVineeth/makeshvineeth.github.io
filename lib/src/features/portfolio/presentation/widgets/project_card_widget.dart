import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/fade_in_box.dart';
import '../../../../core/widgets/typer_text.dart';
import '../../domain/entities/project.dart';
import '../controllers/portfolio_controller.dart';

/// Individual project card matching the original elevation, corner radius,
/// uppercase title, animated description, and tap-to-open behavior.
class ProjectCardWidget extends StatelessWidget {
  const ProjectCardWidget({
    required this.project,
    required this.fullWidth,
    super.key,
  });

  final Project project;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final double cardWidth = fullWidth
        ? double.infinity
        : MediaQuery.sizeOf(context).width / 2;

    return Semantics(
      button: true,
      label: project.title,
      child: FadeInBox(
        duration: AppConstants.projectCardFadeDuration,
        child: Container(
          color: Colors.transparent,
          width: cardWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                elevation: AppConstants.cardElevation,
                child: InkWell(
                  borderRadius: AppConstants.cardBorderRadius,
                  onTap: () => unawaited(
                    context.read<PortfolioController>().openUrl(project.url),
                  ),
                  child: IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.cardHorizontalPadding,
                        vertical: AppConstants.cardVerticalPadding,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            project.title.toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: AppConstants.letterSpacing,
                            ),
                          ),
                          if (project.hasDescription) ...<Widget>[
                            const SizedBox(
                              height: AppConstants.cardDescriptionGap,
                            ),
                            TyperText(
                              texts: <String>[project.description],
                              speed: AppConstants.cardDescriptionTypeSpeed,
                              isRepeating: false,
                              displayFullTextOnTap: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.cardBottomSpacing),
            ],
          ),
        ),
      ),
    );
  }
}
