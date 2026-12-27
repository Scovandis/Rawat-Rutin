import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/maintenance/domain/repositories/maintenance_repository.dart';

/// Kontrak pengingat lintas-platform di level domain (bebas ketergantungan plugin UI/OS).
abstract interface class MaintenanceReminderScheduler {
  void setPreferredLanguageCode(String? languageCode);
  Future<void> scheduleForItem(MaintenanceItem item);
  Future<void> cancelForItem(String itemId);
  Future<void> scheduleWarrantyForAsset(AssetIdentity asset);
  Future<void> cancelWarrantyForAsset(String assetId);
  Future<void> reconcileAll(
    List<MaintenanceItem> items, {
    List<AssetIdentity> assets = const <AssetIdentity>[],
  });
  Future<bool> sendTestNotification();
  Future<bool> scheduleSampleItemReminder(
    MaintenanceItem item, {
    Duration delay = const Duration(seconds: 5),
  });
  Future<int> pendingCount();
}

class GetSortedDashboardItems {
  const GetSortedDashboardItems(this._repository);

  final MaintenanceRepository _repository;

  Future<Result<List<MaintenanceItem>>> call({
    required DateTime now,
    MaintenanceScope? scopeFilter,
    MaintenanceCategory? categoryFilter,
    HealthLevel? statusFilter,
  }) async {
    final result = await _repository.getAllItems();
    return switch (result) {
      Error<List<MaintenanceItem>>(:final failure) => Error(failure),
      Success<List<MaintenanceItem>>(:final data) => Success(
          filterAndSort(
            items: data,
            now: now,
            scopeFilter: scopeFilter,
            categoryFilter: categoryFilter,
            statusFilter: statusFilter,
          ),
        ),
    };
  }

  /// Menyaring & mengurutkan daftar yang sudah dimuat, tanpa query DB tambahan.
  List<MaintenanceItem> filterAndSort({
    required List<MaintenanceItem> items,
    required DateTime now,
    MaintenanceScope? scopeFilter,
    MaintenanceCategory? categoryFilter,
    HealthLevel? statusFilter,
    String searchQuery = '',
  }) {
    final query = searchQuery.trim().toLowerCase();
    final filtered = items.where((item) {
      if (query.isNotEmpty &&
          !item.name.toLowerCase().contains(query) &&
          !(item.sparePartName?.toLowerCase().contains(query) ?? false)) {
        return false;
      }
      final matchScope = scopeFilter == null || item.scope == scopeFilter;
      final matchCat =
          categoryFilter == null || item.category == categoryFilter;
      final matchStatus =
          statusFilter == null || item.healthLevel(now) == statusFilter;
      return matchScope && matchCat && matchStatus;
    }).toList();

    // Urutkan paling mendesak di atas (overdue dahulu, lalu healthRatio terendah).
    filtered.sort((a, b) {
      final aOverdue = a.isOverdue(now);
      final bOverdue = b.isOverdue(now);
      if (aOverdue != bOverdue) {
        return aOverdue ? -1 : 1;
      }
      final ratioCompare = a.healthRatio(now).compareTo(b.healthRatio(now));
      if (ratioCompare != 0) {
        return ratioCompare;
      }
      return a.remainingUnits(now).compareTo(b.remainingUnits(now));
    });

    return filtered;
  }
}

class CompleteMaintenanceToday {
  const CompleteMaintenanceToday(
    this._repository,
    this._reminderScheduler,
  );

  final MaintenanceRepository _repository;
  final MaintenanceReminderScheduler _reminderScheduler;

  Future<Result<(MaintenanceItem, MaintenanceLog)>> call({
    required String itemId,
    required DateTime completedAt,
    int? meterReading,
    String note = '',
    int? costAmount,
  }) async {
    final result = await _repository.completeToday(
      itemId: itemId,
      completedAt: completedAt,
      meterReading: meterReading,
      note: note.trim(),
      costAmount: costAmount,
    );

    if (result case Success<(MaintenanceItem, MaintenanceLog)>(:final data)) {
      await _reminderScheduler.scheduleForItem(data.$1);
    }
    return result;
  }
}

class UndoMaintenanceCompletion {
  const UndoMaintenanceCompletion(
    this._repository,
    this._reminderScheduler,
  );

  final MaintenanceRepository _repository;
  final MaintenanceReminderScheduler _reminderScheduler;

  Future<Result<MaintenanceItem>> call(MaintenanceLog log) async {
    final result = await _repository.undoCompletion(log);
    if (result case Success<MaintenanceItem>(:final data)) {
      await _reminderScheduler.scheduleForItem(data);
    }
    return result;
  }
}

class UpdateUsageMeter {
  const UpdateUsageMeter(this._repository);

  final MaintenanceRepository _repository;

