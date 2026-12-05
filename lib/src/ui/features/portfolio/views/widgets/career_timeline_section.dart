import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/career_milestone.dart';
import '../../../../../domain/models/experience_view_mode.dart';
import '../../../../../domain/models/org_achievement.dart';
import '../../../../../domain/models/portfolio_snapshot.dart';
import '../../../../../domain/models/release_metadata.dart';
import '../../../../../domain/models/share_outcome.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../../../core/widgets/share_feedback_snackbar.dart';
import '../../view_models/portfolio_view_model.dart';
import 'org_achievements_section.dart';
import 'resume_preview_dialog.dart';
import 'split_career_timeline.dart';

/// Section presenting Vineeth Makesh's career and education timeline.
class CareerTimelineSection extends StatefulWidget {
  /// Scroll controller driving the timeline progression indicator.
  final ScrollController? scrollController;

  /// Creates a [CareerTimelineSection].
  const new({this.scrollController, super.key});

  @override
  State<CareerTimelineSection> createState() => _CareerTimelineSectionState();
}

class _CareerTimelineSectionState extends State<CareerTimelineSection> {
  final GlobalKey _switcherKey = GlobalKey();

  void _openOrganizationImpact(String organization) {
    context.read<PortfolioViewModel>().openOrganizationImpact(organization);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? target = _switcherKey.currentContext;
      if (!mounted || target == null) {
        return;
      }
      final Duration duration = MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 360);
      unawaited(
        Scrollable.ensureVisible(
          target,
          alignment: 0.18,
          duration: duration,
          curve: Curves.easeInOutCubic,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles styles = PortfolioTextStyles.of(context);
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    final PortfolioSnapshot snapshot = context.select(
      (PortfolioViewModel vm) => vm.snapshot,
    );
    final List<CareerMilestone> milestones = context.select(
      (PortfolioViewModel vm) => vm.visibleMilestones,
    );
    final List<OrgAchievement> achievements = context.select(
      (PortfolioViewModel vm) => vm.visibleAchievements,
    );
    final ExperienceViewMode viewMode = context.select(
      (PortfolioViewModel vm) => vm.experienceViewMode,
    );
    final bool hasSearchQuery = context.select(
      (PortfolioViewModel vm) => vm.hasSearchQuery,
    );
    final double width = MediaQuery.sizeOf(context).width;

    return MaxWidthSection(
      child: Padding(
        padding: EdgeInsets.only(top: width < 600 ? 24 : 36, bottom: 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _ExperienceHeader(
              snapshot: snapshot,
              colors: colors,
              styles: styles,
            ),
            const SizedBox(height: 22),
            if (!hasSearchQuery) ...<Widget>[
              KeyedSubtree(
                key: _switcherKey,
                child: _ExperienceViewSwitcher(
                  activeMode: viewMode,
                  milestoneCount: milestones.length,
                  outcomeCount: snapshot.orgAchievements.length,
                  onSelectMode: viewModel.selectExperienceViewMode,
                  colors: colors,
                  styles: styles,
                ),
              ),
              const SizedBox(height: 24),
            ],
            if (hasSearchQuery)
              _buildSearchContent(
                context: context,
                viewModel: viewModel,
                milestones: milestones,
                achievements: achievements,
                colors: colors,
                styles: styles,
              )
            else if (viewMode == ExperienceViewMode.impact)
              const OrgAchievementsSection(embedded: true)
            else
              _buildTimelineContent(
                context: context,
                viewModel: viewModel,
                snapshot: snapshot,
                milestones: milestones,
                hasSearchQuery: false,
                colors: colors,
                styles: styles,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineContent({
    required BuildContext context,
    required PortfolioViewModel viewModel,
    required PortfolioSnapshot snapshot,
    required List<CareerMilestone> milestones,
    required bool hasSearchQuery,
    required PortfolioColors colors,
    required PortfolioTextStyles styles,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Career & education · ${snapshot.careerStartYear} – Present',
          style: styles.monoKicker,
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            'Progression across industry & academia',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 20),
        if (milestones.isEmpty)
          _EmptyTimelineNotice(colors: colors)
        else
          SplitCareerTimeline(
            milestones: milestones,
            scrollController: widget.scrollController,
            expandHighlightsByDefault: hasSearchQuery,
            orgOutcomeCountFor: viewModel.countAchievementsForOrganization,
            onOpenOrgImpact: _openOrganizationImpact,
            colors: colors,
            styles: styles,
          ),
      ],
    );
  }

  Widget _buildSearchContent({
    required BuildContext context,
    required PortfolioViewModel viewModel,
    required List<CareerMilestone> milestones,
    required List<OrgAchievement> achievements,
    required PortfolioColors colors,
    required PortfolioTextStyles styles,
  }) {
    if (milestones.isEmpty && achievements.isEmpty) {
      return _EmptyTimelineNotice(colors: colors);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (milestones.isNotEmpty)
          _buildTimelineContent(
            context: context,
            viewModel: viewModel,
            snapshot: viewModel.snapshot,
            milestones: milestones,
            hasSearchQuery: true,
            colors: colors,
            styles: styles,
          ),
        if (milestones.isNotEmpty && achievements.isNotEmpty)
          const SizedBox(height: 44),
        if (achievements.isNotEmpty)
          const OrgAchievementsSection(embedded: true),
      ],
    );
  }
}

class _ExperienceViewSwitcher extends StatelessWidget {
  final ExperienceViewMode activeMode;
  final int milestoneCount;
  final int outcomeCount;
  final ValueChanged<ExperienceViewMode> onSelectMode;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.activeMode,
    required this.milestoneCount,
    required this.outcomeCount,
    required this.onSelectMode,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: ExperienceViewMode.values
          .map((ExperienceViewMode mode) {
            final bool isSelected = activeMode == mode;
            final int count = mode == ExperienceViewMode.timeline
                ? milestoneCount
                : outcomeCount;
            final IconData icon = mode == ExperienceViewMode.timeline
                ? Icons.timeline_rounded
                : Icons.auto_graph_rounded;

            return Semantics(
              button: true,
              selected: isSelected,
              child: OutlinedButton.icon(
                key: ValueKey<String>('experience-mode-${mode.name}'),
                onPressed: () => onSelectMode(mode),
                icon: Icon(icon, size: 17),
                label: Text('${mode.label} ($count)'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isSelected
                      ? colors.badgeText
                      : colors.inkPrimary,
                  backgroundColor: isSelected ? colors.badgeBg : colors.surface,
                  side: BorderSide(
                    color: isSelected
                        ? colors.accent.withValues(alpha: 0.45)
                        : colors.border,
                    width: isSelected ? 1.5 : 1,
                  ),
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: styles.monoTag.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class _ExperienceHeader extends StatelessWidget {
  final PortfolioSnapshot snapshot;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.snapshot,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final ReleaseMetadata meta = snapshot.releaseMetadata;
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();

    Future<void> shareResume() async {
      final ShareOutcome outcome = await viewModel.shareResume();
      if (context.mounted) {
        showShareFeedback(context, outcome);
      }
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            colors.surface,
            colors.accentSoft.withValues(alpha: 0.45),
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(width < 600 ? 22 : 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colors.badgeBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: colors.accent.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                'Software engineering timeline · ${snapshot.careerStartYear} – ${snapshot.careerEndYear}',
                style: styles.monoEyebrow,
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(
                snapshot.engineerName,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontSize: width < 600 ? 30 : 40,
                  color: colors.inkPrimary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Text(
                snapshot.careerSummary,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Semantics(
                  hint: 'Downloads latest PDF resume from Google Drive',
                  child: FilledButton.icon(
                    key: const ValueKey<String>('experience-download-resume'),
                    onPressed: () => unawaited(
                      viewModel.openExternalLink(meta.resumeDownloadUrl),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('Download resume'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                  ),
                ),
                Semantics(
                  hint: 'Opens PDF resume viewer in popup modal',
                  child: OutlinedButton.icon(
                    key: const ValueKey<String>('experience-view-resume'),
                    onPressed: () => unawaited(
                      ResumePreviewDialog.show(
                        context,
                        releaseMetadata: meta,
                        onDownloadPdf: () => unawaited(
                          viewModel.openExternalLink(meta.resumeDownloadUrl),
                        ),
                        onShareResume: () => unawaited(shareResume()),
                      ),
                    ),
                    icon: const Icon(Icons.description_outlined, size: 17),
                    label: const Text('View PDF'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                  ),
                ),
                Semantics(
                  hint: 'Shares PDF resume link via native share sheet',
                  child: OutlinedButton.icon(
                    key: const ValueKey<String>('experience-share-resume'),
                    onPressed: () => unawaited(shareResume()),
                    icon: const Icon(Icons.share_rounded, size: 17),
                    label: const Text('Share resume'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                  ),
                ),
                Text(
                  'Resume updated ${meta.resumeUpdatedLabel} · ${snapshot.workRoleCount} roles',
                  style: styles.monoTag.copyWith(color: colors.inkSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTimelineNotice extends StatelessWidget {
  final PortfolioColors colors;

  const new({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        'No career or education milestones matched your current search.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
