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
    final ThemeMode themeMode = context.select(
      (PortfolioViewModel vm) => vm.themeMode,
    );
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
            _ThemeModeMenuButton(themeMode: themeMode, colors: colors),
          ],
        ),
      ),
    );
  }
}

class _ThemeModeMenuButton extends StatelessWidget {
  final ThemeMode themeMode;
  final PortfolioColors colors;

  const new({required this.themeMode, required this.colors});

  static String _labelForMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'System',
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
    };
  }

  static IconData _iconForMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => Icons.brightness_auto_rounded,
      ThemeMode.light => Icons.light_mode_rounded,
      ThemeMode.dark => Icons.dark_mode_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ThemeMode>(
      key: const ValueKey<String>('theme-mode-button'),
      tooltip: 'Theme: ${_labelForMode(themeMode)}',
      initialValue: themeMode,
      color: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.border),
      ),
      onSelected: (ThemeMode mode) =>
          context.read<PortfolioViewModel>().setThemeMode(mode),
      itemBuilder: (BuildContext context) {
        return ThemeMode.values
            .map(
              (ThemeMode mode) => PopupMenuItem<ThemeMode>(
                key: ValueKey<String>('theme-mode-${mode.name}'),
                value: mode,
                height: 48,
                child: Row(
                  children: <Widget>[
                    Icon(
                      _iconForMode(mode),
                      size: 18,
                      color: mode == themeMode
                          ? colors.accent
                          : colors.inkSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _labelForMode(mode),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.inkPrimary,
                          fontWeight: mode == themeMode
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (mode == themeMode)
                      Icon(Icons.check_rounded, size: 17, color: colors.accent),
                  ],
                ),
              ),
            )
            .toList(growable: false);
      },
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: colors.surfaceMuted,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.border),
        ),
        alignment: Alignment.center,
        child: Icon(
          _iconForMode(themeMode),
          size: 20,
          color: colors.inkPrimary,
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
