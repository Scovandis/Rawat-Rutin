import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/app_env.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/settings/domain/entities/backup_summary.dart';
import 'package:rawat/features/settings/domain/services/backup_zip_codec.dart';
import 'package:rawat/features/settings/domain/services/maintenance_report_exporter.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({
    super.key,
    this.onReplayFeatureTour,
  });

  final VoidCallback? onReplayFeatureTour;

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  static const String _developerEmail = 'hwaheedxy354@gmail.com';
  static const String _privacyPolicyBaseUrl =
      'https://scovandis.github.io/Rawat-Rutin-Privacy-policy/';

  BackupSummary? _lastSummary;
  bool _isWorking = false;
  int? _pendingNotifCount;

  @override
  void initState() {
    super.initState();
    _refreshPendingCount();
  }

  Future<void> _refreshPendingCount() async {
    final count = await ref.read(reminderSchedulerProvider).pendingCount();
    if (mounted) {
      setState(() => _pendingNotifCount = count);
    }
  }

  Future<void> _sendTestNotification() async {
    if (_isWorking) {
      return;
    }
    setState(() => _isWorking = true);
    try {
      final l10n = context.l10n;
      final scheduler = ref.read(reminderSchedulerProvider);
      final ok = await scheduler.sendTestNotification();
      final count = await scheduler.pendingCount();
      if (!mounted) {
        return;
      }
      setState(() => _pendingNotifCount = count);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? l10n.notifTestSuccess : l10n.notifTestDenied),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isWorking = false);
      }
    }
  }

  Future<void> _simulateItemAlarm() async {
    if (_isWorking) {
      return;
    }
    setState(() => _isWorking = true);
    try {
      final l10n = context.l10n;
      final itemsRes = await ref.read(maintenanceRepositoryProvider).getAllItems();
      if (!mounted) {
        return;
      }
      final timeItem = switch (itemsRes) {
        Success<List<MaintenanceItem>>(:final data) => data
            .where((e) => e.triggerType == TriggerType.time)
            .firstOrNull,
        _ => null,
      };
      if (timeItem == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.notifSimulateEmpty)),
        );
        return;
      }

      final scheduler = ref.read(reminderSchedulerProvider);
      final ok = await scheduler.scheduleSampleItemReminder(timeItem);
      final count = await scheduler.pendingCount();
      if (!mounted) {
        return;
      }
      setState(() => _pendingNotifCount = count);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? l10n.notifSimulateScheduled(timeItem.name)
                : l10n.notifTestDenied,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isWorking = false);
      }
    }
  }

  Future<void> _exportData() async {
    if (_isWorking) {
      return;
    }
    setState(() => _isWorking = true);
    try {
      final l10n = context.l10n;
      final repo = ref.read(backupRepositoryProvider);
      final now = ref.read(clockProvider)();
      final res = await repo.exportBackupJson(now);

      if (!mounted) {
        return;
      }

      switch (res) {
        case Error<(String, BackupSummary)>(:final failure):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.localizedMessage(l10n))),
          );
        case Success<(String, BackupSummary)>(:final data):
          setState(() {
            _lastSummary = data.$2;
          });
          await Clipboard.setData(ClipboardData(text: data.$1));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.exportSuccessToast)),
            );
          }
      }
    } finally {
      if (mounted) {
        setState(() => _isWorking = false);
      }
    }
  }

  Future<void> _exportToFile({required bool share}) async {
    if (_isWorking) {
      return;
    }
    setState(() => _isWorking = true);
    try {
      final l10n = context.l10n;
      final repo = ref.read(backupRepositoryProvider);
      final now = ref.read(clockProvider)();
      final res = await repo.exportBackupJson(now);
      if (!mounted) {
        return;
      }
      switch (res) {
        case Error<(String, BackupSummary)>(:final failure):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.localizedMessage(l10n))),
          );
        case Success<(String, BackupSummary)>(:final data):
          setState(() {
            _lastSummary = data.$2;
          });
          final bytes = Uint8List.fromList(utf8.encode(data.$1));
          final stamp =
              '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
          final fileName = 'rawatrutin_backup_$stamp.json';
          final transfer = ref.read(fileTransferServiceProvider);
          final ok = share
              ? await transfer.shareFile(
                  fileName: fileName,
                  bytes: bytes,
                  mimeType: 'application/json',
                  subject: 'RawatRutin Backup',
                )
              : await transfer.saveFile(
                  fileName: fileName,
                  bytes: bytes,
                  mimeType: 'application/json',
                  extensions: const <String>['json'],
                );
          if (!mounted) {
            return;
          }
          if (!share) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  ok ? l10n.backupFileSavedToast : l10n.backupFileSaveCancelled,
                ),
              ),
            );
          }
      }
    } finally {
      if (mounted) {
        setState(() => _isWorking = false);
      }
    }
  }

  Future<void> _exportZip({required bool share}) async {
    if (_isWorking) {
      return;
    }
    setState(() => _isWorking = true);
    try {
      final l10n = context.l10n;
      final repo = ref.read(backupRepositoryProvider);
      final media = ref.read(mediaServiceProvider);
      final now = ref.read(clockProvider)();
      final res = await repo.exportBackupJson(now);
      if (!mounted) {
        return;
      }
      switch (res) {
        case Error<(String, BackupSummary)>(:final failure):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.localizedMessage(l10n))),
          );
        case Success<(String, BackupSummary)>(:final data):
          final photos = await media.collectStoredPhotos();
          final zipBytes = await BackupZipCodec.encodeAsync(
            backupJson: data.$1,
            photos: photos,
          );
          if (!mounted) {
            return;
          }
          setState(() => _lastSummary = data.$2);
          final stamp =
              '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
          final fileName = 'rawatrutin_backup_$stamp.zip';
          final transfer = ref.read(fileTransferServiceProvider);
          final ok = share
              ? await transfer.shareFile(
                  fileName: fileName,
                  bytes: zipBytes,
                  mimeType: 'application/zip',
                  subject: 'RawatRutin Archive Backup',
                )
              : await transfer.saveFile(
                  fileName: fileName,
                  bytes: zipBytes,
                  mimeType: 'application/zip',
                  extensions: const <String>['zip'],
                );
          if (!mounted || share) {
            return;
          }
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  ok ? l10n.backupFileSavedToast : l10n.backupFileSaveCancelled,
                ),
              ),
            );
      }
    } finally {
      if (mounted) {
        setState(() => _isWorking = false);
      }
    }
  }

  Future<void> _exportHistoryReport({required bool asPdf}) async {
    if (_isWorking) {
      return;
    }
    setState(() => _isWorking = true);
    try {
      final l10n = context.l10n;
      final maintRepo = ref.read(maintenanceRepositoryProvider);
      final assetRepo = ref.read(assetRepositoryProvider);
      final (itemsRes, logsRes, assetsRes) = await (
        maintRepo.getAllItems(),
        maintRepo.getAllLogs(),
        assetRepo.getAllAssets(),
      ).wait;
      if (!mounted) {
        return;
      }

      final items = switch (itemsRes) {
        Success<List<MaintenanceItem>>(:final data) => data,
        _ => const <MaintenanceItem>[],
      };
      final logs = switch (logsRes) {
        Success<List<MaintenanceLog>>(:final data) => data,
        _ => const <MaintenanceLog>[],
      };
      final assets = switch (assetsRes) {
        Success<List<AssetIdentity>>(:final data) => data,
        _ => const <AssetIdentity>[],
      };

      final now = ref.read(clockProvider)();
      final localeName = l10n.localeName;
      final bytes = asPdf
          ? await MaintenanceReportExporter.buildPdfAsync(
              items: items,
              logs: logs,
              assets: assets,
              generatedAt: now,
              localeName: localeName,
            )
          : await MaintenanceReportExporter.buildCsvAsync(
              items: items,
              logs: logs,
              assets: assets,
              localeName: localeName,
            );
      if (!mounted) {
        return;
      }

      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final ext = asPdf ? 'pdf' : 'csv';
      final mime = asPdf ? 'application/pdf' : 'text/csv';
      final fileName = 'rawatrutin_riwayat_$stamp.$ext';
      final ok = await ref.read(fileTransferServiceProvider).saveFile(
            fileName: fileName,
            bytes: bytes,
            mimeType: mime,
            extensions: <String>[ext],
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              ok ? l10n.backupFileSavedToast : l10n.backupFileSaveCancelled,
            ),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isWorking = false);
      }
    }
  }

  Future<void> _showRestoreDialog() async {
    if (_isWorking) {
      return;
    }
    final selection = await showModalBottomSheet<
        ({
          String json,
          RestoreConflictMode mode,
          Map<String, Uint8List> photos,
        })>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 600),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => const _RestoreBackupSheet(),
    );

    if (selection == null || selection.json.isEmpty || !mounted) {
      return;
    }

    setState(() => _isWorking = true);
    try {
      final l10n = context.l10n;
      final repo = ref.read(backupRepositoryProvider);
      final media = ref.read(mediaServiceProvider);
      final res = await repo.importBackupJson(
        selection.json,
        mode: selection.mode,
      );

      if (!mounted) {
        return;
      }

      switch (res) {
        case Error<BackupSummary>(:final failure):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.localizedMessage(l10n))),
          );
        case Success<BackupSummary>(:final data):
          if (selection.photos.isNotEmpty) {
            await media.restoreStoredPhotos(selection.photos);
          }
          ref.read(dataRevisionProvider.notifier).bump();
          ref.read(backupRestoreRevisionProvider.notifier).bump();
          if (!mounted) {
            return;
          }
          setState(() => _lastSummary = data);
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  l10n.restoreSuccessToast(data.itemCount, data.logCount),
                ),
              ),
            );
      }
    } finally {
      if (mounted) {
        setState(() => _isWorking = false);
      }
    }
  }

  Future<void> _sendFeedback() async {
    if (_isWorking) {
      return;
    }
    final l10n = context.l10n;
    final opened = await ref.read(supportServiceProvider).sendFeedbackEmail(
          address: _developerEmail,
          subjectPrefix: l10n.feedbackEmailSubject,
          prompt: l10n.feedbackEmailPrompt,
          deviceInfoHeader: l10n.feedbackDeviceInfoHeader,
          languageTag: l10n.localeName,
        );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.feedbackNoEmailApp)),
      );
    }
  }

  Future<void> _openPrivacyPolicyWeb() async {
    final l10n = context.l10n;
    final url = '$_privacyPolicyBaseUrl?lang=${l10n.localeName}';
    final opened = await ref.read(supportServiceProvider).openUrl(url);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.privacyOpenBrowserError)),
      );
    }
  }

  Future<void> _showPrivacyPolicyDialog() async {
    final l10n = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.privacyDialogTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.privacySummaryOffline),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.privacySummaryFeedback),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _openPrivacyPolicyWeb();
              },
              child: Text(l10n.privacyReadOnlineButton),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.closeAction),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final selectedLocale = ref.watch(appLocaleProvider);
    final selectedThemeMode = ref.watch(appThemeModeProvider);
    final isCrashReportingEnabled = ref.watch(appCrashReportingProvider);
    final isWindowsDesktop =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

    ref.listen<int>(dataRevisionProvider, (_, _) => _refreshPendingCount());
    ref.listen<Locale?>(appLocaleProvider, (_, _) => _refreshPendingCount());

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.backupTitle),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              // 1. Pengaturan Bahasa Langsung (System / ID / EN)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.translate_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.languageCardTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.languageCardDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            label: Text(l10n.languageSystem),
                            selected: selectedLocale == null,
                            onSelected: (_) => ref
                                .read(appLocaleProvider.notifier)
                                .setLocale(null),
                          ),
                          ChoiceChip(
                            label: Text(l10n.languageIndonesian),
                            selected: selectedLocale?.languageCode == 'id',
                            onSelected: (_) => ref
                                .read(appLocaleProvider.notifier)
                                .setLocale(const Locale('id')),
                          ),
                          ChoiceChip(
                            label: Text(l10n.languageEnglish),
                            selected: selectedLocale?.languageCode == 'en',
                            onSelected: (_) => ref
                                .read(appLocaleProvider.notifier)
                                .setLocale(const Locale('en')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // 2. Pengaturan Tema Tampilan (Ikuti Sistem / Terang / Gelap)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.contrast_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.themeCardTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.themeCardDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            key: const ValueKey<String>('theme_chip_system'),
                            label: Text(l10n.themeSystem),
                            selected: selectedThemeMode == ThemeMode.system,
                            onSelected: (_) => ref
                                .read(appThemeModeProvider.notifier)
                                .setThemeMode(ThemeMode.system),
                          ),
                          ChoiceChip(
                            key: const ValueKey<String>('theme_chip_light'),
                            label: Text(l10n.themeLight),
                            selected: selectedThemeMode == ThemeMode.light,
                            onSelected: (_) => ref
                                .read(appThemeModeProvider.notifier)
                                .setThemeMode(ThemeMode.light),
                          ),
                          ChoiceChip(
                            key: const ValueKey<String>('theme_chip_dark'),
                            label: Text(l10n.themeDark),
                            selected: selectedThemeMode == ThemeMode.dark,
                            onSelected: (_) => ref
                                .read(appThemeModeProvider.notifier)
                                .setThemeMode(ThemeMode.dark),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // 3. Pengingat & Uji Notifikasi
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notifications_active_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.notifCardTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.notifCardDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                      if (_pendingNotifCount != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.notifPendingCount(_pendingNotifCount!),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isWorking ? null : _sendTestNotification,
                          icon: const Icon(
                            Icons.notification_important_outlined,
                          ),
                          label: Text(l10n.notifTestButton),
                        ),
                      ),
                      if (!AppEnv.isProd) ...[
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _isWorking ? null : _simulateItemAlarm,
                            icon: const Icon(Icons.alarm_add_outlined),
                            label: Text(l10n.notifSimulateButton),
                          ),
                        ),
                      ],
                      if (!isWindowsDesktop) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.battery_saver_outlined,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  l10n.notifBatteryHint,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.78),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // 3. Kartu Backup Offline-First
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.offlineCardTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.offlineCardDesc,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const ValueKey<String>('settings_save_zip_button'),
                          onPressed: _isWorking
                              ? null
                              : () => _exportZip(share: false),
                          icon: const Icon(Icons.folder_zip_outlined),
                          label: Text(l10n.saveZipFileButton),
                        ),
                      ),
                      if (!isWindowsDesktop) ...[
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            key: const ValueKey<String>(
                              'settings_share_zip_button',
                            ),
                            onPressed: _isWorking
                                ? null
                                : () => _exportZip(share: true),
                            icon: const Icon(Icons.share_rounded),
                            label: Text(l10n.shareZipFileButton),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.zipPhotosIncludedLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.68,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey<String>('settings_save_json_button'),
                          onPressed: _isWorking
                              ? null
                              : () => _exportToFile(share: false),
                          icon: const Icon(Icons.save_alt_rounded),
                          label: Text(l10n.saveJsonFileButton),
                        ),
                      ),
                      if (!isWindowsDesktop) ...[
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            key: const ValueKey<String>(
                              'settings_share_json_button',
                            ),
                            onPressed: _isWorking
                                ? null
                                : () => _exportToFile(share: true),
                            icon: const Icon(Icons.share_outlined),
                            label: Text(l10n.shareJsonFileButton),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xs),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isWorking ? null : _exportData,
                          icon: const Icon(Icons.copy_rounded),
                          label: Text(l10n.exportJsonButton),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey<String>('settings_restore_button'),
                          onPressed: _isWorking ? null : _showRestoreDialog,
                          icon: const Icon(Icons.upload_file_rounded),
                          label: Text(l10n.importJsonButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.picture_as_pdf_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.reportCardTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.reportCardDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey<String>('settings_export_pdf_button'),
                          onPressed: _isWorking
                              ? null
                              : () => _exportHistoryReport(asPdf: true),
                          icon: const Icon(Icons.picture_as_pdf_rounded),
                          label: Text(l10n.exportPdfButton),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey<String>('settings_export_csv_button'),
                          onPressed: _isWorking
                              ? null
                              : () => _exportHistoryReport(asPdf: false),
                          icon: const Icon(Icons.table_chart_outlined),
                          label: Text(l10n.exportCsvButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // 4. Masukan & Saran + Kebijakan Privasi
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.help_outline_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.supportCardTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.supportCardDesc,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                      if (!isWindowsDesktop) ...[
                        const SizedBox(height: AppSpacing.xs),
                        SwitchListTile.adaptive(
                          key: const ValueKey<String>(
                            'settings_crash_reporting_switch',
                          ),
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            l10n.crashReportingToggleTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            l10n.crashReportingToggleDesc,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.72,
                              ),
                            ),
                          ),
                          value: isCrashReportingEnabled,
                          onChanged: _isWorking
                              ? null
                              : (enabled) => ref
                                  .read(appCrashReportingProvider.notifier)
                                  .setEnabled(enabled),
                        ),
                        if (!AppEnv.isProd && isCrashReportingEnabled) ...[
                          const SizedBox(height: AppSpacing.xs),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              key: const ValueKey<String>(
                                'settings_test_crash_button',
                              ),
                              onPressed: _isWorking
                                  ? null
                                  : () => ref
                                      .read(crashReportingServiceProvider)
                                      .triggerTestCrash(),
                              icon: const Icon(Icons.bug_report_outlined),
                              label: Text(l10n.crashTestButton),
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey<String>('settings_feedback_button'),
                          onPressed: _isWorking ? null : _sendFeedback,
                          icon: const Icon(Icons.feedback_outlined),
                          label: Text(l10n.feedbackButton),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey<String>('settings_privacy_button'),
                          onPressed: _isWorking ? null : _showPrivacyPolicyDialog,
                          icon: const Icon(Icons.privacy_tip_outlined),
                          label: Text(l10n.privacyPolicyButton),
                        ),
                      ),
                      if (widget.onReplayFeatureTour != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            key: const ValueKey<String>(
                              'settings_replay_tour_button',
                            ),
                            onPressed:
                                _isWorking ? null : widget.onReplayFeatureTour,
                            icon: const Icon(Icons.explore_outlined),
                            label: Text(l10n.replayFeatureTourButton),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_lastSummary != null) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: Text(
                      l10n.summaryCounts(
                        _lastSummary!.itemCount,
                        _lastSummary!.logCount,
                      ),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      l10n.lastProcessedLabel(
                        RawatFormatters.shortDate(
                          _lastSummary!.exportedAt,
                          localeName: l10n.localeName,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RestoreBackupSheet extends ConsumerStatefulWidget {
  const _RestoreBackupSheet();

  @override
  ConsumerState<_RestoreBackupSheet> createState() => _RestoreBackupSheetState();
}

class _RestoreBackupSheetState extends ConsumerState<_RestoreBackupSheet> {
  final TextEditingController _controller = TextEditingController();
  RestoreConflictMode _mode = RestoreConflictMode.overwrite;
  Map<String, Uint8List> _pendingPhotos = const <String, Uint8List>{};
  bool _isPickingFile = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    if (_isPickingFile) {
      return;
    }
    setState(() => _isPickingFile = true);
    try {
      final picked = await ref.read(fileTransferServiceProvider).pickFile(
            label: 'RawatRutin Backup (.zip / .json)',
            extensions: const <String>['zip', 'json'],
          );
      if (picked == null || !mounted) {
        return;
      }
      final isZip = picked.name.toLowerCase().endsWith('.zip') ||
          BackupZipCodec.looksLikeZip(picked.bytes);
      if (isZip) {
        try {
          final decoded = await BackupZipCodec.decodeAsync(picked.bytes);
          if (!mounted) {
            return;
          }
          setState(() => _pendingPhotos = decoded.photos);
          _controller.text = decoded.backupJson;
        } on BackupArchiveException catch (e) {
          if (!mounted) {
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.zipDecodeErrorToast(e.message))),
          );
        }
      } else {
        setState(() => _pendingPhotos = const <String, Uint8List>{});
        _controller.text = utf8.decode(picked.bytes, allowMalformed: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingFile = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        bottomInset + AppSpacing.md,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.restoreSheetTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.restoreSheetDesc),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.restoreModeLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            SegmentedButton<RestoreConflictMode>(
              key: const ValueKey<String>('restore_mode_selector'),
              segments: [
                ButtonSegment(
                  value: RestoreConflictMode.overwrite,
                  label: Text(l10n.restoreModeOverwrite),
                ),
                ButtonSegment(
                  value: RestoreConflictMode.merge,
                  label: Text(l10n.restoreModeMerge),
                ),
              ],
              selected: <RestoreConflictMode>{_mode},
              onSelectionChanged: (v) {
                setState(() => _mode = v.first);
              },
            ),
            if (_mode == RestoreConflictMode.merge) ...[
              const SizedBox(height: 6),
              Text(
                l10n.restoreModeMergeHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              key: const ValueKey<String>('restore_pick_file_button'),
              onPressed: _isPickingFile ? null : _pickFile,
              icon: const Icon(Icons.folder_open_rounded),
              label: Text(l10n.pickBackupFileButton),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _controller,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: '{ "app": "RawatRutin", "schema_version": 3 ... }',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              key: const ValueKey<String>('restore_confirm_button'),
              onPressed: () => Navigator.of(context).pop((
                json: _controller.text.trim(),
                mode: _mode,
                photos: _pendingPhotos,
              )),
              icon: const Icon(Icons.restore_rounded),
              label: Text(l10n.restoreNowButton),
            ),
          ],
        ),
      ),
    );
  }
}

DateTime _backupPreviewClock() => DateTime(2026, 11, 25);

@Preview(
  name: 'Backup Offline-First - Light',
  group: 'Screens',
  size: Size(390, 720),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Backup Offline-First - Dark',
  group: 'Screens',
  size: Size(390, 720),
  brightness: Brightness.dark,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Pengaturan & Backup Tablet (1024dp)',
  group: 'Responsive Audit',
  size: Size(1024, 768),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
Widget backupScreenPreview() {
  return ProviderScope(
    overrides: [
      maintenanceRepositoryProvider.overrideWithValue(
        InMemoryMaintenanceRepository(),
      ),
      backupRepositoryProvider.overrideWithValue(InMemoryBackupRepository()),
      reminderSchedulerProvider.overrideWithValue(
        const InMemoryReminderScheduler(),
      ),
      clockProvider.overrideWithValue(_backupPreviewClock),
    ],
    child: const BackupScreen(),
  );
}
