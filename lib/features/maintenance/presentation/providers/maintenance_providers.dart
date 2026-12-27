import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/services/widget_sync_service.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/maintenance/domain/entities/template_pack.dart';

class RecentCompletionToast extends Equatable {
  const RecentCompletionToast({
    required this.itemName,
    required this.log,
  });

  final String itemName;
  final MaintenanceLog log;

  @override
  List<Object?> get props => [itemName, log];
}

class DashboardState extends Equatable {
  const DashboardState({
    required this.visibleItems,
    required this.allItems,
    required this.selectedScope,
    required this.referenceDate,
    this.selectedCategory,
    this.selectedStatus,
    this.searchQuery = '',
    this.isSearchOpen = false,
    this.recentCompletion,
    this.actionFailure,
    this.busyItemIds = const <String>{},
  });

  final List<MaintenanceItem> visibleItems;
  final List<MaintenanceItem> allItems;
  final MaintenanceScope selectedScope;
  final MaintenanceCategory? selectedCategory;
  final HealthLevel? selectedStatus;
  final String searchQuery;
  final bool isSearchOpen;

  bool get hasActiveFilter => selectedStatus != null || searchQuery.isNotEmpty;
  final DateTime referenceDate;
  final RecentCompletionToast? recentCompletion;
  final Failure? actionFailure;
  final Set<String> busyItemIds;

  int get urgentCountInScope => allItems
      .where(
        (i) =>
            i.scope == selectedScope &&
            i.healthLevel(referenceDate) != HealthLevel.safe,
      )
      .length;

  /// Jumlah barang per status pada scope & kategori aktif (abaikan filter status).
  Map<HealthLevel, int> get statusCounts {
    final counts = <HealthLevel, int>{
      for (final level in HealthLevel.values) level: 0,
    };
    for (final item in allItems) {
      if (item.scope != selectedScope) {
        continue;
      }
      if (selectedCategory != null && item.category != selectedCategory) {
        continue;
      }
      final level = item.healthLevel(referenceDate);
      counts[level] = counts[level]! + 1;
    }
    return counts;
  }

  int get shoppingAlertCount =>
      allItems.where((i) => i.needsSparePartPurchase(referenceDate)).length;

  DashboardState copyWith({
    List<MaintenanceItem>? visibleItems,
    List<MaintenanceItem>? allItems,
    MaintenanceScope? selectedScope,
    MaintenanceCategory? selectedCategory,
    bool clearCategory = false,
    HealthLevel? selectedStatus,
    bool clearStatus = false,
    String? searchQuery,
    bool? isSearchOpen,
    DateTime? referenceDate,
    RecentCompletionToast? recentCompletion,
    bool clearRecentCompletion = false,
    Failure? actionFailure,
    bool clearError = false,
    Set<String>? busyItemIds,
  }) {
    return DashboardState(
      visibleItems: visibleItems ?? this.visibleItems,
      allItems: allItems ?? this.allItems,
      selectedScope: selectedScope ?? this.selectedScope,
      selectedCategory: clearCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      selectedStatus: clearStatus
          ? null
          : (selectedStatus ?? this.selectedStatus),
      searchQuery: searchQuery ?? this.searchQuery,
      isSearchOpen: isSearchOpen ?? this.isSearchOpen,
      referenceDate: referenceDate ?? this.referenceDate,
      recentCompletion: clearRecentCompletion
          ? null
          : (recentCompletion ?? this.recentCompletion),
      actionFailure: clearError
          ? null
          : (actionFailure ?? this.actionFailure),
      busyItemIds: busyItemIds ?? this.busyItemIds,
    );
  }

  @override
  List<Object?> get props => [
        visibleItems,
        allItems,
        selectedScope,
        selectedCategory,
        selectedStatus,
        searchQuery,
        isSearchOpen,
        referenceDate,
        recentCompletion,
        actionFailure,
        busyItemIds,
      ];
}

class DashboardNotifier extends AsyncNotifier<DashboardState> {
  MaintenanceScope _scope = MaintenanceScope.personal;
  MaintenanceCategory? _category;
  HealthLevel? _status;
  String _query = '';
  bool _searchOpen = false;
  final Set<String> _inFlightItemIds = <String>{};

