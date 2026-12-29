import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/feature_tour_provider.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/theme/app_colors.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/core/widgets/empty_state_view.dart';
import 'package:rawat/core/widgets/feature_showcase_target.dart';
import 'package:rawat/core/widgets/rawat_logo_mark.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:rawat/features/maintenance/presentation/widgets/maintenance_card.dart';
import 'package:rawat/features/maintenance/presentation/widgets/maintenance_sheets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    required this.onOpenDetail,
    required this.onOpenAddItem,
    super.key,
    this.onOpenAssets,
  });

  final ValueChanged<String> onOpenDetail;
  final VoidCallback onOpenAddItem;
  final VoidCallback? onOpenAssets;

  Future<void> _handleCompleteToday(
    BuildContext context,
    WidgetRef ref,
    MaintenanceItem item,
  ) async {
    await ref.read(dashboardNotifierProvider.notifier).completeItemToday(item);
  }

  Future<void> _handleUpdateMeter(
    BuildContext context,
    WidgetRef ref,
    MaintenanceItem item,
  ) async {
    final newMeter = await showUpdateMeterSheet(context, item: item);
    if (newMeter == null || !context.mounted) {
      return;
    }
    final l10n = context.l10n;
    final err = await ref
        .read(dashboardNotifierProvider.notifier)
        .updateMeter(item: item, newMeter: newMeter);
    if (err != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.localizedMessage(l10n))),
      );
    }
  }

  Future<void> _handleAddNoteForRecentLog(
    BuildContext context,
    WidgetRef ref,
    RecentCompletionToast recent,
  ) async {
    final input = await showLogNoteSheet(
      context,
      itemName: recent.itemName,
      initialNote: recent.log.note,
      initialCostAmount: recent.log.costAmount,
    );
    if (input == null || !context.mounted) {
      return;
    }
    await ref.read(dashboardNotifierProvider.notifier).saveLogNote(
          logId: recent.log.id,
          note: input.note,
          costAmount: input.costAmount,
          clearCost: input.costAmount == null,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final asyncDashboard = ref.watch(dashboardNotifierProvider);
    final tourKeys = ref.watch(featureTourKeysProvider);
    final theme = Theme.of(context);

    ref.listen<Failure?>(
      dashboardNotifierProvider.select((s) => s.value?.actionFailure),
      (previous, next) {
        if (next != null && next != previous && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(next.localizedMessage(l10n))),
          );
          ref.read(dashboardNotifierProvider.notifier).clearActionError();
        }
      },
    );

    final isSearchOpen = asyncDashboard.value?.isSearchOpen ?? false;

    return _DashboardKeyScope(
      isSearchOpen: isSearchOpen,
      onOpenSearch: () => ref
          .read(dashboardNotifierProvider.notifier)
          .setSearchOpen(open: true),
      onCloseSearch: () => ref
          .read(dashboardNotifierProvider.notifier)
          .setSearchOpen(open: false),
      child: Scaffold(
        // Disembunyikan saat mode cari agar tidak melayang menutupi hasil di atas keyboard.
        floatingActionButton: isSearchOpen
            ? null
            : FeatureShowcaseTarget(
                showcaseKey: tourKeys.addTemplateFabKey,
                title: l10n.tourTemplateFabTitle,
                description: l10n.tourTemplateFabDesc,
                targetShapeBorder: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
                child: FloatingActionButton(
                  onPressed: onOpenAddItem,
                  tooltip: l10n.addItemTooltip,
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  child: const Icon(Icons.add_rounded, size: 28),
                ),
              ),
        body: SafeArea(
        child: asyncDashboard.when(
          loading: () => const _DashboardSkeletonView(),
          error: (error, _) => EmptyStateView(
            icon: Icons.error_outline_rounded,
            title: l10n.loadErrorTitle,
            description: localizedErrorMessage(error, l10n),
            actionLabel: l10n.reloadAction,
            onAction: () =>
                ref.read(dashboardNotifierProvider.notifier).refresh(),
          ),
          data: (state) {
            final emptyState = state.visibleItems.isEmpty
                ? state.hasActiveFilter
                    ? EmptyStateView(
                        icon: Icons.filter_alt_off_outlined,
                        title: l10n.emptyFilterTitle,
                        description: l10n.emptyFilterDesc,
                        actionLabel: l10n.clearFilterAction,
                        actionIcon: Icons.filter_alt_off_rounded,
                        onAction: () => ref
                            .read(dashboardNotifierProvider.notifier)
                            .clearFilters(),
                      )
                    : EmptyStateView(
                    icon: Icons.check_circle_outline_rounded,
                    title: state.selectedCategory != null
                        ? l10n.emptyCategoryTitle
                        : l10n.emptyScopeTitle(
                            state.selectedScope.localizedLabel(l10n),
                          ),
                    description: l10n.emptyDashboardDesc,
                    actionLabel: l10n.addItemButton,
                    onAction: onOpenAddItem,
                  )
                : null;

            Widget buildCard(int index) {
              final item = state.visibleItems[index];
              return MaintenanceCard(
                item: item,
                referenceDate: state.referenceDate,
                isBusy: state.busyItemIds.contains(item.id),
                onTapCard: () => onOpenDetail(item.id),
                onCompleteToday: () =>
                    _handleCompleteToday(context, ref, item),
                onUpdateMeter: item.triggerType == TriggerType.usage
                    ? () => _handleUpdateMeter(context, ref, item)
                    : null,
              );
            }

            final header = _DashboardHeader(
              referenceDate: state.referenceDate,
              urgentCount: state.urgentCountInScope,
              selectedScope: state.selectedScope,
              onScopeChanged: (scope) =>
                  ref.read(dashboardNotifierProvider.notifier).setScope(scope),
              isSearchOpen: state.isSearchOpen,
              onSearchToggle: () => ref
                  .read(dashboardNotifierProvider.notifier)
                  .setSearchOpen(open: !state.isSearchOpen),
              onOpenAssets: onOpenAssets,
              assetsShowcaseKey: tourKeys.assetsButtonKey,
            );
            final categoryBar = _CategoryFilterBar(
              selectedCategory: state.selectedCategory,
              onSelected: (cat) => ref
                  .read(dashboardNotifierProvider.notifier)
                  .setCategory(cat),
              selectedStatus: state.selectedStatus,
              statusCounts: state.statusCounts,
              onStatusSelected: (status) => ref
                  .read(dashboardNotifierProvider.notifier)
                  .setStatus(status),
            );
            final filterSection = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.isSearchOpen)
                  _DashboardSearchField(
                    query: state.searchQuery,
                    onChanged: (q) => ref
                        .read(dashboardNotifierProvider.notifier)
                        .setSearchQuery(q),
                    onClose: () => ref
                        .read(dashboardNotifierProvider.notifier)
                        .setSearchOpen(open: false),
                  ),
                categoryBar,
              ],
            );

            return Stack(
              children: [
                // Header & filter ikut tergulung bersama daftar agar layar kecil,
                // font besar, dan keyboard tetap menyisakan ruang untuk kartu.
                CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: ColoredBox(
                        color: theme.colorScheme.surface,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 760,
                                ),
                                child: header,
                              ),
                            ),
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 760,
                                ),
                                child: filterSection,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: Divider()),
                    if (emptyState != null)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 760),
                            child: emptyState,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.md,
                          104,
                        ),
                        sliver: SliverList.separated(
                          itemCount: state.visibleItems.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (_, index) => Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 760,
                              ),
                              child: buildCard(index),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                // 4. Floating Feedback Bar setelah 1-Tap Reset (+ Catatan & Urungkan)
                if (state.recentCompletion != null)
                  Positioned(
                    left: AppSpacing.md,
                    right: 84,
                    bottom: AppSpacing.md,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: _CompletionFeedbackCard(
                          toast: state.recentCompletion!,
                          onAddNote: () => _handleAddNoteForRecentLog(
                            context,
                            ref,
                            state.recentCompletion!,
                          ),
                          onUndo: () => ref
                              .read(dashboardNotifierProvider.notifier)
                              .undoRecentCompletion(state.recentCompletion!.log),
                          onDismiss: () => ref
                              .read(dashboardNotifierProvider.notifier)
                              .dismissToast(),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ),
    );
  }
}

