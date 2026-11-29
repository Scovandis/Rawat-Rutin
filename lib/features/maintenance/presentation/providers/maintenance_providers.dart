import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';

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
    this.recentCompletion,
    this.actionFailure,
    this.busyItemIds = const <String>{},
  });

  final List<MaintenanceItem> visibleItems;
  final List<MaintenanceItem> allItems;
  final MaintenanceScope selectedScope;
  final MaintenanceCategory? selectedCategory;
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

  int get shoppingAlertCount =>
      allItems.where((i) => i.needsSparePartPurchase(referenceDate)).length;

  DashboardState copyWith({
    List<MaintenanceItem>? visibleItems,
    List<MaintenanceItem>? allItems,
    MaintenanceScope? selectedScope,
    MaintenanceCategory? selectedCategory,
    bool clearCategory = false,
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
        referenceDate,
        recentCompletion,
        actionFailure,
        busyItemIds,
      ];
}

class DashboardNotifier extends AsyncNotifier<DashboardState> {
  MaintenanceScope _scope = MaintenanceScope.personal;
  MaintenanceCategory? _category;
  final Set<String> _inFlightItemIds = <String>{};

  @override
  Future<DashboardState> build() async {
    ref.watch(backupRestoreRevisionProvider);
    return _loadDashboard();
  }

  Future<DashboardState> _loadDashboard({
    RecentCompletionToast? toast,
    Failure? actionFailure,
  }) async {
    final now = ref.read(clockProvider)();
    final repo = ref.read(maintenanceRepositoryProvider);
    final useCase = ref.read(getSortedDashboardItemsProvider);

    final allResult = await repo.getAllItems();
    final sortedResult = await useCase(
      now: now,
      scopeFilter: _scope,
      categoryFilter: _category,
    );

    return switch ((allResult, sortedResult)) {
      (Error<List<MaintenanceItem>>(:final failure), _) =>
        throw FailureException(failure),
      (_, Error<List<MaintenanceItem>>(:final failure)) =>
        throw FailureException(failure),
      (
        Success<List<MaintenanceItem>>(data: final allItems),
        Success<List<MaintenanceItem>>(data: final visible),
      ) =>
        DashboardState(
          visibleItems: visible,
          allItems: allItems,
          selectedScope: _scope,
          selectedCategory: _category,
          referenceDate: now,
          recentCompletion: toast,
          actionFailure: actionFailure,
        ),
    };
  }

  Future<void> setScope(MaintenanceScope scope) async {
    if (_scope == scope) {
      return;
    }
    _scope = scope;
    state = AsyncData(await _loadDashboard());
  }

  Future<void> setCategory(MaintenanceCategory? category) async {
    _category = category;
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
  }) async {
    final repo = ref.read(maintenanceRepositoryProvider);
    final result = await repo.updateLogNote(logId: logId, note: note.trim());
    if (result.isError) {
      return false;
    }
    state = AsyncData(await _loadDashboard());
    return true;
  }

  Future<Failure?> updateMeter({
    required MaintenanceItem item,
    required int newMeter,
  }) async {
    final useCase = ref.read(updateUsageMeterProvider);
    final result = await useCase(item: item, newMeterReading: newMeter);
    return switch (result) {
      Error<MaintenanceItem>(:final failure) => failure,
      Success<MaintenanceItem>() => () async {
        ref.read(dataRevisionProvider.notifier).bump();
        state = AsyncData(await _loadDashboard());
        return null;
      }(),
    };
  }

  Future<Failure?> saveItem(MaintenanceItem item) async {
    final useCase = ref.read(saveMaintenanceItemProvider);
    final result = await useCase(item);
    return switch (result) {
      Error<MaintenanceItem>(:final failure) => failure,
      Success<MaintenanceItem>(:final data) => () async {
        _scope = data.scope;
        ref.read(dataRevisionProvider.notifier).bump();
        state = AsyncData(await _loadDashboard());
        return null;
      }(),
    };
  }

  Future<Failure?> deleteItem(String itemId) async {
    final repo = ref.read(maintenanceRepositoryProvider);
    final scheduler = ref.read(reminderSchedulerProvider);
    await scheduler.cancelForItem(itemId);
    final result = await repo.deleteItem(itemId);
    return switch (result) {
      Error<void>(:final failure) => failure,
      Success<void>() => () async {
        state = AsyncData(await _loadDashboard());
        return null;
      }(),
    };
  }

  Future<Failure?> snoozeItem({
    required MaintenanceItem item,
    required int days,
  }) async {
    final now = ref.read(clockProvider)();
    final useCase = ref.read(snoozeMaintenanceReminderProvider);
    final result = await useCase(item: item, now: now, snoozeDays: days);
    return switch (result) {
      Error<MaintenanceItem>(:final failure) => failure,
      Success<MaintenanceItem>() => () async {
        ref.read(dataRevisionProvider.notifier).bump();
        state = AsyncData(await _loadDashboard());
        return null;
      }(),
    };
  }
}

final dashboardNotifierProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardState>(
      DashboardNotifier.new,
    );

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