  @override
  Future<DashboardState> build() async {
    ref.watch(backupRestoreRevisionProvider);
    await _restoreFilters();
    return _loadDashboard();
  }

  static const String _scopePrefKey = 'dashboard_scope';
  static const String _categoryPrefKey = 'dashboard_category';
  static const String _statusPrefKey = 'dashboard_status';

  /// Memulihkan pilihan filter terakhir (scope, kategori, status) dari app_settings.
  Future<void> _restoreFilters() async {
    final settings = ref.read(settingsRepositoryProvider);
    final scopeName = await settings.getValue(_scopePrefKey);
    final categoryName = await settings.getValue(_categoryPrefKey);
    final statusName = await settings.getValue(_statusPrefKey);
    _scope = MaintenanceScope.values.asNameMap()[scopeName] ?? _scope;
    _category = MaintenanceCategory.values.asNameMap()[categoryName];
    _status = HealthLevel.values.asNameMap()[statusName];
  }

  Future<void> _persistFilters() async {
    final settings = ref.read(settingsRepositoryProvider);
    await settings.saveValue(_scopePrefKey, _scope.name);
    await settings.saveValue(_categoryPrefKey, _category?.name);
    await settings.saveValue(_statusPrefKey, _status?.name);
  }

  Future<DashboardState> _loadDashboard({
    RecentCompletionToast? toast,
    Failure? actionFailure,
  }) async {
    final now = ref.read(clockProvider)();
    final repo = ref.read(maintenanceRepositoryProvider);
    final useCase = ref.read(getSortedDashboardItemsProvider);

    final allResult = await repo.getAllItems();

    switch (allResult) {
      case Error<List<MaintenanceItem>>(:final failure):
        throw FailureException(failure);
      case Success<List<MaintenanceItem>>(data: final allItems):
        final localeCode = ref.read(appLocaleProvider)?.languageCode;
        final snapshot = WidgetSnapshotBuilder.build(
          items: allItems,
          now: now,
          languageCode: localeCode,
        );
        unawaited(ref.read(widgetSyncServiceProvider).syncSnapshot(snapshot));
        return DashboardState(
          visibleItems: useCase.filterAndSort(
            items: allItems,
            now: now,
            scopeFilter: _scope,
            categoryFilter: _category,
            statusFilter: _status,
            searchQuery: _query,
          ),
          allItems: allItems,
          selectedScope: _scope,
          selectedCategory: _category,
          selectedStatus: _status,
          searchQuery: _query,
          isSearchOpen: _searchOpen,
          referenceDate: now,
          recentCompletion: toast,
          actionFailure: actionFailure,
        );
    }
  }

  Future<void> setScope(MaintenanceScope scope) async {
    if (_scope == scope) {
      return;
    }
    _scope = scope;
    await _persistFilters();
    state = AsyncData(await _loadDashboard());
  }

  Future<void> setCategory(MaintenanceCategory? category) async {
    _category = category;
    await _persistFilters();
    state = AsyncData(await _loadDashboard());
  }

  Future<void> setStatus(HealthLevel? status) async {
    _status = status;
    await _persistFilters();
    state = AsyncData(await _loadDashboard());
  }