class _DashboardKeyScope extends StatefulWidget {
  const _DashboardKeyScope({
    required this.isSearchOpen,
    required this.onOpenSearch,
    required this.onCloseSearch,
    required this.child,
  });

  final bool isSearchOpen;
  final VoidCallback onOpenSearch;
  final VoidCallback onCloseSearch;
  final Widget child;

  @override
  State<_DashboardKeyScope> createState() => _DashboardKeyScopeState();
}

class _DashboardKeyScopeState extends State<_DashboardKeyScope> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) {
      return false;
    }
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) {
      return false;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyF &&
        HardwareKeyboard.instance.isControlPressed) {
      widget.onOpenSearch();
      return true;
    }
    if (widget.isSearchOpen && event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onCloseSearch();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.referenceDate,
    required this.urgentCount,
    required this.selectedScope,
    required this.onScopeChanged,
    required this.isSearchOpen,
    required this.onSearchToggle,
    this.onOpenAssets,
    this.assetsShowcaseKey,
  });

  final DateTime referenceDate;
  final int urgentCount;
  final MaintenanceScope selectedScope;
  final ValueChanged<MaintenanceScope> onScopeChanged;
  final bool isSearchOpen;
  final VoidCallback onSearchToggle;
  final VoidCallback? onOpenAssets;
  final GlobalKey? assetsShowcaseKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dateText = RawatFormatters.shortDate(
      referenceDate,
      localeName: l10n.localeName,
    );
    final subtitle = urgentCount > 0
        ? l10n.dashboardAttention(dateText, urgentCount)
        : l10n.dashboardSortUrgency(dateText);

    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 620;

          final brandContent = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const RawatLogoMark(size: 38),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 2,
                      children: [
                        Text(
                          l10n.appTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.safeGreen.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            l10n.localBadge,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.safeGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.62,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final scopeToggle = _ScopeSegmentedToggle(
            selectedScope: selectedScope,
            onChanged: onScopeChanged,
          );

          final utilityIcons = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onOpenAssets != null)
                if (assetsShowcaseKey != null)
                  FeatureShowcaseTarget(
                    showcaseKey: assetsShowcaseKey!,
                    title: l10n.tourAssetsTitle,
                    description: l10n.tourAssetsDesc,
                    targetShapeBorder: const CircleBorder(),
                    child: IconButton(
                      key: const ValueKey<String>('dashboard_assets_button'),
                      tooltip: l10n.assetsScreenTitle,
                      onPressed: onOpenAssets,
                      icon: const Icon(Icons.badge_outlined),
                    ),
                  )
                else
                  IconButton(
                    key: const ValueKey<String>('dashboard_assets_button'),
                    tooltip: l10n.assetsScreenTitle,
                    onPressed: onOpenAssets,
                    icon: const Icon(Icons.badge_outlined),
                  ),
              IconButton(
                key: const ValueKey<String>('dashboard_search_toggle'),
                tooltip: isSearchOpen
                    ? l10n.searchCloseTooltip
                    : l10n.searchTooltip,
                isSelected: isSearchOpen,
                onPressed: onSearchToggle,
                icon: const Icon(Icons.search_rounded),
                selectedIcon: const Icon(Icons.search_off_rounded),
              ),
            ],
          );

          if (isSearchOpen || isWide) {
            return Row(
              children: [
                if (!isSearchOpen) ...[
                  Expanded(child: brandContent),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  flex: isSearchOpen ? 1 : 0,
                  child: Align(
                    alignment: isSearchOpen
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: scopeToggle,
                  ),
                ),
                utilityIcons,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: brandContent),
                  utilityIcons,
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerLeft,
                child: scopeToggle,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ScopeSegmentedToggle extends StatelessWidget {
  const _ScopeSegmentedToggle({
    required this.selectedScope,
    required this.onChanged,
  });

  final MaintenanceScope selectedScope;
  final ValueChanged<MaintenanceScope> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final containerBg = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: _ScopePillButton(
              icon: Icons.person_outline_rounded,
              label: l10n.scopePersonal,
              selected: selectedScope == MaintenanceScope.personal,
              onTap: () => onChanged(MaintenanceScope.personal),
            ),
          ),
          Flexible(
            child: _ScopePillButton(
              icon: Icons.home_outlined,
              label: l10n.scopeHousehold,
              selected: selectedScope == MaintenanceScope.household,
              onTap: () => onChanged(MaintenanceScope.household),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScopePillButton extends StatelessWidget {
  const _ScopePillButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? theme.colorScheme.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: selected
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurface.withValues(alpha: 0.62),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurface.withValues(alpha: 0.62),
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

class _DashboardSearchField extends StatefulWidget {
  const _DashboardSearchField({
    required this.query,
    required this.onChanged,
    required this.onClose,
  });

  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  @override
  State<_DashboardSearchField> createState() => _DashboardSearchFieldState();
}

class _DashboardSearchFieldState extends State<_DashboardSearchField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.query);

  @override
  void didUpdateWidget(covariant _DashboardSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sinkron saat query dihapus dari luar (mis. tombol Hapus Filter).
    if (widget.query != _controller.text) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey<String>('dashboard_search_field'),
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: widget.onChanged,
              decoration: InputDecoration(
                isDense: true,
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).deleteButtonTooltip,
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _controller.clear();
                            widget.onChanged('');
                          },
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            key: const ValueKey<String>('dashboard_search_close_inline'),
            tooltip: l10n.searchCloseTooltip,
            icon: const Icon(Icons.close_rounded),
            onPressed: widget.onClose,
          ),
        ],
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.selectedCategory,
    required this.onSelected,
    required this.selectedStatus,
    required this.statusCounts,
    required this.onStatusSelected,
  });

  final MaintenanceCategory? selectedCategory;
  final ValueChanged<MaintenanceCategory?> onSelected;
  final HealthLevel? selectedStatus;
  final Map<HealthLevel, int> statusCounts;
  final ValueChanged<HealthLevel?> onStatusSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final statusChips = <(HealthLevel, String, Color)>[
      (HealthLevel.critical, l10n.filterStatusUrgent, AppColors.criticalRed),
      (HealthLevel.soon, l10n.statusSoon, AppColors.soonAmber),
      (HealthLevel.safe, l10n.statusSafe, AppColors.safeGreen),
    ];
    return Container(
      color: theme.colorScheme.surface,
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 6,
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: _CategoryMenuChip(
                selectedCategory: selectedCategory,
                onSelected: onSelected,
              ),
            ),
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.only(right: AppSpacing.xs),
              color: theme.colorScheme.outline.withValues(alpha: 0.6),
            ),
            for (final (level, label, color) in statusChips)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: FilterChip(
                  key: ValueKey<String>('status_filter_${level.name}'),
                  avatar: Icon(Icons.circle, size: 10, color: color),
                  label: Text(
                    l10n.filterChipCount(label, statusCounts[level] ?? 0),
                  ),
                  selected: selectedStatus == level,
                  showCheckmark: false,
                  onSelected: (_) => onStatusSelected(
                    selectedStatus == level ? null : level,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Satu chip ringkas pembuka menu kategori agar filter kategori selalu terlihat
/// di awal baris, tidak terdorong keluar layar oleh chip status.
class _CategoryMenuChip extends StatefulWidget {
  const _CategoryMenuChip({
    required this.selectedCategory,
    required this.onSelected,
  });

  final MaintenanceCategory? selectedCategory;
  final ValueChanged<MaintenanceCategory?> onSelected;

  @override
  State<_CategoryMenuChip> createState() => _CategoryMenuChipState();
}

class _CategoryMenuChipState extends State<_CategoryMenuChip> {
  final MenuController _controller = MenuController();
  bool _isMenuOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = <MaintenanceCategory?>[null, ...MaintenanceCategory.values];
    String labelOf(MaintenanceCategory? cat) =>
        cat == null ? l10n.catAll : cat.localizedLabel(l10n);

    return PopScope(
      canPop: !_isMenuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isMenuOpen) {
          _controller.close();
        }
      },
      child: MenuAnchor(
        controller: _controller,
        onOpen: () {
          if (mounted) {
            setState(() => _isMenuOpen = true);
          }
        },
        onClose: () {
          if (mounted) {
            setState(() => _isMenuOpen = false);
          }
        },
        menuChildren: [
          for (final cat in options)
            MenuItemButton(
              key: ValueKey<String>('category_option_${cat?.name ?? 'all'}'),
              leadingIcon: cat == widget.selectedCategory
                  ? const Icon(Icons.check_rounded, size: 18)
                  : const SizedBox(width: 18),
              onPressed: () => widget.onSelected(cat),
              child: Text(labelOf(cat)),
            ),
        ],
        builder: (context, controller, _) => FilterChip(
          key: const ValueKey<String>('category_filter_menu'),
          avatar: const Icon(Icons.category_outlined, size: 16),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.selectedCategory == null
                    ? l10n.filterCategoryLabel
                    : labelOf(widget.selectedCategory),
              ),
              const Icon(Icons.arrow_drop_down_rounded, size: 20),
            ],
          ),
          selected: widget.selectedCategory != null,
          showCheckmark: false,
          onSelected: (_) =>
              controller.isOpen ? controller.close() : controller.open(),
        ),
      ),
    );
  }
}

