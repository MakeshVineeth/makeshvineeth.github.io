import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/portfolio_section_tab.dart';
import '../../../../domain/models/share_outcome.dart';
import '../../../core/theme/portfolio_palette.dart';
import '../../../core/widgets/scroll_jump_controls.dart';
import '../../../core/widgets/share_feedback_snackbar.dart';
import '../../../core/widgets/smooth_wheel_scroll_wrapper.dart';
import '../view_models/portfolio_view_model.dart';
import 'widgets/career_timeline_section.dart';
import 'widgets/contact_options_dialog.dart';
import 'widgets/portfolio_footer_section.dart';
import 'widgets/portfolio_hero_section.dart';
import 'widgets/portfolio_search_bar.dart';
import 'widgets/portfolio_top_bar.dart';
import 'widgets/projects_showcase_section.dart';
import 'widgets/quick_facts_section.dart';
import 'widgets/skills_matrix_section.dart';

/// Primary scrollable portfolio view switching cleanly across top-level tabs.
class PortfolioHomeView extends StatefulWidget {
  /// Creates a [PortfolioHomeView].
  const new({super.key});

  @override
  State<PortfolioHomeView> createState() => _PortfolioHomeViewState();
}

class _PortfolioHomeViewState extends State<PortfolioHomeView>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _projectsHeaderKey = GlobalKey();
  late final AnimationController _tabFadeController = AnimationController(
    vsync: this,
    value: 1.0,
    duration: const Duration(milliseconds: 220),
    reverseDuration: const Duration(milliseconds: 110),
  );
  late final CurvedAnimation _tabFadeAnimation = CurvedAnimation(
    parent: _tabFadeController,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  int _tabTransitionToken = 0;

  @override
  void dispose() {
    _tabFadeAnimation.dispose();
    _tabFadeController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _selectTab(PortfolioSectionTab tab) {
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    if (viewModel.activeTab == tab) {
      _scrollToTop(animated: true);
      return;
    }
    unawaited(_transitionToTab(() => viewModel.selectTab(tab)));
  }

  void _goHome() {
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    if (viewModel.activeTab != PortfolioSectionTab.projects) {
      unawaited(_transitionToTab(viewModel.resetToHome));
      return;
    }
    viewModel.resetToHome();
    _scrollToTop(animated: true);
  }

  Future<void> _transitionToTab(VoidCallback applyTabChange) async {
    final int token = ++_tabTransitionToken;
    if (MediaQuery.disableAnimationsOf(context)) {
      _tabFadeController.value = 1.0;
      applyTabChange();
      _scrollToTop(animated: false);
      return;
    }
    await _tabFadeController.reverse();
    if (!mounted || token != _tabTransitionToken) {
      return;
    }
    applyTabChange();
    _scrollToTop(animated: false);
    await _tabFadeController.forward();
  }

  void _scrollToTop({required bool animated}) {
    if (_scrollController.positions.length != 1 ||
        _scrollController.offset <= 0) {
      return;
    }
    if (!animated || MediaQuery.disableAnimationsOf(context)) {
      _scrollController.jumpTo(0);
      return;
    }
    unawaited(
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _scrollToProjects() {
    final BuildContext? targetContext = _projectsHeaderKey.currentContext;
    if (targetContext == null) {
      return;
    }
    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 420);
    unawaited(
      Scrollable.ensureVisible(
        targetContext,
        duration: duration,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  void _openContactDialog() {
    unawaited(
      ContactOptionsDialog.show(
        context,
        viewModel: context.read<PortfolioViewModel>(),
      ),
    );
  }

  Future<void> _sharePortfolio() async {
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    final ShareOutcome outcome = await viewModel.sharePortfolio();
    if (mounted) {
      showShareFeedback(context, outcome);
    }
  }

  Future<void> _handleRefresh() async {
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    if (!disableAnimations) {
      await Future<void>.delayed(const Duration(milliseconds: 280));
    }
    await viewModel.refreshPortfolio();
  }

  List<Widget> _buildTabSlivers(PortfolioSectionTab activeTab) {
    return switch (activeTab) {
      PortfolioSectionTab.projects => <Widget>[
        SliverToBoxAdapter(
          child: PortfolioHeroSection(onExploreProjects: _scrollToProjects),
        ),
        SliverToBoxAdapter(
          key: _projectsHeaderKey,
          child: const ProjectsShowcaseHeader(),
        ),
        const ProjectsShowcaseSliver(),
      ],
      PortfolioSectionTab.experience => <Widget>[
        SliverToBoxAdapter(
          child: CareerTimelineSection(scrollController: _scrollController),
        ),
      ],
      PortfolioSectionTab.skills => const <Widget>[
        SliverToBoxAdapter(child: SkillsMatrixSection()),
      ],
      PortfolioSectionTab.quickFacts => const <Widget>[
        SliverToBoxAdapter(child: QuickFactsSection()),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioSectionTab activeTab = context.select(
      (PortfolioViewModel vm) => vm.activeTab,
    );
    final bool useBottomNav = MediaQuery.sizeOf(context).width < 860;
    final PortfolioColors colors = PortfolioColors.of(context);

    return Scaffold(
      bottomNavigationBar: useBottomNav
          ? _BottomSectionNavBar(
              activeTab: activeTab,
              colors: colors,
              onSelectTab: _selectTab,
            )
          : null,
      body: Stack(
        children: <Widget>[
          Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            child: SmoothWheelScrollWrapper(
              controller: _scrollController,
              child: RefreshIndicator(
                key: const ValueKey<String>('portfolio-refresh-indicator'),
                color: colors.accent,
                backgroundColor: colors.surface,
                edgeOffset: 64,
                displacement: 48,
                onRefresh: _handleRefresh,
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  scrollCacheExtent: const ScrollCacheExtent.pixels(720),
                  slivers: <Widget>[
                    PortfolioTopBar(
                      onBrandTap: _goHome,
                      onSelectTab: _selectTab,
                      onContactPressed: _openContactDialog,
                      onSharePortfolio: () => unawaited(_sharePortfolio()),
                    ),
                    SliverToBoxAdapter(
                      child: PortfolioSearchBar(
                        onSelectTab: _selectTab,
                        onScrollToProjects: _scrollToProjects,
                      ),
                    ),
                    SliverFadeTransition(
                      opacity: _tabFadeAnimation,
                      sliver: SliverMainAxisGroup(
                        slivers: _buildTabSlivers(activeTab),
                      ),
                    ),
                    const SliverToBoxAdapter(child: PortfolioFooterSection()),
                  ],
                ),
              ),
            ),
          ),
          if (!useBottomNav)
            Positioned(
              right: 20,
              bottom: 20,
              child: ScrollJumpControls(controller: _scrollController),
            ),
        ],
      ),
    );
  }
}

class _BottomSectionNavBar extends StatelessWidget {
  final PortfolioSectionTab activeTab;
  final PortfolioColors colors;
  final ValueChanged<PortfolioSectionTab> onSelectTab;

  const new({
    required this.activeTab,
    required this.colors,
    required this.onSelectTab,
  });

  IconData _iconForTab(PortfolioSectionTab tab, {required bool selected}) {
    return switch (tab) {
      PortfolioSectionTab.projects =>
        selected ? Icons.apps_rounded : Icons.apps_outlined,
      PortfolioSectionTab.experience =>
        selected ? Icons.timeline_rounded : Icons.timeline_outlined,
      PortfolioSectionTab.skills =>
        selected ? Icons.layers_rounded : Icons.layers_outlined,
      PortfolioSectionTab.quickFacts =>
        selected ? Icons.fact_check_rounded : Icons.fact_check_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: NavigationBar(
        selectedIndex: PortfolioSectionTab.values.indexOf(activeTab),
        backgroundColor: colors.surface,
        indicatorColor: colors.badgeBg,
        onDestinationSelected: (int index) =>
            onSelectTab(PortfolioSectionTab.values[index]),
        destinations: PortfolioSectionTab.values
            .map(
              (PortfolioSectionTab tab) => NavigationDestination(
                key: ValueKey<String>('bottom-tab-${tab.name}'),
                icon: Icon(_iconForTab(tab, selected: false)),
                selectedIcon: Icon(
                  _iconForTab(tab, selected: true),
                  color: colors.badgeText,
                ),
                label: tab.label,
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}
