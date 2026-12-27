import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';

Future<int?> showUpdateMeterSheet(
  BuildContext context, {
  required MaintenanceItem item,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (ctx) => _UpdateMeterSheetBody(item: item),
  );
}

class _UpdateMeterSheetBody extends StatefulWidget {
  const _UpdateMeterSheetBody({required this.item});

  final MaintenanceItem item;

  @override
  State<_UpdateMeterSheetBody> createState() => _UpdateMeterSheetBodyState();
}

class _UpdateMeterSheetBodyState extends State<_UpdateMeterSheetBody> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.item.currentMeter.toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addIncrement(int delta) {
    final current = int.tryParse(_controller.text.trim()) ??
        widget.item.currentMeter;
    final next = current + delta;
    setState(() {
      _controller.text = next.toString();
      _errorText = null;
    });
  }

  void _submit() {
    final l10n = context.l10n;
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null) {
      setState(() => _errorText = l10n.invalidNumberError);
      return;
    }
    if (parsed < widget.item.lastCompletedMeter) {
      setState(
        () => _errorText = l10n.minMeterError(
          RawatFormatters.number(
            widget.item.lastCompletedMeter,
            localeName: l10n.localeName,
          ),
          widget.item.unitLabel,
        ),
      );
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final theme = Theme.of(context);
    final step = widget.item.intervalValue >= 1000 ? 100 : 25;
    final formattedTarget = RawatFormatters.number(
      widget.item.targetMeter,
      localeName: l10n.localeName,
    );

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
              l10n.updateMeterTitle(widget.item.unitLabel.toUpperCase()),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.updateMeterSubtitle(
                widget.item.name,
                formattedTarget,
                widget.item.unitLabel,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.currentReadingLabel(widget.item.unitLabel),
                suffixText: widget.item.unitLabel,
                errorText: _errorText,
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                ActionChip(
                  label: Text('+$step ${widget.item.unitLabel}'),
                  onPressed: () => _addIncrement(step),
                ),
                ActionChip(
                  label: Text('+${step * 2} ${widget.item.unitLabel}'),
                  onPressed: () => _addIncrement(step * 2),
                ),
                ActionChip(
                  label: Text('+${step * 5} ${widget.item.unitLabel}'),
                  onPressed: () => _addIncrement(step * 5),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.save_outlined),
              label: Text(l10n.saveCurrentReading),
            ),
          ],
        ),
      ),
    );
  }
}

Future<String?> showLogNoteSheet(
  BuildContext context, {
  required String itemName,
  String initialNote = '',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (ctx) => _LogNoteSheetBody(
      itemName: itemName,
      initialNote: initialNote,
    ),
  );
}

class _LogNoteSheetBody extends StatefulWidget {
  const _LogNoteSheetBody({
    required this.itemName,
    required this.initialNote,
  });

  final String itemName;
  final String initialNote;

  @override
  State<_LogNoteSheetBody> createState() => _LogNoteSheetBodyState();
}

class _LogNoteSheetBodyState extends State<_LogNoteSheetBody> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final theme = Theme.of(context);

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
              l10n.techNoteTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.itemName,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              maxLines: 3,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.techNoteHint,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(_controller.text.trim()),
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.saveNoteButton),
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(
  name: 'Sheet Update Meter - Light',
  group: 'Sheets',
  size: Size(390, 460),
  brightness: Brightness.light,
  wrapper: rawatPreviewHost,
)
@Preview(
  name: 'Sheet Update Meter - Dark',
  group: 'Sheets',
  size: Size(390, 460),
  brightness: Brightness.dark,
  wrapper: rawatPreviewHost,
)
@Preview(
  name: 'Sheet Update Meter Stress Test (320dp + 1.4x)',
  group: 'Responsive Audit',
  size: Size(320, 460),
  textScaleFactor: 1.4,
  brightness: Brightness.light,
  wrapper: rawatPreviewHost,
)
Widget updateMeterSheetPreview() {
  return Align(
    alignment: Alignment.bottomCenter,
    child: Material(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      clipBehavior: Clip.antiAlias,
      child: _UpdateMeterSheetBody(
        item: MaintenanceItem(
          id: 'preview_motor',
          name: 'Ganti Oli Motor',
          category: MaintenanceCategory.vehicle,
          scope: MaintenanceScope.personal,
          triggerType: TriggerType.usage,
          intervalValue: 2000,
          unitLabel: 'km',
          lastCompletedAt: DateTime(2026, 11, 1),
          lastCompletedMeter: 12000,
          currentMeter: 13650,
        ),
      ),
    ),
  );
}

@Preview(
  name: 'Sheet Catatan Servis - Light',
  group: 'Sheets',
  size: Size(390, 420),
  brightness: Brightness.light,
  wrapper: rawatPreviewHost,
)
@Preview(
  name: 'Sheet Catatan Servis - Dark',
  group: 'Sheets',
  size: Size(390, 420),
  brightness: Brightness.dark,
  wrapper: rawatPreviewHost,
)
@Preview(
  name: 'Sheet Catatan Servis Stress Test (320dp + 1.4x)',
  group: 'Responsive Audit',
  size: Size(320, 420),
  textScaleFactor: 1.4,
  brightness: Brightness.light,
  wrapper: rawatPreviewHost,
)
Widget logNoteSheetPreview() {
  return const Align(
    alignment: Alignment.bottomCenter,
    child: Material(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      clipBehavior: Clip.antiAlias,
      child: _LogNoteSheetBody(
        itemName: 'Cuci AC Ruang Tamu',
        initialNote: 'Cek tekanan freon & bersihkan filter',
      ),
    ),
  );
}
