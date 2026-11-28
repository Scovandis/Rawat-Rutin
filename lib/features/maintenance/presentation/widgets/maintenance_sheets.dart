import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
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
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null) {
      setState(() => _errorText = 'Masukkan angka yang valid.');
      return;
    }
    if (parsed < widget.item.lastCompletedMeter) {
      setState(
        () => _errorText =
            'Minimal ${RawatFormatters.number(widget.item.lastCompletedMeter)} ${widget.item.unitLabel} (angka servis terakhir).',
      );
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final theme = Theme.of(context);
    final step = widget.item.intervalValue >= 1000 ? 100 : 25;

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
              'Perbarui Angka ${widget.item.unitLabel.toUpperCase()}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.item.name} • Target servis: ${RawatFormatters.number(widget.item.targetMeter)} ${widget.item.unitLabel}',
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
                labelText: 'Angka saat ini (${widget.item.unitLabel})',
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
              label: const Text('Simpan Angka Terkini'),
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
              'Catatan Teknis Perawatan',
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
              decoration: const InputDecoration(
                hintText:
                    'Contoh: Oli Shell 10W-40, Teknisi AC Pak Budi (WA 0812...), biaya Rp 85.000',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(_controller.text.trim()),
              icon: const Icon(Icons.check_rounded),
              label: const Text('Simpan Catatan'),
            ),
          ],
        ),
      ),
    );
  }
}
