import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/portfolio_section_tab.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';

/// Minimalistic fuzzy search bar filtering across projects, career, and skills.
class PortfolioSearchBar extends StatefulWidget {
  /// Callback invoked when the user jumps to matches inside another [PortfolioSectionTab].
  final ValueChanged<PortfolioSectionTab> onSelectTab;

  /// Creates a [PortfolioSearchBar].
  const new({required this.onSelectTab, super.key});

  @override
  State<PortfolioSearchBar> createState() => _PortfolioSearchBarState();
}

class _PortfolioSearchBarState extends State<PortfolioSearchBar> {
  static const List<String> _placeholderHints = <String>[
    'Search "Kafka", "Kubernetes", or "A2UI"…',
    'Search "Saxo Bank", "Senior Associate", or "Helm"…',
    'Search "ContourGen", "Flutter", or "Calculator"…',
    'Search "OutSystems", "Veracode", or "SQL"…',
  ];

  final TextEditingController _controller = TextEditingController();
  Timer? _hintTimer;
  int _hintIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncHintTimer(disableAnimations: MediaQuery.disableAnimationsOf(context));
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _syncHintTimer({required bool disableAnimations}) {
    if (disableAnimations) {
      _hintTimer?.cancel();
      _hintTimer = null;
      return;
    }
    _hintTimer ??= Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || _controller.text.isNotEmpty) {
        return;
      }
      setState(() {
        _hintIndex = (_hintIndex + 1) % _placeholderHints.length;
      });
    });
  }

  void _syncExternalClear(String vmQuery) {
    if (vmQuery.isEmpty && _controller.text.isNotEmpty) {
      _controller.clear();
    }
  }

  void _clearSearch() {
    _controller.clear();
    context.read<PortfolioViewModel>().clearSearchQuery();
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles styles = PortfolioTextStyles.of(context);
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final PortfolioSectionTab activeTab = context.select(
      (PortfolioViewModel vm) => vm.activeTab,
    );
    final String query = context.select(
      (PortfolioViewModel vm) => vm.searchQuery,
    );
    _syncExternalClear(query);

    final PortfolioViewModel vm = context.watch<PortfolioViewModel>();
    final bool hasQuery = vm.hasSearchQuery;
    final int activeCount = vm.searchMatchCountForTab(activeTab);

    return MaxWidthSection(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(
                  textField: true,
                  label: 'Fuzzy search across projects, experience, and skills',
                  child: DecoratedBox(
                    key: const ValueKey<String>('portfolio-search-container'),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: hasQuery ? colors.accent : colors.border,
                        width: hasQuery ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        const SizedBox(width: 14),
                        ExcludeSemantics(
                          child: Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: hasQuery
                                ? colors.accent
                                : colors.inkSecondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: <Widget>[
                              if (_controller.text.isEmpty)
                                Positioned.fill(
                                  child: _buildAnimatedHint(
                                    context,
                                    colors,
                                    disableAnimations: disableAnimations,
                                  ),
                                ),
                              TextField(
                                key: const ValueKey<String>(
                                  'portfolio-search-input',
                                ),
                                controller: _controller,
                                onChanged: vm.setSearchQuery,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: colors.inkPrimary),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (hasQuery) ...<Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.badgeBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$activeCount in ${activeTab.label}',
                              style: styles.monoTag.copyWith(
                                color: colors.badgeText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            key: const ValueKey<String>(
                              'portfolio-search-clear',
                            ),
                            tooltip: 'Clear search',
                            onPressed: _clearSearch,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 19,
                              color: colors.inkPrimary,
                            ),
                            style: IconButton.styleFrom(
                              minimumSize: const Size(48, 48),
                            ),
                          ),
                        ] else
                          const SizedBox(width: 12),
                      ],
                    ),
                  ),
                ),
                if (hasQuery)
                  _buildCrossTabSuggestions(
                    context,
                    vm,
                    activeTab,
                    colors,
                    styles,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedHint(
    BuildContext context,
    PortfolioColors colors, {
    required bool disableAnimations,
  }) {
    final TextStyle? hintStyle = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: colors.inkSecondary);

    return IgnorePointer(
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (Widget child, Animation<double> animation) {
                if (disableAnimations) {
                  return child;
                }
                final Animation<Offset> slide = Tween<Offset>(
                  begin: const Offset(0, 0.35),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              child: Align(
                key: ValueKey<int>(_hintIndex),
                alignment: Alignment.centerLeft,
                child: Text(
                  _placeholderHints[_hintIndex],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: hintStyle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCrossTabSuggestions(
    BuildContext context,
    PortfolioViewModel vm,
    PortfolioSectionTab activeTab,
    PortfolioColors colors,
    PortfolioTextStyles styles,
  ) {
    final List<Widget> pills = <Widget>[];
    for (final PortfolioSectionTab tab in PortfolioSectionTab.values) {
      if (tab == activeTab) {
        continue;
      }
      final int matches = vm.searchMatchCountForTab(tab);
      if (matches <= 0) {
        continue;
      }
      pills.add(
        OutlinedButton.icon(
          key: ValueKey<String>('search-jump-${tab.name}'),
          onPressed: () => widget.onSelectTab(tab),
          icon: const Icon(Icons.arrow_forward_rounded, size: 15),
          label: Text('$matches in ${tab.label}'),
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.badgeText,
            backgroundColor: colors.badgeBg,
            side: BorderSide(color: colors.accent.withValues(alpha: 0.3)),
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            textStyle: styles.monoTag.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    if (pills.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Text(
            'Also matched:',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontSize: 13, color: colors.inkSecondary),
          ),
          ...pills,
        ],
      ),
    );
  }
}
