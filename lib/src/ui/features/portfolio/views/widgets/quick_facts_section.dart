import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/career_milestone.dart';
import '../../../../../domain/models/portfolio_snapshot.dart';
import '../../../../../domain/models/recruiter_preferences.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/highlighted_text.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';
import 'contact_options_dialog.dart';

/// Recruiter-focused page summarizing current role, preferences, and credentials.
class QuickFactsSection extends StatelessWidget {
  /// Creates a [QuickFactsSection].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles styles = PortfolioTextStyles.of(context);
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    final PortfolioSnapshot snapshot = context.select(
      (PortfolioViewModel vm) => vm.snapshot,
    );
    final double width = MediaQuery.sizeOf(context).width;
    final RecruiterPreferences prefs = snapshot.recruiterPreferences;

    final List<Widget> cards = <Widget>[
      _SnapshotFactsCard(snapshot: snapshot, colors: colors, styles: styles),
      if (prefs.locations.isNotEmpty)
        _PreferenceCard(
          cardKey: const ValueKey<String>('quick-facts-locations'),
          title: 'Preferred locations',
          icon: Icons.location_on_outlined,
          items: prefs.locations,
          colors: colors,
          styles: styles,
        ),
      if (prefs.workArrangements.isNotEmpty ||
          prefs.joiningTimelineNote != null)
        _PreferenceCard(
          cardKey: const ValueKey<String>('quick-facts-work-arrangement'),
          title: 'Work arrangement',
          icon: Icons.business_center_outlined,
          items: prefs.workArrangements,
          footnoteLabel: 'Joining timeline',
          footnote: prefs.joiningTimelineNote,
          colors: colors,
          styles: styles,
        ),
    ];

    return MaxWidthSection(
      child: Padding(
        padding: EdgeInsets.only(top: width < 600 ? 24 : 36, bottom: 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Quick facts', style: styles.monoKicker),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Hiring preferences at a glance',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Text(
                'Current role, preferred locations, work arrangements, and credentials in one place for recruiters and hiring managers.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 24),
            _ResponsiveCardGrid(cards: cards),
            const SizedBox(height: 24),
            _QuickFactsActions(
              snapshot: snapshot,
              viewModel: viewModel,
              colors: colors,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResponsiveCardGrid extends StatelessWidget {
  final List<Widget> cards;

  const new({required this.cards});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth >= 720 ? 2 : 1;
        const double spacing = 16;
        final double cardWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map((Widget card) => SizedBox(width: cardWidth, child: card))
              .toList(growable: false),
        );
      },
    );
  }
}

class _CardShell extends StatelessWidget {
  final Key cardKey;
  final String title;
  final IconData icon;
  final PortfolioColors colors;
  final List<Widget> children;

  const new({
    required this.cardKey,
    required this.title,
    required this.icon,
    required this.colors,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: cardKey,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.badgeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: colors.badgeText),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colors.inkPrimary),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  final String label;
  final String value;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.label,
    required this.value,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          HighlightedText(
            text: label,
            style: styles.monoTag.copyWith(color: colors.inkSecondary),
          ),
          const SizedBox(height: 2),
          HighlightedText(
            text: value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.inkPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SnapshotFactsCard extends StatelessWidget {
  final PortfolioSnapshot snapshot;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.snapshot,
    required this.colors,
    required this.styles,
  });

  List<MapEntry<String, String>> _facts() {
    final CareerMilestone? role = snapshot.currentRole;
    final CareerMilestone? education = snapshot.highestEducation;
    final int? since = snapshot.workStartYear;
    return <MapEntry<String, String>>[
      if (role != null)
        MapEntry<String, String>(
          'Current role',
          '${role.roleTitle} · ${role.organization}',
        ),
      if (since != null)
        MapEntry<String, String>(
          'Work history',
          '${snapshot.workRoleCount} roles since $since',
        ),
      if (education != null)
        MapEntry<String, String>(
          'Education',
          '${education.roleTitle} · ${education.organization}',
        ),
      MapEntry<String, String>(
        'Credentials',
        '${snapshot.certifications.length} verified certifications',
      ),
      if (snapshot.spokenLanguages.isNotEmpty)
        MapEntry<String, String>(
          'Languages',
          snapshot.spokenLanguages
              .map((String l) => l.split(' · ').first)
              .join(', '),
        ),
      MapEntry<String, String>(
        'Resume',
        'Updated ${snapshot.releaseMetadata.resumeUpdatedLabel}',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      cardKey: const ValueKey<String>('quick-facts-snapshot'),
      title: 'Snapshot',
      icon: Icons.badge_outlined,
      colors: colors,
      children: <Widget>[
        for (final MapEntry<String, String> fact in _facts())
          _FactRow(
            label: fact.key,
            value: fact.value,
            colors: colors,
            styles: styles,
          ),
      ],
    );
  }
}

class _PreferenceCard extends StatelessWidget {
  final Key cardKey;
  final String title;
  final IconData icon;
  final List<PreferenceItem> items;
  final String? footnoteLabel;
  final String? footnote;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.cardKey,
    required this.title,
    required this.icon,
    required this.items,
    required this.colors,
    required this.styles,
    this.footnoteLabel,
    this.footnote,
  });

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      cardKey: cardKey,
      title: title,
      icon: icon,
      colors: colors,
      children: <Widget>[
        for (final PreferenceLevel level in PreferenceLevel.values)
          if (items.any((PreferenceItem i) => i.level == level))
            _PreferenceGroup(
              level: level,
              items: items
                  .where((PreferenceItem i) => i.level == level)
                  .toList(growable: false),
              colors: colors,
              styles: styles,
            ),
        if (footnote != null && footnoteLabel != null)
          _FactRow(
            label: footnoteLabel!,
            value: footnote!,
            colors: colors,
            styles: styles,
          ),
      ],
    );
  }
}

class _PreferenceGroup extends StatelessWidget {
  final PreferenceLevel level;
  final List<PreferenceItem> items;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.level,
    required this.items,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTop =
        level == PreferenceLevel.first || level == PreferenceLevel.second;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            level.label,
            style: styles.monoTag.copyWith(color: colors.inkSecondary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items
                .map(
                  (PreferenceItem item) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isTop ? colors.badgeBg : colors.surfaceMuted,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isTop
                            ? colors.accent.withValues(alpha: 0.4)
                            : colors.border,
                      ),
                    ),
                    child: HighlightedText(
                      text: item.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isTop ? colors.badgeText : colors.inkPrimary,
                        fontWeight: isTop ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _QuickFactsActions extends StatelessWidget {
  final PortfolioSnapshot snapshot;
  final PortfolioViewModel viewModel;
  final PortfolioColors colors;

  const new({
    required this.snapshot,
    required this.viewModel,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: <Widget>[
        FilledButton.icon(
          key: const ValueKey<String>('quick-facts-contact'),
          onPressed: () => unawaited(
            ContactOptionsDialog.show(context, viewModel: viewModel),
          ),
          icon: const Icon(Icons.mail_outline_rounded, size: 18),
          label: const Text('Get in touch'),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
        ),
        OutlinedButton.icon(
          key: const ValueKey<String>('quick-facts-download-resume'),
          onPressed: () => unawaited(
            viewModel.openExternalLink(
              snapshot.releaseMetadata.resumeDownloadUrl,
            ),
          ),
          icon: const Icon(Icons.download_rounded, size: 18),
          label: const Text('Download resume'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
        ),
      ],
    );
  }
}