class _CompletionFeedbackCard extends StatefulWidget {
  const _CompletionFeedbackCard({
    required this.toast,
    required this.onAddNote,
    required this.onUndo,
    required this.onDismiss,
  });

  final RecentCompletionToast toast;
  final VoidCallback onAddNote;
  final VoidCallback onUndo;
  final VoidCallback onDismiss;

  @override
  State<_CompletionFeedbackCard> createState() =>
      _CompletionFeedbackCardState();
}

class _CompletionFeedbackCardState extends State<_CompletionFeedbackCard> {
  static const Duration _autoDismissDuration = Duration(seconds: 6);
  Timer? _autoDismissTimer;

  @override
  void initState() {
    super.initState();
    _scheduleDismiss();
  }

  @override
  void didUpdateWidget(covariant _CompletionFeedbackCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.toast.log.id != widget.toast.log.id) {
      _scheduleDismiss();
    }
  }

  void _scheduleDismiss() {
    _autoDismissTimer?.cancel();
    _autoDismissTimer = Timer(_autoDismissDuration, () {
      if (mounted) {
        widget.onDismiss();
      }
    });
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(AppRadius.md),
      color: theme.colorScheme.inverseSurface,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.safeGreen,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Tooltip(
                    message: l10n.resetToastMessage(widget.toast.itemName),
                    child: Text(
                      l10n.resetToastMessage(widget.toast.itemName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: theme.colorScheme.onInverseSurface,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 2,
              runSpacing: 2,
              children: [
                TextButton(
                  onPressed: () {
                    _autoDismissTimer?.cancel();
                    widget.onAddNote();
                  },
                  child: Text(
                    l10n.addNoteShort,
                    style: TextStyle(
                      color: theme.colorScheme.inversePrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    _autoDismissTimer?.cancel();
                    widget.onUndo();
                  },
                  child: Text(
                    l10n.undoAction,
                    style: TextStyle(
                      color: theme.colorScheme.onInverseSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    _autoDismissTimer?.cancel();
                    widget.onDismiss();
                  },
                  iconSize: 18,
                  icon: Icon(
                    Icons.close_rounded,
                    color: theme.colorScheme.onInverseSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardSkeletonView extends StatelessWidget {
  const _DashboardSkeletonView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxColor = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, _) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 140,
                  height: 18,
                  decoration: BoxDecoration(
                    color: boxColor,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: 220,
                  height: 22,
                  decoration: BoxDecoration(
                    color: boxColor,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: double.infinity,
                  height: 8,
                  decoration: BoxDecoration(
                    color: boxColor,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  height: 44,
                  decoration: BoxDecoration(
                    color: boxColor,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

void _noopId(String _) {}
void _noopVoid() {}
DateTime _fixedPreviewClock() => DateTime(2026, 11, 25);

@Preview(
  name: 'Beranda Dashboard - Light',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Beranda Dashboard - Dark',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Beranda Stress Test (320dp + 1.4x Font)',
  group: 'Responsive Audit',
  size: Size(320, 640),
  textScaleFactor: 1.4,
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Beranda Tablet (1024dp)',
  group: 'Responsive Audit',
  size: Size(1024, 768),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Beranda Dashboard - English',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHostEn,
)
Widget dashboardScreenPreview() {
  return ProviderScope(
    overrides: [
      maintenanceRepositoryProvider.overrideWithValue(
        InMemoryMaintenanceRepository(),
      ),
      reminderSchedulerProvider.overrideWithValue(
        const InMemoryReminderScheduler(),
      ),
      clockProvider.overrideWithValue(_fixedPreviewClock),
    ],
    child: const DashboardScreen(
      onOpenDetail: _noopId,
      onOpenAddItem: _noopVoid,
    ),
  );
}
