import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/services/media_service.dart';
import 'package:rawat/features/maintenance/domain/services/receipt_parser.dart';

/// Alur terpadu untuk Scan Struk On-Device OCR (Android/iOS) dengan fallback Ekstrak Teks Struk (Desktop/Manual).
Future<ParsedReceiptData?> showReceiptScanFlow(
  BuildContext context,
  WidgetRef ref, {
  ValueChanged<String>? onPhotoSaved,
}) async {
  final l10n = context.l10n;
  final ocrService = ref.read(receiptOcrServiceProvider);
  final mediaService = ref.read(mediaServiceProvider);

  if (ocrService.isOnDeviceOcrSupported) {
    final choice = await showModalBottomSheet<_ScanReceiptSource>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.scanReceiptTitle,
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.scanReceiptDesc,
              style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                    color: Theme.of(ctx).colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.assetTakePhoto),
              onTap: () => Navigator.of(ctx).pop(_ScanReceiptSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.assetPickGallery),
              onTap: () => Navigator.of(ctx).pop(_ScanReceiptSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.text_snippet_outlined),
              title: Text(l10n.scanReceiptPasteOption),
              onTap: () => Navigator.of(ctx).pop(_ScanReceiptSource.pasteText),
            ),
          ],
        ),
      ),
    );

    if (choice == null || !context.mounted) {
      return null;
    }
    if (choice == _ScanReceiptSource.pasteText) {
      return _showManualPasteReceiptDialog(context);
    }

    final relPath = await mediaService.pickAndStorePhoto(
      choice == _ScanReceiptSource.camera
          ? MediaPickSource.camera
          : MediaPickSource.gallery,
    );
    if (relPath == null || !context.mounted) {
      return null;
    }
    onPhotoSaved?.call(relPath);
    final file = await mediaService.resolvePhotoFile(relPath);
    if (file == null || !context.mounted) {
      return null;
    }
    final parsed = await ocrService.scanImagePath(file.path);
    if (parsed == null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.scanReceiptNoTextToast)),
      );
    }
    return parsed;
  }

  return _showManualPasteReceiptDialog(context);
}

enum _ScanReceiptSource { camera, gallery, pasteText }

Future<ParsedReceiptData?> _showManualPasteReceiptDialog(
  BuildContext context,
) async {
  final rawText = await showDialog<String>(
    context: context,
    builder: (_) => const _ManualPasteReceiptDialog(),
  );
  if (rawText == null || rawText.isEmpty) {
    return null;
  }
  return ReceiptParser.parse(rawText);
}

class _ManualPasteReceiptDialog extends StatefulWidget {
  const _ManualPasteReceiptDialog();

  @override
  State<_ManualPasteReceiptDialog> createState() =>
      _ManualPasteReceiptDialogState();
}

class _ManualPasteReceiptDialogState extends State<_ManualPasteReceiptDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.scanReceiptPasteTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.scanReceiptPasteHintDesc,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const ValueKey<String>('receipt_paste_field'),
              controller: _controller,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: l10n.scanReceiptPasteFieldHint,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          key: const ValueKey<String>('receipt_parse_confirm_button'),
          onPressed: () =>
              Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l10n.scanReceiptExtractButton),
        ),
      ],
    );
  }
}
