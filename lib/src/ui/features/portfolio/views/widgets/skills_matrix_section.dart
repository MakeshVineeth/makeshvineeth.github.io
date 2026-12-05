import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/certification_entry.dart';
import '../../../../../domain/models/skill_category_group.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';

/// Categorized technical skill matrix and certifications showcase view.
class SkillsMatrixSection extends StatelessWidget {
  /// Creates a [SkillsMatrixSection].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.of(context);
    final List<SkillCategoryGroup> categories = context.select(
      (PortfolioViewModel vm) => vm.snapshot.skillCategories,
    );
    final List<CertificationEntry> certifications = context.select(
      (PortfolioViewModel vm) => vm.snapshot.certifications,
    );
    final double width = MediaQuery.sizeOf(context).width;

    return MaxWidthSection(
      child: Padding(
        padding: EdgeInsets.only(top: width < 600 ? 24 : 40, bottom: 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('CATEGORIZED SKILL SET', style: monoStyles.monoKicker),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Technical Stack & Engineering Domains',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Text(
                'Production tooling spanning AI-native workflows, distributed .NET and Kafka backends, Kubernetes GitOps platforms, security compliance, and cross-platform Flutter UI.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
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
            ),
            const SizedBox(height: 36),
            Text('VERIFIED CREDENTIALS', style: monoStyles.monoKicker),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Certifications',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: certifications
                  .map(
                    (CertificationEntry cert) => _CertificationBadge(
                      certification: cert,
                      colors: colors,
                      monoStyles: monoStyles,
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ),
      ),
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
                    child: Text(
                      group.title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colors.inkPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                group.subtitle,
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
                        child: Text(
                          skill,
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

class _CertificationBadge extends StatelessWidget {
  final CertificationEntry certification;
  final PortfolioColors colors;
  final PortfolioTextStyles monoStyles;

  const new({
    required this.certification,
    required this.colors,
    required this.monoStyles,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.workspace_premium_rounded, color: colors.accent),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    certification.title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontSize: 15),
                  ),
                  Text(
                    certification.issuer,
                    style: monoStyles.monoTag.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
