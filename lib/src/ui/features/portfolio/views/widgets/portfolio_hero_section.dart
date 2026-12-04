import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/portfolio_snapshot.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/entrance_fade_slide.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../../../core/widgets/typewriter_tagline.dart';
import '../../view_models/portfolio_view_model.dart';

/// Editorial hero banner introducing MakeshTech Hub and primary calls to action.
class PortfolioHeroSection extends StatelessWidget {
  /// Callback invoked when the primary Explore Projects button is pressed.
  final VoidCallback onExploreProjects;

  /// Creates a [PortfolioHeroSection].
  const new({required this.onExploreProjects, super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioSnapshot snapshot = context.select(
      (PortfolioViewModel vm) => vm.snapshot,
    );
    final double viewportWidth = MediaQuery.sizeOf(context).width;
    final double headlineSize = switch (viewportWidth) {
      < 480 => 32.0,
      < 800 => 40.0,
      _ => 48.0,
    };

    return MaxWidthSection(
      child: Padding(
        padding: EdgeInsets.only(
          top: viewportWidth < 600 ? 28 : 48,
          bottom: viewportWidth < 600 ? 28 : 44,
        ),
        child: EntranceFadeSlide(
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(viewportWidth < 600 ? 24 : 40),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _EyebrowChip(label: snapshot.eyebrowLabel, colors: colors),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    snapshot.headline,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
                      label: const Text('Explore Projects'),
                    ),
                    if (snapshot.projects.isNotEmpty)
                      Semantics(
                        hint: 'Opens external portfolio site',
                        child: OutlinedButton.icon(
                          onPressed: () => unawaited(
                            context.read<PortfolioViewModel>().openExternalLink(
                              snapshot.projects.first.url,
                            ),
                          ),
                          icon: const Icon(
                            Icons.arrow_outward_rounded,
                            size: 18,
                          ),
                          label: const Text('Visit Portfolio'),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                Divider(height: 1, color: colors.border),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 28,
                  runSpacing: 14,
                  children: <Widget>[
                    _HeroMetric(
                      value: '${snapshot.projects.length}',
                      label: 'Curated Projects',
                      colors: colors,
                    ),
                    _HeroMetric(
                      value: 'Open Source',
                      label: '& Play Store Releases',
                      colors: colors,
                    ),
                    _HeroMetric(
                      value: 'Flutter Web',
                      label: 'Wasm + Clean MVVM',
                      colors: colors,
                    ),
                  ],
                ),
              ],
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

  const new({required this.label, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors.badgeBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.accent.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: PortfolioTypography.mono(
          color: colors.badgeText,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String value;
  final String label;
  final PortfolioColors colors;

  const new({required this.value, required this.label, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: PortfolioTypography.mono(
            color: colors.inkPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
