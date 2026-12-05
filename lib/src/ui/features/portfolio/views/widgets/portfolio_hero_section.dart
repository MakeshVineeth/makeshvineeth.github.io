import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/portfolio_snapshot.dart';
import '../../../../../domain/models/project_category.dart';
import '../../../../../domain/models/release_metadata.dart';
import '../../../../../domain/models/share_outcome.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/entrance_fade_slide.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../../../core/widgets/share_feedback_snackbar.dart';
import '../../../../core/widgets/typewriter_tagline.dart';
import '../../view_models/portfolio_view_model.dart';
import 'resume_preview_dialog.dart';

/// Editorial hero banner introducing MakeshTech Hub and primary calls to action.
class PortfolioHeroSection extends StatelessWidget {
  /// Callback invoked when the primary Explore Projects button is pressed.
  final VoidCallback onExploreProjects;

  /// Creates a [PortfolioHeroSection].
  const new({required this.onExploreProjects, super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.of(context);
    final PortfolioSnapshot snapshot = context.select(
      (PortfolioViewModel vm) => vm.snapshot,
    );
    final ReleaseMetadata meta = snapshot.releaseMetadata;
    final int playStoreCount = snapshot.playStoreAppCount;
    final int openSourceCount = context.select(
      (PortfolioViewModel vm) =>
          vm.countProjectsInCategory(ProjectCategory.openSource),
    );
    final double viewportWidth = MediaQuery.sizeOf(context).width;
    final double headlineSize = switch (viewportWidth) {
      < 480 => 32.0,
      < 800 => 40.0,
      _ => 48.0,
    };

    return RepaintBoundary(
      child: MaxWidthSection(
        child: Padding(
          padding: EdgeInsets.only(
            top: viewportWidth < 600 ? 28 : 44,
            bottom: viewportWidth < 600 ? 28 : 40,
          ),
          child: EntranceFadeSlide(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(24),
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
                padding: EdgeInsets.all(viewportWidth < 600 ? 24 : 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _EyebrowChip(
                      label: snapshot.eyebrowLabel,
                      colors: colors,
                      style: monoStyles.monoEyebrow,
                    ),
                    const SizedBox(height: 18),
                    Semantics(
                      header: true,
                      child: Text(
                        snapshot.headline,
                        style: Theme.of(context).textTheme.displayMedium
                            ?.copyWith(
                              fontSize: headlineSize,
                              color: colors.inkPrimary,
                            ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: viewportWidth < 480 ? 52 : 32,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TypewriterTagline(
                          messages: snapshot.taglineMessages,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: colors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Text(
                        snapshot.subtitle,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    const SizedBox(height: 26),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: <Widget>[
                        FilledButton.icon(
                          onPressed: onExploreProjects,
                          icon: const Icon(Icons.apps_rounded, size: 18),
                          label: const Text('Explore projects'),
                        ),
                        Semantics(
                          hint: 'Downloads latest PDF resume',
                          child: OutlinedButton.icon(
                            key: const ValueKey<String>('hero-download-resume'),
                            onPressed: () => unawaited(
                              context
                                  .read<PortfolioViewModel>()
                                  .openExternalLink(meta.resumeDownloadUrl),
                            ),
                            icon: const Icon(Icons.download_rounded, size: 18),
                            label: const Text('Download resume'),
                          ),
                        ),
                        Semantics(
                          hint: 'Opens PDF resume viewer in popup modal',
                          child: OutlinedButton.icon(
                            key: const ValueKey<String>('hero-view-resume'),
                            onPressed: () => unawaited(
                              ResumePreviewDialog.show(
                                context,
                                releaseMetadata: meta,
                                onDownloadPdf: () => unawaited(
                                  context
                                      .read<PortfolioViewModel>()
                                      .openExternalLink(meta.resumeDownloadUrl),
                                ),
                                onShareResume: () => unawaited(
                                  context
                                      .read<PortfolioViewModel>()
                                      .shareResume()
                                      .then((ShareOutcome outcome) {
                                        if (context.mounted) {
                                          showShareFeedback(context, outcome);
                                        }
                                      }),
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.description_outlined,
                              size: 18,
                            ),
                            label: const Text('View PDF'),
                          ),
                        ),
                        Semantics(
                          hint: 'Opens Google Play developer catalog',
                          child: OutlinedButton.icon(
                            onPressed: () => unawaited(
                              context
                                  .read<PortfolioViewModel>()
                                  .openExternalLink(
                                    'https://play.google.com/store/apps/dev?id=6977904785627641800',
                                  ),
                            ),
                            icon: const Icon(Icons.shop_outlined, size: 18),
                            label: const Text('Play Store apps'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.verified_outlined,
                          size: 15,
                          color: colors.accent,
                        ),
                        Text(
                          'Site updated ${meta.siteUpdatedLabel} (v${meta.siteVersion})',
                          style: monoStyles.monoTag.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                        Text(
                          '·',
                          style: monoStyles.monoTag.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                        Text(
                          'Resume updated ${meta.resumeUpdatedLabel}',
                          style: monoStyles.monoTag.copyWith(
                            color: colors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Divider(height: 1, color: colors.border),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 28,
                      runSpacing: 14,
                      children: <Widget>[
                        _HeroMetric(
                          value: '$playStoreCount apps',
                          label: 'Live on Google Play',
                          valueStyle: monoStyles.monoMetric,
                        ),
                        _HeroMetric(
                          value: '$openSourceCount Open-Source',
                          label: 'Public on GitHub',
                          valueStyle: monoStyles.monoMetric,
                        ),
                        _HeroMetric(
                          value: '${snapshot.orgAchievements.length} outcomes',
                          label: 'Enterprise fintech impact',
                          valueStyle: monoStyles.monoMetric,
                        ),
                        _HeroMetric(
                          value: '${snapshot.certifications.length} certs',
                          label: 'Verified credentials',
                          valueStyle: monoStyles.monoMetric,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EyebrowChip extends StatelessWidget {
  final String label;
  final PortfolioColors colors;
  final TextStyle style;

  const new({required this.label, required this.colors, required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors.badgeBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.accent.withValues(alpha: 0.25)),
      ),
      child: Text(label, style: style),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String value;
  final String label;
  final TextStyle valueStyle;

  const new({
    required this.value,
    required this.label,
    required this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(value, style: valueStyle),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
