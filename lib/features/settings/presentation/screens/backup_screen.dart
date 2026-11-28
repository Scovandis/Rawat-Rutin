import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/features/settings/domain/entities/backup_summary.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  String? _exportedJson;
  BackupSummary? _lastSummary;
  bool _isWorking = false;

  Future<void> _exportData() async {
    if (_isWorking) {
      return;
    }
    setState(() => _isWorking = true);
    try {
      final repo = ref.read(backupRepositoryProvider);
      final now = ref.read(clockProvider)();
      final res = await repo.exportBackupJson(now);

      if (!mounted) {
        return;
      }

      switch (res) {
        case Error<(String, BackupSummary)>(:final failure):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
        case Success<(String, BackupSummary)>(:final data):
          setState(() {
            _exportedJson = data.$1;
            _lastSummary = data.$2;
          });
          await Clipboard.setData(ClipboardData(text: data.$1));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Cadangan JSON berhasil dibuat & disalin ke Clipboard!',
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

  Future<void> _showRestoreDialog() async {
    if (_isWorking) {
      return;
    }
    final jsonInput = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => const _RestoreBackupSheet(),
    );

    if (jsonInput == null || jsonInput.isEmpty || !mounted) {
      return;
    }

    setState(() => _isWorking = true);
    try {
      final repo = ref.read(backupRepositoryProvider);
      final res = await repo.importBackupJson(jsonInput);

      if (!mounted) {
        return;
      }

      switch (res) {
        case Error<BackupSummary>(:final failure):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
        case Success<BackupSummary>(:final data):
          ref.read(dataRevisionProvider.notifier).bump();
          ref.read(backupRestoreRevisionProvider.notifier).bump();
          setState(() => _lastSummary = data);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Berhasil memulihkan ${data.itemCount} barang & ${data.logCount} riwayat!',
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Penyimpanan Lokal & Backup'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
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
                          '100% Offline-First & Privasi Terjaga',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Seluruh jadwal perawatan dan catatan teknis tersimpan lokal di perangkat Anda sehingga tetap instan dibuka di garasi atau ruang mesin tanpa sinyal internet.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isWorking ? null : _exportData,
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Ekspor & Salin Cadangan JSON'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isWorking ? null : _showRestoreDialog,
                      icon: const Icon(Icons.upload_file_rounded),
                      label: const Text('Impor / Pulihkan dari JSON'),
                    ),
                  ),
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
                  '${_lastSummary!.itemCount} Barang • ${_lastSummary!.logCount} Riwayat Servis',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Terakhir diproses: ${RawatFormatters.shortDate(_lastSummary!.exportedAt)}',
                ),
              ),
            ),
          ],
          if (_exportedJson != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Pratinjau Data JSON (Sudah Tersalin ke Clipboard)',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: SelectableText(
                  _exportedJson!,
                  maxLines: 12,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RestoreBackupSheet extends StatefulWidget {
  const _RestoreBackupSheet();

  @override
  State<_RestoreBackupSheet> createState() => _RestoreBackupSheetState();
}

class _RestoreBackupSheetState extends State<_RestoreBackupSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              'Pulihkan Cadangan JSON',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Tempel (Paste) teks cadangan JSON RawatRutin di bawah ini untuk memulihkan seluruh jadwal & riwayat.',
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              maxLines: 6,
              decoration: const InputDecoration(
                hintText: '{ "app": "RawatRutin", "schema_version": 1 ... }',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(_controller.text.trim()),
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Pulihkan Sekarang'),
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
Widget backupScreenPreview() {
  return ProviderScope(
    overrides: [
      backupRepositoryProvider.overrideWithValue(InMemoryBackupRepository()),
      clockProvider.overrideWithValue(_backupPreviewClock),
    ],
    child: const BackupScreen(),
  );
}
