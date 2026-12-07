import 'dart:async';

import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/theme/app_colors.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/core/widgets/empty_state_view.dart';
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
  });

  final ValueChanged<String> onOpenDetail;
  final VoidCallback onOpenAddItem;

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
    final note = await showLogNoteSheet(
      context,
      itemName: recent.itemName,
      initialNote: recent.log.note,
    );
    if (note == null) {
      return;
    }
    await ref
        .read(dashboardNotifierProvider.notifier)
        .saveLogNote(logId: recent.log.id, note: note);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final asyncDashboard = ref.watch(dashboardNotifierProvider);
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

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: onOpenAddItem,
        tooltip: l10n.addItemTooltip,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        child: const Icon(Icons.add_rounded, size: 28),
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
            final isShortLandscape = MediaQuery.sizeOf(context).height < 480;
            final emptyState = state.visibleItems.isEmpty
                ? state.selectedStatus != null
                    ? EmptyStateView(
                        icon: Icons.filter_alt_off_outlined,
                        title: l10n.emptyFilterTitle,
                        description: l10n.emptyFilterDesc,
                        actionLabel: l10n.clearFilterAction,
                        onAction: () => ref
                            .read(dashboardNotifierProvider.notifier)
                            .setStatus(null),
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

            return Stack(
              children: [
                if (isShortLandscape)
                  CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(child: header),
                      SliverToBoxAdapter(child: categoryBar),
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
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Header Brand + Segmented Pribadi | Rumah
                      header,

                      // 2. Filter Kategori Horizontal
                      categoryBar,
                      const Divider(),

                      // 3. Daftar Kartu Perawatan Urut Urgensi
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 760),
                            child: emptyState ??
                                ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.md,
                                    AppSpacing.md,
                                    AppSpacing.md,
                                    104,
                                  ),
                                  itemCount: state.visibleItems.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: AppSpacing.sm),
                                  itemBuilder: (_, index) => buildCard(index),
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
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.referenceDate,
    required this.urgentCount,
    required this.selectedScope,
    required this.onScopeChanged,
  });

  final DateTime referenceDate;
  final int urgentCount;
  final MaintenanceScope selectedScope;
  final ValueChanged<MaintenanceScope> onScopeChanged;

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
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          Row(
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
                              fontSize: 10.5,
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
          ),
          _ScopeSegmentedToggle(
            selectedScope: selectedScope,
            onChanged: onScopeChanged,
          ),
        ],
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
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.only(right: AppSpacing.xs),
              color: theme.colorScheme.outline.withValues(alpha: 0.6),
            ),
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: ChoiceChip(
                label: Text(l10n.catAll),
                selected: selectedCategory == null,
                onSelected: (_) => onSelected(null),
              ),
            ),
            for (final cat in MaintenanceCategory.values)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: ChoiceChip(
                  label: Text(cat.localizedLabel(l10n)),
                  selected: selectedCategory == cat,
                  onSelected: (_) =>
                      onSelected(selectedCategory == cat ? null : cat),
                ),
              ),
          ],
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
