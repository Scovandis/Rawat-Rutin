import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/features/maintenance/domain/entities/item_template.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:uuid/uuid.dart';

class AddItemScreen extends ConsumerStatefulWidget {
  const AddItemScreen({
    required this.onSaved,
    super.key,
    this.existingItem,
  });

  final MaintenanceItem? existingItem;
  final VoidCallback onSaved;

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _intervalCtrl;
  late final TextEditingController _unitCtrl;
  late final TextEditingController _lastMeterCtrl;
  late final TextEditingController _currentMeterCtrl;
  late final TextEditingController _assigneeCtrl;
  late final TextEditingController _techSpecCtrl;
  late final TextEditingController _sparePartCtrl;

  late TriggerType _triggerType;
  late MaintenanceCategory _category;
  late MaintenanceScope _scope;
  late DateTime _lastCompletedAt;
  String? _selectedTemplateId;
  bool _isSaving = false;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingItem;
    final now = ref.read(clockProvider)();

    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _intervalCtrl = TextEditingController(
      text: existing != null ? existing.intervalValue.toString() : '90',
    );
    _unitCtrl = TextEditingController(text: existing?.unitLabel ?? 'hari');
    _lastMeterCtrl = TextEditingController(
      text: existing != null ? existing.lastCompletedMeter.toString() : '0',
    );
    _currentMeterCtrl = TextEditingController(
      text: existing != null ? existing.currentMeter.toString() : '0',
    );
    _assigneeCtrl = TextEditingController(text: existing?.assigneeName ?? '');
    _techSpecCtrl = TextEditingController(text: existing?.techSpecNote ?? '');
    _sparePartCtrl = TextEditingController(text: existing?.sparePartName ?? '');

