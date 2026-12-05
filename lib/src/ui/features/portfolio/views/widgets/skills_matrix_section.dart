import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/certification_entry.dart';
import '../../../../../domain/models/skill_category_group.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/highlighted_text.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';
import 'certification_card.dart';

/// Categorized technical skill matrix and certifications showcase view.
class SkillsMatrixSection extends StatelessWidget {
  /// Creates a [SkillsMatrixSection].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.of(context);
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    final List<SkillCategoryGroup> categories = context.select(
      (PortfolioViewModel vm) => vm.visibleSkillCategories,
    );
    final List<CertificationEntry> certifications = context.select(
      (PortfolioViewModel vm) => vm.visibleCertifications,
    );
    final bool hasSearchQuery = context.select(
      (PortfolioViewModel vm) => vm.hasSearchQuery,
    );
    final List<String> honors = context.select(
      (PortfolioViewModel vm) => vm.snapshot.honors,
    );
    final List<String> spokenLanguages = context.select(
      (PortfolioViewModel vm) => vm.snapshot.spokenLanguages,
    );
    final double width = MediaQuery.sizeOf(context).width;

    return MaxWidthSection(
      child: Padding(
        padding: EdgeInsets.only(top: width < 600 ? 24 : 36, bottom: 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Categorized skill set', style: monoStyles.monoKicker),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Technical stack & engineering domains',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Text(
                'Production tooling spanning agentic UI protocols, distributed .NET and Kafka backends, Kubernetes GitOps platforms, security compliance, OutSystems, and Flutter.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 24),
            if (categories.isEmpty)
              _EmptySkillsNotice(colors: colors)
            else
              _ResponsiveSkillGrid(
                categories: categories,
                colors: colors,
                monoStyles: monoStyles,
              ),
            if (certifications.isNotEmpty) ...<Widget>[
              const SizedBox(height: 36),
              Text('Verified credentials', style: monoStyles.monoKicker),
              const SizedBox(height: 8),
              Semantics(
                header: true,
                child: Text(
                  'Certifications & honors',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 16),
              _ResponsiveCertificationGrid(
                certifications: certifications,
                colors: colors,
                monoStyles: monoStyles,
                viewModel: viewModel,
              ),
            ],
            if (!hasSearchQuery &&
                (honors.isNotEmpty || spokenLanguages.isNotEmpty)) ...<Widget>[
              const SizedBox(height: 16),
              _HonorsAndLanguagesRow(
                honors: honors,
                spokenLanguages: spokenLanguages,
                colors: colors,
                monoStyles: monoStyles,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResponsiveSkillGrid extends StatelessWidget {
  final List<SkillCategoryGroup> categories;
  final PortfolioColors colors;
  final PortfolioTextStyles monoStyles;

  const new({
    required this.categories,
    required this.colors,
    required this.monoStyles,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        final int columns = switch (maxWidth) {
          >= 920 => 3,
          >= 580 => 2,
          _ => 1,
        };

        const double spacing = 16;
        final double cardWidth =
            (maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: categories
              .map(
                (SkillCategoryGroup group) => SizedBox(
                  width: cardWidth,
                  child: _SkillCategoryCard(
                    group: group,
                    colors: colors,
                    monoStyles: monoStyles,
                  ),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}

class _ResponsiveCertificationGrid extends StatelessWidget {
  final List<CertificationEntry> certifications;
  final PortfolioColors colors;
  final PortfolioTextStyles monoStyles;
  final PortfolioViewModel viewModel;

  const new({
    required this.certifications,
    required this.colors,
    required this.monoStyles,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        final int columns = switch (maxWidth) {
          >= 920 => certifications.length == 4 ? 2 : 3,
          >= 580 => 2,
          _ => 1,
        };
        const double spacing = 16;
        final double cardWidth =
            (maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: certifications
              .map(
                (CertificationEntry cert) => SizedBox(
                  width: cardWidth,
                  child: CertificationCard(
                    certification: cert,
                    colors: colors,
                    styles: monoStyles,
                    onVerifyCredential: cert.credentialUrl == null
                        ? null
                        : () => unawaited(
                            viewModel.openExternalLink(cert.credentialUrl!),
                          ),
                  ),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}

class _HonorsAndLanguagesRow extends StatelessWidget {
  final List<String> honors;
  final List<String> spokenLanguages;
  final PortfolioColors colors;
  final PortfolioTextStyles monoStyles;

  const new({
    required this.honors,
    required this.spokenLanguages,
    required this.colors,
    required this.monoStyles,
  });

  @override
  Widget build(BuildContext context) {
    final List<SkillCategoryGroup> groups = <SkillCategoryGroup>[
      if (honors.isNotEmpty)
        SkillCategoryGroup(
          id: 'honors-awards',
          title: 'Honors & awards',
          subtitle: 'Academic and institutional recognitions',
          skills: honors,
        ),
      if (spokenLanguages.isNotEmpty)
        SkillCategoryGroup(
          id: 'spoken-languages',
          title: 'Languages',
          subtitle: 'Working and native communication proficiencies',
          skills: spokenLanguages,
        ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        final int columns = maxWidth >= 640 && groups.length > 1 ? 2 : 1;
        const double spacing = 16;
        final double cardWidth =
            (maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: groups
              .map(
                (SkillCategoryGroup group) => SizedBox(
                  width: cardWidth,
                  child: _SkillCategoryCard(
                    group: group,
                    colors: colors,
                    monoStyles: monoStyles,
                  ),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}

class _SkillCategoryCard extends StatelessWidget {
  final SkillCategoryGroup group;
  final PortfolioColors colors;
  final PortfolioTextStyles monoStyles;

  const new({
    required this.group,
    required this.colors,
    required this.monoStyles,
  });

  IconData _iconForGroup(String id) {
    return switch (id) {
      'ai-native-dev' => Icons.auto_awesome_rounded,
      'backend-messaging' => Icons.hub_rounded,
      'apis-data' => Icons.storage_rounded,
      'devops-platform' => Icons.cloud_queue_rounded,
      'gitops-policy' => Icons.account_tree_rounded,
      'observability' => Icons.insights_rounded,
      'app-security' => Icons.verified_user_rounded,
      'engineering-practices' => Icons.architecture_rounded,
      'frontend-mobile' => Icons.devices_rounded,
      'honors-awards' => Icons.emoji_events_rounded,
      'spoken-languages' => Icons.translate_rounded,
      _ => Icons.code_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: DecoratedBox(
        key: ValueKey<String>('skill-category-${group.id}'),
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
                    child: Icon(
                      _iconForGroup(group.id),
                      size: 20,
                      color: colors.badgeText,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: HighlightedText(
                      text: group.title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colors.inkPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              HighlightedText(
                text: group.subtitle,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: group.skills
                    .map(
                      (String skill) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceMuted,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: colors.border),
                        ),
                        child: HighlightedText(
                          text: skill,
                          style: monoStyles.monoTag.copyWith(
                            color: colors.inkPrimary,
                          ),
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySkillsNotice extends StatelessWidget {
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
        'No skill categories matched your current search.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