  Future<Result<MaintenanceItem>> call({
    required MaintenanceItem item,
    required int newMeterReading,
  }) async {
    if (newMeterReading < item.lastCompletedMeter) {
      return Error(
        ValidationFailure(
          'Angka meter tidak boleh lebih kecil dari servis terakhir (${item.lastCompletedMeter} ${item.unitLabel}).',
          code: FailureCode.validMeterBelowLast,
          params: <String, String>{
            'min': '${item.lastCompletedMeter}',
            'unit': item.unitLabel,
          },
        ),
      );
    }
    return _repository.updateCurrentMeter(
      itemId: item.id,
      currentMeter: newMeterReading,
    );
  }
}

class SaveMaintenanceItem {
  const SaveMaintenanceItem(
    this._repository,
    this._reminderScheduler,
  );

  final MaintenanceRepository _repository;
  final MaintenanceReminderScheduler _reminderScheduler;

  Future<Result<MaintenanceItem>> call(MaintenanceItem item) async {
    final trimmedName = item.name.trim();
    if (trimmedName.isEmpty) {
      return const Error(
        ValidationFailure(
          'Nama barang wajib diisi.',
          code: FailureCode.validNameRequired,
        ),
      );
    }
    if (item.intervalValue <= 0) {
      return const Error(
        ValidationFailure(
          'Siklus perawatan harus lebih dari 0.',
          code: FailureCode.validIntervalPositive,
        ),
      );
    }
    if (item.triggerType == TriggerType.usage &&
        item.currentMeter < item.lastCompletedMeter) {
      return const Error(
        ValidationFailure(
          'Angka meter saat ini tidak boleh kurang dari angka saat terakhir dirawat.',
          code: FailureCode.validCurrentMeterBelowLast,
        ),
      );
    }

    final normalized = item.copyWith(
      name: trimmedName,
      unitLabel: item.unitLabel.trim().isEmpty ? 'hari' : item.unitLabel.trim(),
      techSpecNote: item.techSpecNote.trim(),
    );

    final result = await _repository.saveItem(normalized);
    if (result case Success<MaintenanceItem>(:final data)) {
      await _reminderScheduler.scheduleForItem(data);
    }
    return result;
  }
}

class SaveMaintenanceBatch {
  const SaveMaintenanceBatch(
    this._repository,
    this._reminderScheduler,
  );

  final MaintenanceRepository _repository;
  final MaintenanceReminderScheduler _reminderScheduler;

  Future<Result<List<MaintenanceItem>>> call(
    List<MaintenanceItem> items,
  ) async {
    if (items.isEmpty) {
      return const Error(
        ValidationFailure(
          'Pilih minimal 1 tugas perawatan untuk disimpan.',
          code: FailureCode.validNameRequired,
        ),
      );
    }
    final normalizedList = <MaintenanceItem>[];
    for (final item in items) {
      final trimmedName = item.name.trim();
      if (trimmedName.isEmpty) {
        return const Error(
          ValidationFailure(
            'Nama barang wajib diisi.',
            code: FailureCode.validNameRequired,
          ),
        );
      }
      if (item.intervalValue <= 0) {
        return const Error(
          ValidationFailure(
            'Siklus perawatan harus lebih dari 0.',
            code: FailureCode.validIntervalPositive,
          ),
        );
      }
      normalizedList.add(
        item.copyWith(
          name: trimmedName,
          unitLabel:
              item.unitLabel.trim().isEmpty ? 'hari' : item.unitLabel.trim(),
          techSpecNote: item.techSpecNote.trim(),
        ),
      );
    }

    final result = await _repository.saveMultipleItems(normalizedList);
    if (result case Success<List<MaintenanceItem>>(:final data)) {
      for (final saved in data) {
        await _reminderScheduler.scheduleForItem(saved);
      }
    }
    return result;
  }
}

class SnoozeMaintenanceReminder {
  const SnoozeMaintenanceReminder(
    this._repository,
    this._reminderScheduler,
  );

  final MaintenanceRepository _repository;
  final MaintenanceReminderScheduler _reminderScheduler;

  Future<Result<MaintenanceItem>> call({
    required MaintenanceItem item,
    required DateTime now,
    required int snoozeDays,
  }) async {
    if (snoozeDays < 1 || snoozeDays > 7) {
      return const Error(
        ValidationFailure(
          'Durasi tunda harus antara 1 sampai 7 hari.',
          code: FailureCode.validSnoozeRange,
        ),
      );
    }
    final base = item.effectiveDueDate.isAfter(now) ? item.effectiveDueDate : now;
    final targetDate = DateTime(base.year, base.month, base.day)
        .add(Duration(days: snoozeDays));

    final result = await _repository.snoozeItem(
      itemId: item.id,
      snoozedUntil: targetDate,
    );
    if (result case Success<MaintenanceItem>(:final data)) {
      await _reminderScheduler.scheduleForItem(data);
    }
    return result;
  }
}