    _triggerType = existing?.triggerType ?? TriggerType.time;
    _category = existing?.category ?? MaintenanceCategory.homeElectronics;
    _scope = existing?.scope ?? MaintenanceScope.personal;
    _lastCompletedAt = existing?.lastCompletedAt ??
        DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _intervalCtrl.dispose();
    _unitCtrl.dispose();
    _lastMeterCtrl.dispose();
    _currentMeterCtrl.dispose();
    _assigneeCtrl.dispose();
    _techSpecCtrl.dispose();
    _sparePartCtrl.dispose();
    super.dispose();
  }

  void _applyTemplate(ItemTemplate tpl) {
    setState(() {
      _selectedTemplateId = tpl.id;
      _nameCtrl.text = tpl.name;
      _category = tpl.category;
      _triggerType = tpl.triggerType;
      _intervalCtrl.text = tpl.defaultInterval.toString();
      _unitCtrl.text = tpl.unitLabel;
      _techSpecCtrl.text = tpl.defaultTechSpec;
      _sparePartCtrl.text = tpl.defaultSparePart ?? '';
    });
  }

  Future<void> _pickLastCompletedDate() async {
    final now = ref.read(clockProvider)();
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastCompletedAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) {
      setState(() => _lastCompletedAt = picked);
    }
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }
    final interval = int.tryParse(_intervalCtrl.text.trim());
    if (interval == null || interval <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Interval siklus harus berupa angka > 0.')),
      );
      return;
    }
    setState(() => _isSaving = true);

    final lastMeter = _triggerType == TriggerType.usage
        ? (int.tryParse(_lastMeterCtrl.text.trim()) ?? 0)
        : 0;
    final currentMeter = _triggerType == TriggerType.usage
        ? (int.tryParse(_currentMeterCtrl.text.trim()) ?? lastMeter)
        : 0;

    final item = MaintenanceItem(
      id: widget.existingItem?.id ?? const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      category: _category,
      scope: _scope,
      assigneeName: _scope == MaintenanceScope.household &&
              _assigneeCtrl.text.trim().isNotEmpty
          ? _assigneeCtrl.text.trim()
          : null,
      triggerType: _triggerType,
      intervalValue: interval,
      unitLabel: _triggerType == TriggerType.time
          ? 'hari'
          : (_unitCtrl.text.trim().isEmpty ? 'km' : _unitCtrl.text.trim()),
      lastCompletedAt: _lastCompletedAt,
      lastCompletedMeter: lastMeter,
      currentMeter: currentMeter,
      techSpecNote: _techSpecCtrl.text.trim(),
      sparePartName: _sparePartCtrl.text.trim().isEmpty
          ? null
          : _sparePartCtrl.text.trim(),
    );

    final err =
        await ref.read(dashboardNotifierProvider.notifier).saveItem(item);

    if (!mounted) {
      return;
    }
    setState(() => _isSaving = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Barang' : 'Tambah Barang'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            MediaQuery.viewInsetsOf(context).bottom + AppSpacing.sm,
          ),
          child: FilledButton.icon(
            onPressed: _isSaving ? null : _submit,
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(
              _isEditing ? 'Simpan Perubahan' : 'Mulai Pantau Perawatan',
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // 1. Template Siap Pakai (Hanya saat tambah baru)
            if (!_isEditing) ...[
              Text(
                'Template Siap Pakai (1-Ketuk Isi Otomatis)',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final tpl in ItemTemplateCatalog.popular)
                    ChoiceChip(
                      label: Text(tpl.name),
                      selected: _selectedTemplateId == tpl.id,
                      onSelected: (_) => _applyTemplate(tpl),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // 2. Tiga Kolom Wajib Inti
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Informasi Wajib (3 Langkah)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Kolom 1: Nama Barang
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: '1. Nama Barang / Perawatan',
                        hintText: 'Misal: Cuci AC Kamar Utama',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama barang wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Kolom 2: Jenis Pemicu & Siklus Perawatan
                    Text(
                      '2. Pemicu & Siklus Perawatan',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildAdaptiveTriggerSelector(context),
                    const SizedBox(height: AppSpacing.sm),
                    _buildAdaptivePairFields(
                      context: context,
                      first: TextFormField(
                        controller: _intervalCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Setiap (Interval)',
                          hintText: '90',
                        ),
                        validator: (v) {
                          final parsed = int.tryParse(v?.trim() ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Harus > 0';
                          }
                          return null;
                        },
                      ),
                      second: TextFormField(
                        controller: _unitCtrl,
                        enabled: _triggerType == TriggerType.usage,
                        decoration: const InputDecoration(
                          labelText: 'Satuan',
                          hintText: 'km / liter',
                        ),
                      ),
                      firstFlex: 2,
                      secondFlex: 1,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Kolom 3: Terakhir Dirawat Kapan
                    Text(
                      '3. Terakhir Dirawat Kapan?',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    OutlinedButton.icon(
                      onPressed: _pickLastCompletedDate,
                      icon: const Icon(Icons.event_available_outlined),
                      label: Text(
                        'Tanggal: ${RawatFormatters.shortDate(_lastCompletedAt)}',
                      ),
                    ),
                    if (_triggerType == TriggerType.usage) ...[
                      const SizedBox(height: AppSpacing.sm),
                      _buildAdaptivePairFields(
                        context: context,
                        first: TextFormField(
                          controller: _lastMeterCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Angka Servis Lalu',
                            suffixText: _unitCtrl.text,
                          ),
                        ),
                        second: TextFormField(
                          controller: _currentMeterCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Angka Sekarang',
                            suffixText: _unitCtrl.text,
                          ),
                          validator: (v) {
                            final curr = int.tryParse(v?.trim() ?? '') ?? 0;
                            final last =
                                int.tryParse(_lastMeterCtrl.text.trim()) ?? 0;
                            if (curr < last) {
                              return 'Min $last';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 3. Pengaturan Kategori, Rumah, & Catatan Spesifikasi (Opsional)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Kategori, Rumah & Spesifikasi (Opsional)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<MaintenanceCategory>(
                      initialValue: _category,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Kategori / Ruangan',
                      ),
                      items: [
                        for (final cat in MaintenanceCategory.values)
                          DropdownMenuItem<MaintenanceCategory>(
                            value: cat,
                            child: Text(cat.label),
                          ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _category = val);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildAdaptiveScopeSelector(context),
                    if (_scope == MaintenanceScope.household) ...[
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _assigneeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'PIC Anggota Keluarga',
                          hintText: 'Misal: Andri / Istri',
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _sparePartCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Sparepart / Bahan yang Perlu Dibeli',
                        hintText:
                            'Otomatis masuk tab Belanja saat mendekati servis',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _techSpecCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Spesifikasi / Kontak Teknisi',
                        hintText:
                            'Contoh: Ukuran filter 10 inch, Tipe oli 10W-40, WA Teknisi',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  void _selectTriggerType(TriggerType next) {
    setState(() {
      _triggerType = next;
      if (next == TriggerType.time) {
        _unitCtrl.text = 'hari';
      } else if (_unitCtrl.text == 'hari') {
        _unitCtrl.text = 'km';
      }
    });
  }

  Widget _buildAdaptiveTriggerSelector(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final scaled = textScaler.scale(14) / 14;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 310 || scaled >= 1.35) {
          return Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                label: const Text('Waktu (Hari)'),
                selected: _triggerType == TriggerType.time,
                onSelected: (_) => _selectTriggerType(TriggerType.time),
              ),
              ChoiceChip(
                avatar: const Icon(Icons.speed_rounded, size: 16),
                label: const Text('Angka (Km/Liter)'),
                selected: _triggerType == TriggerType.usage,
                onSelected: (_) => _selectTriggerType(TriggerType.usage),
              ),
            ],
          );
        }

        return SegmentedButton<TriggerType>(
          segments: const [
            ButtonSegment<TriggerType>(
              value: TriggerType.time,
              icon: Icon(Icons.calendar_today_outlined, size: 16),
              label: Text('Waktu (Hari)'),
            ),
            ButtonSegment<TriggerType>(
              value: TriggerType.usage,
              icon: Icon(Icons.speed_rounded, size: 16),
              label: Text('Angka (Km/Liter)'),
            ),
          ],
          selected: <TriggerType>{_triggerType},
          onSelectionChanged: (selection) {
            final next = selection.firstOrNull;
            if (next != null) {
              _selectTriggerType(next);
            }
          },
        );
      },
    );
  }

  Widget _buildAdaptiveScopeSelector(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final scaled = textScaler.scale(14) / 14;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 310 || scaled >= 1.35) {
          return Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                avatar: const Icon(Icons.person_outline_rounded, size: 16),
                label: const Text('Pribadi'),
                selected: _scope == MaintenanceScope.personal,
                onSelected: (_) =>
                    setState(() => _scope = MaintenanceScope.personal),
              ),
              ChoiceChip(
                avatar: const Icon(Icons.home_outlined, size: 16),
                label: const Text('Berbagi Rumah'),
                selected: _scope == MaintenanceScope.household,
                onSelected: (_) =>
                    setState(() => _scope = MaintenanceScope.household),
              ),
            ],
          );
        }

        return SegmentedButton<MaintenanceScope>(
          segments: const [
            ButtonSegment<MaintenanceScope>(
              value: MaintenanceScope.personal,
              icon: Icon(Icons.person_outline_rounded, size: 16),
              label: Text('Pribadi'),
            ),
            ButtonSegment<MaintenanceScope>(
              value: MaintenanceScope.household,
              icon: Icon(Icons.home_outlined, size: 16),
              label: Text('Berbagi Rumah'),
            ),
          ],
          selected: <MaintenanceScope>{_scope},
          onSelectionChanged: (s) {
            final next = s.firstOrNull;
            if (next != null) {
              setState(() => _scope = next);
            }
          },
        );
      },
    );
  }

  Widget _buildAdaptivePairFields({
    required BuildContext context,
    required Widget first,
    required Widget second,
    int firstFlex = 1,
    int secondFlex = 1,
  }) {
    final textScaler = MediaQuery.textScalerOf(context);
    final scaled = textScaler.scale(14) / 14;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 300 || scaled >= 1.35) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: AppSpacing.sm),
              second,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: firstFlex, child: first),
            const SizedBox(width: AppSpacing.xs),
            Expanded(flex: secondFlex, child: second),
          ],
        );
      },
    );
  }
}

void _noopSaved() {}
DateTime _addPreviewClock() => DateTime(2026, 11, 25);

@Preview(
  name: 'Tambah Barang + Template - Light',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Tambah Barang + Template - Dark',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
  wrapper: rawatScreenPreviewHost,
)
Widget addItemScreenPreview() {
  return ProviderScope(
    overrides: [
      maintenanceRepositoryProvider.overrideWithValue(
        InMemoryMaintenanceRepository(),
      ),
      reminderSchedulerProvider.overrideWithValue(
        const InMemoryReminderScheduler(),
      ),
      clockProvider.overrideWithValue(_addPreviewClock),
    ],
    child: const AddItemScreen(onSaved: _noopSaved),
  );
}
