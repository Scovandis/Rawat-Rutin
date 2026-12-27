import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/l10n/app_localizations.dart';

class HomeWidgetTaskEntry {
  const HomeWidgetTaskEntry({
    required this.id,
    required this.name,
    required this.statusLabel,
    required this.isCritical,
  });

  final String id;
  final String name;
  final String statusLabel;
  final bool isCritical;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'statusLabel': statusLabel,
        'isCritical': isCritical,
      };
}

class HomeWidgetSnapshot {
  const HomeWidgetSnapshot({
    required this.dueTodayCount,
    required this.dueTodayLabel,
    required this.emptyTitle,
    required this.tasks,
  });

  final int dueTodayCount;
  final String dueTodayLabel;
  final String emptyTitle;
  final List<HomeWidgetTaskEntry> tasks;

  String toJsonString() => jsonEncode(<String, dynamic>{
        'dueTodayCount': dueTodayCount,
        'dueTodayLabel': dueTodayLabel,
        'emptyTitle': emptyTitle,
        'tasks': tasks.map((t) => t.toJson()).toList(growable: false),
      });
}

class WidgetSnapshotBuilder {
  const WidgetSnapshotBuilder._();

  static AppLocalizations _resolveL10n(String? languageCode) {
    final code = languageCode?.isNotEmpty == true
        ? languageCode!
        : PlatformDispatcher.instance.locale.languageCode;
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == code,
    );
    return lookupAppLocalizations(Locale(supported ? code : 'id'));
  }

  static HomeWidgetSnapshot build({
    required List<MaintenanceItem> items,
    required DateTime now,
    String? languageCode,
  }) {
    final l10n = _resolveL10n(languageCode);
    final sorted = List<MaintenanceItem>.of(items)
      ..sort((a, b) {
        final aOver = a.isOverdue(now);
        final bOver = b.isOverdue(now);
        if (aOver != bOver) {
          return aOver ? -1 : 1;
        }
        return a.healthRatio(now).compareTo(b.healthRatio(now));
      });

    final dueTodayCount = sorted
        .where((i) => i.isOverdue(now) || i.healthLevel(now) != HealthLevel.safe)
        .length;

    final entries = sorted.take(4).map((item) {
      final level = item.healthLevel(now);
      final rem = item.remainingUnits(now);
      final status = _formatStatus(
        item: item,
        remaining: rem,
        isOverdue: item.isOverdue(now),
        l10n: l10n,
      );
      return HomeWidgetTaskEntry(
        id: item.id,
        name: item.name,
        statusLabel: status,
        isCritical: level == HealthLevel.critical || item.isOverdue(now),
      );
    }).toList(growable: false);

    return HomeWidgetSnapshot(
      dueTodayCount: dueTodayCount,
      dueTodayLabel: l10n.widgetDueTodayLabel,
      emptyTitle: l10n.widgetAllClearLabel,
      tasks: entries,
    );
  }

  static String _formatStatus({
    required MaintenanceItem item,
    required int remaining,
    required bool isOverdue,
    required AppLocalizations l10n,
  }) {
    if (isOverdue) {
      return l10n.widgetTaskOverdue;
    }
    if (remaining <= 0) {
      return l10n.widgetTaskDueToday;
    }
    if (item.triggerType == TriggerType.time) {
      return l10n.widgetTaskDaysLeft(remaining);
    }
    return '$remaining ${item.unitLabel}';
  }
}

abstract interface class WidgetSyncService {
  Future<void> syncSnapshot(HomeWidgetSnapshot snapshot);

  Future<List<String>> consumePendingCompletions();
}

class NoopWidgetSyncService implements WidgetSyncService {
  const NoopWidgetSyncService();

  @override
  Future<void> syncSnapshot(HomeWidgetSnapshot snapshot) async {}

  @override
  Future<List<String>> consumePendingCompletions() async => const <String>[];
}

class MethodChannelWidgetSyncService implements WidgetSyncService {
  const MethodChannelWidgetSyncService();

  static const MethodChannel _channel = MethodChannel('com.rawat.rawat/widget');

  bool get _isSupportedAndroid => !kIsWeb && Platform.isAndroid;

  @override
  Future<void> syncSnapshot(HomeWidgetSnapshot snapshot) async {
    if (!_isSupportedAndroid) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('syncSnapshot', <String, dynamic>{
        'snapshotJson': snapshot.toJsonString(),
      });
    } on MissingPluginException {
      // Aman di platform tanpa host Android widget.
    } on Object catch (e) {
      debugPrint('Widget syncSnapshot failed: $e');
    }
  }

  @override
  Future<List<String>> consumePendingCompletions() async {
    if (!_isSupportedAndroid) {
      return const <String>[];
    }
    try {
      final result = await _channel.invokeListMethod<String>(
        'consumePendingCompletions',
      );
      return result ?? const <String>[];
    } on MissingPluginException {
      return const <String>[];
    } on Object catch (e) {
      debugPrint('Widget consumePendingCompletions failed: $e');
      return const <String>[];
    }
  }
}
