import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/portfolio_section_tab.dart';
import '../../../../../domain/models/search_suggestion.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';

/// Minimalistic fuzzy search bar with dynamic suggestions and recent history.
class PortfolioSearchBar extends StatefulWidget {
  /// Callback invoked when the user jumps to matches inside another [PortfolioSectionTab].
  final ValueChanged<PortfolioSectionTab> onSelectTab;

  /// Callback invoked to scroll past the hero section to matching projects.
  final VoidCallback? onScrollToProjects;

  /// Creates a [PortfolioSearchBar].
  const new({required this.onSelectTab, this.onScrollToProjects, super.key});

  @override
  State<PortfolioSearchBar> createState() => _PortfolioSearchBarState();
}

class _PortfolioSearchBarState extends State<PortfolioSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _searchFieldLink = LayerLink();
  final OverlayPortalController _overlayController = OverlayPortalController();
  static const Object _tapRegionGroupId = 'portfolio-search-bar';
  Timer? _hintTimer;
  int _hintIndex = 0;
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncHintTimer(disableAnimations: MediaQuery.disableAnimationsOf(context));
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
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

  void _onFocusChanged() {
    if (!mounted) {
      return;
    }
    final bool shouldOpen = _focusNode.hasFocus;
    if (shouldOpen == _isDropdownOpen) {
      return;
    }
    setState(() => _isDropdownOpen = shouldOpen);
    if (shouldOpen) {
      _overlayController.show();
    } else {
      _overlayController.hide();
    }
  }

  void _closeDropdown() {
    _focusNode.unfocus();
    if (_isDropdownOpen && mounted) {
      setState(() => _isDropdownOpen = false);
      _overlayController.hide();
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
      final int hintCount = context
          .read<PortfolioViewModel>()
          .searchPlaceholderHints
          .length;
      if (hintCount <= 1) {
        return;
      }
      setState(() => _hintIndex = (_hintIndex + 1) % hintCount);
    });
  }

  void _syncExternalQuery(String vmQuery) {
    if (vmQuery != _controller.text && !_focusNode.hasFocus) {
      _controller.value = TextEditingValue(
        text: vmQuery,
        selection: TextSelection.collapsed(offset: vmQuery.length),
      );
    } else if (vmQuery.isEmpty && _controller.text.isNotEmpty) {
      _controller.clear();
    }
  }

  void _clearSearch() {
    _controller.clear();
    context.read<PortfolioViewModel>().clearSearchQuery();
  }

  void _submitSearch(String value) {
    final PortfolioViewModel vm = context.read<PortfolioViewModel>();
    vm
      ..setSearchQuery(value)
      ..recordRecentSearch(value);
    _closeDropdown();
  }

  void _selectSuggestion(SearchSuggestion suggestion) {
    final PortfolioViewModel vm = context.read<PortfolioViewModel>();
    final PortfolioSectionTab previousTab = vm.activeTab;
    _controller.value = TextEditingValue(
      text: suggestion.query,
      selection: TextSelection.collapsed(offset: suggestion.query.length),
    );
    vm.applySearchSuggestion(suggestion);
    _closeDropdown();
    if (suggestion.targetTab != previousTab) {
      widget.onSelectTab(suggestion.targetTab);
    }
    if (suggestion.targetTab == PortfolioSectionTab.projects &&
        widget.onScrollToProjects != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onScrollToProjects?.call();
        }
      });
    }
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
    _syncExternalQuery(query);

    final PortfolioViewModel vm = context.watch<PortfolioViewModel>();
    final bool hasQuery = vm.hasSearchQuery;
    final int activeCount = vm.searchMatchCountForTab(activeTab);
    final List<String> hints = vm.searchPlaceholderHints;
    final List<SearchSuggestion> suggestions = _isDropdownOpen
        ? vm.suggestionsForQuery(_controller.text)
        : const <SearchSuggestion>[];

    return MaxWidthSection(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Center(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double dropdownWidth = constraints.maxWidth.clamp(
                0.0,
                580.0,
              );
              return ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TapRegion(
                      groupId: _tapRegionGroupId,
                      onTapOutside: (_) => _closeDropdown(),
                      child: CompositedTransformTarget(
                        link: _searchFieldLink,
                        child: OverlayPortal(
                          controller: _overlayController,
                          overlayChildBuilder: (BuildContext overlayContext) {
                            if (!_isDropdownOpen || suggestions.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return CompositedTransformFollower(
                              link: _searchFieldLink,
                              showWhenUnlinked: false,
                              targetAnchor: Alignment.bottomLeft,
                              offset: const Offset(0, 2),
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: TapRegion(
                                  groupId: _tapRegionGroupId,
                                  child: SizedBox(
                                    width: dropdownWidth,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxHeight: 360,
                                      ),
                                      child: _SearchSuggestionDropdown(
                                        suggestions: suggestions,
                                        colors: colors,
                                        styles: styles,
                                        onSelect: _selectSuggestion,
                                        onRemoveRecent: vm.removeRecentSearch,
                                        onClose: _closeDropdown,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                          child: Semantics(
                            textField: true,
                            label: 'Fuzzy search across projects, experience, skills, and quick facts',
                            child: DecoratedBox(
                              key: const ValueKey<String>(
                                'portfolio-search-container',
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: hasQuery || _isDropdownOpen
                                      ? colors.accent
                                      : colors.border,
                                  width: hasQuery || _isDropdownOpen
                                      ? 1.4
                                      : 1.0,
                                ),
                              ),
                              child: Row(
                                children: <Widget>[
                                  const SizedBox(width: 14),
                                  ExcludeSemantics(
                                    child: Icon(
                                      Icons.search_rounded,
                                      size: 20,
                                      color: hasQuery || _isDropdownOpen
                                          ? colors.accent
                                          : colors.inkSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Stack(
                                      alignment: Alignment.centerLeft,
                                      children: <Widget>[
                                        if (_controller.text.isEmpty &&
                                            hints.isNotEmpty)
                                          Positioned.fill(
                                            child: _buildAnimatedHint(
                                              context,
                                              colors,
                                              hints: hints,
                                              disableAnimations:
                                                  disableAnimations,
                                            ),
                                          ),
                                        TextField(
                                          key: const ValueKey<String>(
                                            'portfolio-search-input',
                                          ),
                                          controller: _controller,
                                          focusNode: _focusNode,
                                          groupId: _tapRegionGroupId,
                                          textInputAction:
                                              TextInputAction.search,
                                          onChanged: vm.setSearchQuery,
                                          onSubmitted: _submitSearch,
                                          onTapOutside: (_) => _closeDropdown(),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: colors.inkPrimary,
                                              ),
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            isDense: true,
                                            contentPadding:
                                                EdgeInsets.symmetric(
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
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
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
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedHint(
    BuildContext context,
    PortfolioColors colors, {
    required List<String> hints,
    required bool disableAnimations,
  }) {
    final TextStyle? hintStyle = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: colors.inkSecondary);
    final int safeIndex = _hintIndex % hints.length;

    return IgnorePointer(
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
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
                key: ValueKey<int>(safeIndex),
                alignment: Alignment.centerLeft,
                child: Text(
                  hints[safeIndex],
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
          onPressed: () {
            _focusNode.unfocus();
            widget.onSelectTab(tab);
          },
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

class _SearchSuggestionDropdown extends StatelessWidget {
  final List<SearchSuggestion> suggestions;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;
  final ValueChanged<SearchSuggestion> onSelect;
  final ValueChanged<String> onRemoveRecent;
  final VoidCallback onClose;

  const new({
    required this.suggestions,
    required this.colors,
    required this.styles,
    required this.onSelect,
    required this.onRemoveRecent,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final List<SearchSuggestion> recent = suggestions
        .where((SearchSuggestion s) => s.isRecent)
        .toList(growable: false);
    final List<SearchSuggestion> suggested = suggestions
        .where((SearchSuggestion s) => !s.isRecent)
        .toList(growable: false);

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: DecoratedBox(
        key: const ValueKey<String>('portfolio-search-dropdown'),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.border),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: colors.inkPrimary.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (recent.isNotEmpty) ...<Widget>[
                    _DropdownGroupHeader(
                      label: 'Recent searches',
                      colors: colors,
                      styles: styles,
                      onClose: onClose,
                    ),
                    for (int i = 0; i < recent.length; i++)
                      _SuggestionTile(
                        tileKey: ValueKey<String>('search-recent-$i'),
                        suggestion: recent[i],
                        colors: colors,
                        styles: styles,
                        onSelect: () => onSelect(recent[i]),
                        onRemove: () => onRemoveRecent(recent[i].query),
                      ),
                  ],
                  if (suggested.isNotEmpty) ...<Widget>[
                    if (recent.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: colors.border,
                        ),
                      ),
                    _DropdownGroupHeader(
                      label: 'Suggested for recruiters',
                      colors: colors,
                      styles: styles,
                      onClose: recent.isEmpty ? onClose : null,
                    ),
                    for (int i = 0; i < suggested.length; i++)
                      _SuggestionTile(
                        tileKey: ValueKey<String>('search-suggestion-$i'),
                        suggestion: suggested[i],
                        colors: colors,
                        styles: styles,
                        onSelect: () => onSelect(suggested[i]),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DropdownGroupHeader extends StatelessWidget {
  final String label;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;
  final VoidCallback? onClose;

  const new({
    required this.label,
    required this.colors,
    required this.styles,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: styles.monoTag.copyWith(
                  color: colors.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onClose != null)
              IconButton(
                key: const ValueKey<String>('search-dropdown-close'),
                tooltip: 'Close suggestions',
                onPressed: onClose,
                icon: Icon(
                  Icons.keyboard_arrow_up_rounded,
                  size: 20,
                  color: colors.inkSecondary,
                ),
                style: IconButton.styleFrom(
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  minimumSize: const Size(32, 32),
                  fixedSize: const Size(32, 32),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  final Key tileKey;
  final SearchSuggestion suggestion;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;
  final VoidCallback onSelect;
  final VoidCallback? onRemove;

  const new({
    required this.tileKey,
    required this.suggestion,
    required this.colors,
    required this.styles,
    required this.onSelect,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: tileKey,
        onTap: onSelect,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: <Widget>[
                Icon(
                  suggestion.isRecent
                      ? Icons.history_rounded
                      : Icons.auto_awesome_rounded,
                  size: 17,
                  color: suggestion.isRecent
                      ? colors.inkSecondary
                      : colors.accent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    suggestion.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.inkPrimary),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: suggestion.isRecent
                        ? colors.surfaceMuted
                        : colors.badgeBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    suggestion.isRecent ? 'Recent' : suggestion.targetTab.label,
                    style: styles.monoTag.copyWith(
                      color: suggestion.isRecent
                          ? colors.inkSecondary
                          : colors.badgeText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                if (onRemove != null)
                  IconButton(
                    tooltip: 'Remove recent search',
                    onPressed: onRemove,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: colors.inkSecondary,
                    ),
                    style: IconButton.styleFrom(
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      minimumSize: const Size(32, 32),
                      fixedSize: const Size(32, 32),
                    ),
                  )
                else
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: Center(
                      child: Icon(
                        Icons.north_west_rounded,
                        size: 15,
                        color: colors.inkSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
