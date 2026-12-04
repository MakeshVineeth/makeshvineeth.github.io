import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';

/// Sticky top navigation bar with brand identity, section jump, and theme toggle.
class PortfolioTopBar extends StatelessWidget {
  /// Callback triggered when the user selects the Projects navigation action.
  final VoidCallback onScrollToProjects;

  /// Callback triggered when the user selects the Contact navigation action.
  final VoidCallback onContactPressed;

  /// Creates a [PortfolioTopBar].
  const new({
    required this.onScrollToProjects,
    required this.onContactPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.of(context);
    final String brandName = context.select(
      (PortfolioViewModel vm) => vm.snapshot.brandName,
    );
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool showNavLinks = MediaQuery.sizeOf(context).width >= 480;

    return SliverAppBar(
      pinned: true,
      toolbarHeight: 68,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: colors.border),
      ),
      titleSpacing: 0,
      title: MaxWidthSection(
        child: Row(
          children: <Widget>[
            Expanded(
              child: _BrandBadge(
                brandName: brandName,
                colors: colors,
                monoMonogram: monoStyles.monoMonogram,
              ),
            ),
            if (showNavLinks) ...<Widget>[
              TextButton(
                onPressed: onScrollToProjects,
                child: Text(
                  'Projects',
                  style: TextStyle(color: colors.inkSecondary),
                ),
              ),
              const SizedBox(width: 4),
              Semantics(
                hint: 'Opens email client',
                child: TextButton(
                  onPressed: onContactPressed,
                  child: Text(
                    'Contact',
                    style: TextStyle(color: colors.inkSecondary),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            IconButton(
              tooltip: isDark
                  ? 'Switch to light theme'
                  : 'Switch to dark theme',
              onPressed: () => context
                  .read<PortfolioViewModel>()
                  .toggleThemeMode(Theme.of(context).brightness),
              style: IconButton.styleFrom(
                backgroundColor: colors.surfaceMuted,
                foregroundColor: colors.inkPrimary,
                minimumSize: const Size(48, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: colors.border),
                ),
              ),
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandBadge extends StatelessWidget {
  final String brandName;
  final PortfolioColors colors;
  final TextStyle monoMonogram;

  const new({
    required this.brandName,
    required this.colors,
    required this.monoMonogram,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: Container(
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.accent,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text('MT', style: monoMonogram),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            brandName,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.inkPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
