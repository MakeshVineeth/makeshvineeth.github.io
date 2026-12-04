import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/social_link.dart';
import '../view_models/portfolio_view_model.dart';
import 'widgets/portfolio_footer_section.dart';
import 'widgets/portfolio_hero_section.dart';
import 'widgets/portfolio_top_bar.dart';
import 'widgets/projects_showcase_section.dart';

/// Primary scrollable landing page uniting top bar, hero, projects, and footer.
class PortfolioHomeView extends StatefulWidget {
  /// Creates a [PortfolioHomeView].
  const new({super.key});

  @override
  State<PortfolioHomeView> createState() => _PortfolioHomeViewState();
}

class _PortfolioHomeViewState extends State<PortfolioHomeView> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _projectsSectionKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToProjects() {
    final BuildContext? targetContext = _projectsSectionKey.currentContext;
    if (targetContext == null) {
      return;
    }
    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 450);
    unawaited(
      Scrollable.ensureVisible(
        targetContext,
        duration: duration,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  void _openContactLink() {
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    final Iterable<SocialLink> emailLinks = viewModel.snapshot.socialLinks
        .where((SocialLink link) => link.kind == SocialLinkKind.email);
    if (emailLinks.isNotEmpty) {
      unawaited(viewModel.openExternalLink(emailLinks.first.url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: <Widget>[
            PortfolioTopBar(
              onScrollToProjects: _scrollToProjects,
              onContactPressed: _openContactLink,
            ),
            SliverToBoxAdapter(
              child: PortfolioHeroSection(onExploreProjects: _scrollToProjects),
            ),
            SliverToBoxAdapter(
              key: _projectsSectionKey,
              child: const ProjectsShowcaseSection(),
            ),
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: PortfolioFooterSection(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
