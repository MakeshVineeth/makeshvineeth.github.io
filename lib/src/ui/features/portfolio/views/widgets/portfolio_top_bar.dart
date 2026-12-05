import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/portfolio_section_tab.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';

/// Sticky top navigation bar with brand identity, section tabs, and theme menu.
class PortfolioTopBar extends StatelessWidget {
  /// Callback triggered when the user taps the brand logo or name to return home.
  final VoidCallback onBrandTap;

  /// Callback triggered when the user selects a primary section [tab].
  final ValueChanged<PortfolioSectionTab> onSelectTab;

  /// Callback triggered when the user selects the Contact navigation action.
  final VoidCallback onContactPressed;

  /// Callback triggered when the user shares the portfolio website link.
  final VoidCallback onSharePortfolio;

  /// Creates a [PortfolioTopBar].
  const new({
    required this.onBrandTap,
    required this.onSelectTab,
    required this.onContactPressed,
    required this.onSharePortfolio,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final String brandName = context.select(
      (PortfolioViewModel vm) => vm.snapshot.brandName,
    );
    final PortfolioSectionTab activeTab = context.select(
      (PortfolioViewModel vm) => vm.activeTab,
    );
    final ThemeMode themeMode = context.select(
      (PortfolioViewModel vm) => vm.themeMode,
    );
    final double width = MediaQuery.sizeOf(context).width;
    final bool showInlineTabs = width >= 860;
    final bool showContactLink = width >= 960;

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
              child: Align(
                alignment: Alignment.centerLeft,
                child: _BrandBadge(
                  brandName: brandName,
                  colors: colors,
                  onTap: onBrandTap,
                ),
              ),
            ),
            if (showInlineTabs) ...<Widget>[
              _TopTabBar(
                activeTab: activeTab,
                colors: colors,
                onSelectTab: onSelectTab,
              ),
              const SizedBox(width: 6),
            ],
            if (showContactLink) ...<Widget>[
              Semantics(
                hint: 'Opens contact options',
                child: TextButton(
                  key: const ValueKey<String>('nav-contact-button'),
                  onPressed: onContactPressed,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(
                    'Contact',
                    style: TextStyle(color: colors.inkSecondary),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ] else ...<Widget>[
              IconButton(
                key: const ValueKey<String>('nav-contact-button'),
                tooltip: 'Contact',
                onPressed: onContactPressed,
                icon: Icon(
                  Icons.mail_outline_rounded,
                  size: 20,
                  color: colors.inkPrimary,
                ),
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  backgroundColor: colors.surfaceMuted,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: colors.border),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            IconButton(
              key: const ValueKey<String>('nav-share-portfolio'),
              tooltip: 'Share portfolio',
              onPressed: onSharePortfolio,
              icon: Icon(
                Icons.share_rounded,
                size: 20,
                color: colors.inkPrimary,
              ),
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor: colors.surfaceMuted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: colors.border),
                ),
              ),
            ),
            const SizedBox(width: 6),
            _ThemeModeMenuButton(themeMode: themeMode, colors: colors),
          ],
        ),
      ),
    );
  }
}

class _TopTabBar extends StatelessWidget {
  final PortfolioSectionTab activeTab;
  final PortfolioColors colors;
  final ValueChanged<PortfolioSectionTab> onSelectTab;

  const new({
    required this.activeTab,
    required this.colors,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: PortfolioSectionTab.values
          .map((PortfolioSectionTab tab) {
            final bool isSelected = tab == activeTab;
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Semantics(
                button: true,
                selected: isSelected,
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    key: ValueKey<String>('nav-tab-${tab.name}'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelectTab(tab),
                    child: AnimatedContainer(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? colors.badgeBg : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? colors.accent.withValues(alpha: 0.35)
                              : Colors.transparent,
                        ),
                      ),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          style:
                              (Theme.of(context).textTheme.labelLarge ??
                                      const TextStyle(fontSize: 14))
                                  .copyWith(
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? colors.badgeText
                                        : colors.inkSecondary,
                                  ),
                          child: Text(tab.label),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          })
          .toList(growable: false),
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
  final VoidCallback onTap;

  const new({
    required this.brandName,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Go to $brandName Hub home',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey<String>('nav-brand-home'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ExcludeSemantics(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: colors.border),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/logos/makeshtech-logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
