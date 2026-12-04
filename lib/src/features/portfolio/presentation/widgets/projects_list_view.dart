import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/staggered_slide_fade.dart';
import '../../domain/entities/project.dart';
import '../controllers/portfolio_controller.dart';
import 'project_card_widget.dart';

/// Scrollable list of project cards with a properly disposed [ScrollController]
/// and staggered horizontal slide + fade animations.
class ProjectsListView extends StatefulWidget {
  const ProjectsListView({this.fullWidthCards = false, super.key});

  final bool fullWidthCards;

  @override
  State<ProjectsListView> createState() => _ProjectsListViewState();
}

class _ProjectsListViewState extends State<ProjectsListView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Project> projects = context.select(
      (PortfolioController controller) => controller.content.projects,
    );
    final double horizontalOffset = MediaQuery.sizeOf(context).width / 3;

    return Scrollbar(
      thumbVisibility: true,
      controller: _scrollController,
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        scrollDirection: Axis.vertical,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List<Widget>.generate(projects.length, (int index) {
            return StaggeredSlideFade(
              position: index,
              duration: AppConstants.staggeredListDuration,
              horizontalOffset: horizontalOffset,
              child: ProjectCardWidget(
                project: projects[index],
                fullWidth: widget.fullWidthCards,
              ),
            );
          }),
        ),
      ),
    );
  }
}