  /// Pencarian disaring dari data yang sudah dimuat agar tidak query DB tiap ketikan.
  void setSearchQuery(String query) {
    _query = query;
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        searchQuery: query,
        visibleItems: ref.read(getSortedDashboardItemsProvider).filterAndSort(
              items: current.allItems,
              now: current.referenceDate,
              scopeFilter: _scope,
              categoryFilter: _category,
              statusFilter: _status,
              searchQuery: query,
            ),
      ),
    );
  }

  void setSearchOpen({required bool open}) {
    _searchOpen = open;
    if (!open && _query.isNotEmpty) {
      setSearchQuery('');
    }
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.copyWith(isSearchOpen: open));
    }
  }

  Future<void> clearFilters() async {
    _category = null;
    _status = null;
    _query = '';
    await _persistFilters();
    state = AsyncData(await _loadDashboard());
  }

  Future<void> refresh() async {
    state = AsyncData(await _loadDashboard());
  }

  void dismissToast() {
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.copyWith(clearRecentCompletion: true, clearError: true),
      );
    }
  }

  void clearActionError() {
    final current = state.value;
    if (current != null && current.actionFailure != null) {
      state = AsyncData(current.copyWith(clearError: true));
    }
  }

  void _setBusy(String itemId, bool busy) {
    if (busy) {
      _inFlightItemIds.add(itemId);
    } else {
      _inFlightItemIds.remove(itemId);
    }
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.copyWith(busyItemIds: Set<String>.unmodifiable(_inFlightItemIds)),
      );
    }
  }

  Future<MaintenanceLog?> completeItemToday(
    MaintenanceItem item, {
    int? meterReading,
    String note = '',
    int? costAmount,
  }) async {
    if (_inFlightItemIds.contains(item.id)) {
      return null;
    }
    _setBusy(item.id, true);
    try {
      final now = ref.read(clockProvider)();
      final completeUseCase = ref.read(completeMaintenanceTodayProvider);
      final result = await completeUseCase(
        itemId: item.id,
        completedAt: now,
        meterReading: meterReading,
        note: note,
        costAmount: costAmount,
      );

      switch (result) {
        case Error<(MaintenanceItem, MaintenanceLog)>(:final failure):
          final current = state.value;
          if (current != null) {
            state = AsyncData(
              current.copyWith(actionFailure: failure),
            );
          }
          return null;
        case Success<(MaintenanceItem, MaintenanceLog)>(:final data):
          final log = data.$2;
          ref.read(dataRevisionProvider.notifier).bump();
          _inFlightItemIds.remove(item.id);
          state = AsyncData(
            await _loadDashboard(
              toast: RecentCompletionToast(itemName: item.name, log: log),
            ),
          );
          return log;
      }
    } finally {
      if (_inFlightItemIds.contains(item.id)) {
        _setBusy(item.id, false);
      }
    }
  }

  Future<void> undoRecentCompletion(MaintenanceLog log) async {
    if (_inFlightItemIds.contains(log.itemId)) {
      return;
    }
    _setBusy(log.itemId, true);
    try {
      final undoUseCase = ref.read(undoMaintenanceCompletionProvider);
      final result = await undoUseCase(log);
      switch (result) {
        case Error<MaintenanceItem>(:final failure):
          final current = state.value;
          if (current != null) {
            state = AsyncData(
              current.copyWith(actionFailure: failure),
            );
          }
        case Success<MaintenanceItem>():
          ref.read(dataRevisionProvider.notifier).bump();
          _inFlightItemIds.remove(log.itemId);
          state = AsyncData(await _loadDashboard());
      }
    } finally {
      if (_inFlightItemIds.contains(log.itemId)) {
        _setBusy(log.itemId, false);
      }
    }
  }

  Future<bool> saveLogNote({
    required String logId,
    required String note,
    int? costAmount,
    bool clearCost = false,
  }) async {
    final repo = ref.read(maintenanceRepositoryProvider);
    final result = await repo.updateLogNote(
      logId: logId,
      note: note.trim(),
      costAmount: costAmount,
      clearCost: clearCost,
    );
    if (result.isError) {
      return false;
    }
    ref.read(dataRevisionProvider.notifier).bump();
    state = AsyncData(await _loadDashboard());
    return true;
  }

  Future<Failure?> updateMeter({
    required MaintenanceItem item,
    required int newMeter,
  }) async {
    if (_inFlightItemIds.contains(item.id)) {
      return null;
    }
    _setBusy(item.id, true);
    try {
      final useCase = ref.read(updateUsageMeterProvider);
      final result = await useCase(item: item, newMeterReading: newMeter);
      switch (result) {
        case Error<MaintenanceItem>(:final failure):
          return failure;
        case Success<MaintenanceItem>():
          ref.read(dataRevisionProvider.notifier).bump();
          _inFlightItemIds.remove(item.id);
          state = AsyncData(await _loadDashboard());
          return null;
      }
    } finally {
      if (_inFlightItemIds.contains(item.id)) {
        _setBusy(item.id, false);
      }
    }
  }

  Future<Failure?> saveItem(MaintenanceItem item) async {
    final useCase = ref.read(saveMaintenanceItemProvider);
    final result = await useCase(item);
    return switch (result) {
      Error<MaintenanceItem>(:final failure) => failure,
      Success<MaintenanceItem>(:final data) => () async {
        _scope = data.scope;
        await _persistFilters();
        ref.read(dataRevisionProvider.notifier).bump();
        state = AsyncData(await _loadDashboard());
        return null;
      }(),
    };
  }

  Future<Failure?> saveItemBatch(
    List<MaintenanceItem> items, {
    AssetIdentity? linkedAsset,
  }) async {
    if (linkedAsset != null) {
      final assetRes = await ref.read(assetRepositoryProvider).saveAsset(
            linkedAsset,
          );
      if (assetRes case Error<AssetIdentity>(:final failure)) {
        return failure;
      }
    }
    final useCase = ref.read(saveMaintenanceBatchProvider);
    final result = await useCase(items);
    return switch (result) {
      Error<List<MaintenanceItem>>(:final failure) => failure,
      Success<List<MaintenanceItem>>(:final data) => () async {
        _scope = data.first.scope;
        await _persistFilters();
        ref.read(dataRevisionProvider.notifier).bump();
        state = AsyncData(await _loadDashboard());
        return null;
      }(),
    };
  }

  Future<Failure?> deleteItem(String itemId) async {
    if (_inFlightItemIds.contains(itemId)) {
      return null;
    }
    _setBusy(itemId, true);
    try {
      final repo = ref.read(maintenanceRepositoryProvider);
      final scheduler = ref.read(reminderSchedulerProvider);
      final result = await repo.deleteItem(itemId);
      switch (result) {
        case Error<void>(:final failure):
          return failure;
        case Success<void>():
          await scheduler.cancelForItem(itemId);
          ref.read(dataRevisionProvider.notifier).bump();
          _inFlightItemIds.remove(itemId);
          state = AsyncData(await _loadDashboard());
          return null;
      }
    } finally {
      if (_inFlightItemIds.contains(itemId)) {
        _setBusy(itemId, false);
      }
    }
  }

  Future<Failure?> snoozeItem({
    required MaintenanceItem item,
    required int days,
  }) async {
    if (_inFlightItemIds.contains(item.id)) {
      return null;
    }
    _setBusy(item.id, true);
    try {
      final now = ref.read(clockProvider)();
      final useCase = ref.read(snoozeMaintenanceReminderProvider);
      final result = await useCase(item: item, now: now, snoozeDays: days);
      switch (result) {
        case Error<MaintenanceItem>(:final failure):
          return failure;
        case Success<MaintenanceItem>():
          ref.read(dataRevisionProvider.notifier).bump();
          _inFlightItemIds.remove(item.id);
          state = AsyncData(await _loadDashboard());
          return null;
      }
    } finally {
      if (_inFlightItemIds.contains(item.id)) {
        _setBusy(item.id, false);
      }
    }
  }
}

final dashboardNotifierProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardState>(
      DashboardNotifier.new,
    );

final templatePacksProvider = FutureProvider<List<TemplatePack>>((ref) async {
  final result = await ref.read(templatePackRepositoryProvider).loadPacks();
  return switch (result) {
    Success<List<TemplatePack>>(:final data) => data,
    Error<List<TemplatePack>>(:final failure) => throw failure,
  };
});

class ItemDetailBundle extends Equatable {
  const ItemDetailBundle({
    required this.item,
    required this.logs,
    required this.referenceDate,
  });

  final MaintenanceItem item;
  final List<MaintenanceLog> logs;
  final DateTime referenceDate;

  @override
  List<Object?> get props => [item, logs, referenceDate];
}

final itemDetailProvider = FutureProvider.family<ItemDetailBundle, String>((
  ref,
  itemId,
) async {
  // Ikut perbarui otomatis setiap kali dashboard berubah.
  ref.watch(dashboardNotifierProvider);
  final repo = ref.watch(maintenanceRepositoryProvider);
  final now = ref.watch(clockProvider)();

  final itemRes = await repo.getItemById(itemId);
  final logsRes = await repo.getLogsForItem(itemId);

  return switch ((itemRes, logsRes)) {
    (Error<MaintenanceItem>(:final failure), _) =>
      throw FailureException(failure),
    (_, Error<List<MaintenanceLog>>(:final failure)) =>
      throw FailureException(failure),
    (
      Success<MaintenanceItem>(data: final item),
      Success<List<MaintenanceLog>>(data: final logs),
    ) =>
      ItemDetailBundle(item: item, logs: logs, referenceDate: now),
  };
});
