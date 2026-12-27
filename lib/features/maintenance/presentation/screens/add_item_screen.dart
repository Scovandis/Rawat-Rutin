import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/features/maintenance/domain/entities/item_template.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/services/interval_suggestion_engine.dart';
import 'package:rawat/features/maintenance/presentation/providers/asset_providers.dart';
import 'package:rawat/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:rawat/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

class AddItemScreen extends ConsumerStatefulWidget {
  const AddItemScreen({
    required this.onSaved,
    super.key,
    this.existingItem,
    this.onOpenTemplatePacks,
  });

  final MaintenanceItem? existingItem;
  final VoidCallback onSaved;
  final VoidCallback? onOpenTemplatePacks;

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
  String? _selectedAssetId;
  String? _appliedSuggestionId;
  List<IntervalSuggestion> _nameSuggestions = const <IntervalSuggestion>[];
  bool _isSaving = false;
  bool _didInitLocalizedUnit = false;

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
    _selectedAssetId = existing?.assetId;
    _lastCompletedAt = existing?.lastCompletedAt ??
        DateTime(now.year, now.month, now.day);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitLocalizedUnit) {
      _didInitLocalizedUnit = true;
      if (_triggerType == TriggerType.time) {
        _unitCtrl.text = context.l10n.unitDays;
      }
    }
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

  void _applyTemplate(ItemTemplate tpl, AppLocalizations l10n) {
    setState(() {
      _selectedTemplateId = tpl.id;
      _nameCtrl.text = tpl.localizedName(l10n);
      _category = tpl.category;
      _triggerType = tpl.triggerType;
      _intervalCtrl.text = tpl.defaultInterval.toString();
      _unitCtrl.text = tpl.localizedUnit(l10n);
      _techSpecCtrl.text = tpl.localizedTechSpec(l10n);
      _sparePartCtrl.text = tpl.localizedSparePart(l10n) ?? '';
      _nameSuggestions = const <IntervalSuggestion>[];
      _appliedSuggestionId = null;
    });
  }

  void _onNameChanged(String value) {
    if (_isEditing) {
      return;
    }
    final next = IntervalSuggestionEngine.suggest(value);
    if (next != _nameSuggestions) {
      setState(() {
        _nameSuggestions = next;
        _appliedSuggestionId = null;
      });
    }
  }

  void _applySuggestion(IntervalSuggestion suggestion, AppLocalizations l10n) {
    final lang = l10n.localeName;
    setState(() {
      _appliedSuggestionId = suggestion.id;
      _category = suggestion.category;
      _triggerType = suggestion.triggerType;
      _intervalCtrl.text = suggestion.intervalValue.toString();
      _unitCtrl.text =
          suggestion.unitCode == 'hari' ? l10n.unitDays : suggestion.unitCode;
      _techSpecCtrl.text = suggestion.localizedTechSpec(lang);
      final sparePart = suggestion.localizedSparePart(lang);
      if (sparePart != null && sparePart.isNotEmpty) {
        _sparePartCtrl.text = sparePart;
      }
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
    final l10n = context.l10n;
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }
    final interval = int.tryParse(_intervalCtrl.text.trim());
    if (interval == null || interval <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.intervalSnackError)),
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
      // Simpan kunci satuan kanonik 'hari' untuk time-based agar terjemahan tetap dinamis.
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
      snoozedUntil: widget.existingItem?.snoozedUntil,
      assetId: _selectedAssetId,
    );

    final err =
        await ref.read(dashboardNotifierProvider.notifier).saveItem(item);

    if (!mounted) {
      return;
    }
    setState(() => _isSaving = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.localizedMessage(context.l10n))),
      );
      return;
    }
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editItemTitle : l10n.addItemTitle),
      ),
      bottomNavigationBar: SafeArea(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                MediaQuery.viewInsetsOf(context).bottom + AppSpacing.sm,
              ),
              child: SizedBox(
                width: double.infinity,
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
                    _isEditing ? l10n.saveChangesButton : l10n.startTrackingButton,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
            // 1. Template Siap Pakai (Hanya saat tambah baru)
            if (!_isEditing) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.templatesHeading,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.onOpenTemplatePacks != null) ...[
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton.icon(
                  key: const ValueKey<String>('add_from_template_button'),
                  onPressed: widget.onOpenTemplatePacks,
                  icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
                  label: Text(l10n.addFromTemplateButton),
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final tpl in ItemTemplateCatalog.popular)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: ChoiceChip(
                          label: Text(tpl.localizedName(l10n)),
                          selected: _selectedTemplateId == tpl.id,
                          onSelected: (_) => _applyTemplate(tpl, l10n),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // 2. Tiga Kolom Wajib Inti
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.requiredInfoHeading,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Kolom 1: Nama Barang
                    TextFormField(
                      key: const ValueKey<String>('add_item_name_field'),
                      controller: _nameCtrl,
                      onChanged: _onNameChanged,
                      decoration: InputDecoration(
                        labelText: l10n.fieldItemNameLabel,
                        hintText: l10n.fieldItemNameHint,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.fieldItemNameError
                          : null,
                    ),
                    if (!_isEditing && _nameSuggestions.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.intervalSuggestionHeading,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final sug in _nameSuggestions)
                            ChoiceChip(
                              key: ValueKey<String>('suggestion_${sug.id}'),
                              avatar: const Icon(
                                Icons.auto_fix_high_rounded,
                                size: 16,
                              ),
                              label: Text(
                                sug.localizedTitle(l10n.localeName),
                              ),
                              selected: _appliedSuggestionId == sug.id,
                              onSelected: (_) => _applySuggestion(sug, l10n),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),

                    // Kolom 2: Jenis Pemicu & Siklus Perawatan
                    Text(
                      l10n.fieldTriggerLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildAdaptiveTriggerSelector(context, l10n),
                    const SizedBox(height: AppSpacing.sm),
                    _buildAdaptivePairFields(
                      context: context,
                      first: TextFormField(
                        controller: _intervalCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.fieldIntervalLabel,
                          hintText: '90',
                        ),
                        validator: (v) {
                          final parsed = int.tryParse(v?.trim() ?? '');
                          if (parsed == null || parsed <= 0) {
                            return l10n.fieldIntervalError;
                          }
                          return null;
                        },
                      ),
                      second: TextFormField(
                        controller: _unitCtrl,
                        enabled: _triggerType == TriggerType.usage,
                        decoration: InputDecoration(
                          labelText: l10n.fieldUnitLabel,
                          hintText: l10n.fieldUnitHint,
                        ),
                      ),
                      firstFlex: 2,
                      secondFlex: 1,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Kolom 3: Terakhir Dirawat Kapan
                    Text(
                      l10n.fieldLastServicedLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    OutlinedButton.icon(
                      onPressed: _pickLastCompletedDate,
                      icon: const Icon(Icons.event_available_outlined),
                      label: Text(
                        l10n.datePrefixLabel(
                          RawatFormatters.shortDate(
                            _lastCompletedAt,
                            localeName: l10n.localeName,
                          ),
                        ),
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
                            labelText: l10n.fieldLastMeterLabel,
                            suffixText: _unitCtrl.text,
                          ),
                        ),
                        second: TextFormField(
                          controller: _currentMeterCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.fieldCurrentMeterLabel,
                            suffixText: _unitCtrl.text,
                          ),
                          validator: (v) {
                            final curr = int.tryParse(v?.trim() ?? '') ?? 0;
                            final last =
                                int.tryParse(_lastMeterCtrl.text.trim()) ?? 0;
                            if (curr < last) {
                              return l10n.fieldCurrentMeterMinError(last);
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
                      l10n.optionalSectionHeading,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<MaintenanceCategory>(
                      initialValue: _category,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.fieldCategoryLabel,
                      ),
                      items: [
                        for (final cat in MaintenanceCategory.values)
                          DropdownMenuItem<MaintenanceCategory>(
                            value: cat,
                            child: Text(cat.localizedLabel(l10n)),
                          ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _category = val);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildAdaptiveScopeSelector(context, l10n),
                    if (_scope == MaintenanceScope.household) ...[
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _assigneeCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.fieldAssigneeLabel,
                          hintText: l10n.fieldAssigneeHint,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _sparePartCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.fieldSparePartLabel,
                        hintText: l10n.fieldSparePartHint,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _techSpecCtrl,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: l10n.fieldTechSpecLabel,
                        hintText: l10n.fieldTechSpecHint,
                      ),
                    ),
                    Consumer(
                      builder: (context, ref, _) {
                        final assets = ref.watch(assetsListProvider).value;
                        if (assets == null || assets.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        final currentExists = assets.any(
                          (a) => a.id == _selectedAssetId,
                        );
                        final safeValue =
                            currentExists ? _selectedAssetId : null;
                        return Column(
                          children: [
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<String?>(
                              initialValue: safeValue,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: l10n.assetLinkedFieldLabel,
                              ),
                              items: [
                                DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text(l10n.assetLinkedNone),
                                ),
                                for (final a in assets)
                                  DropdownMenuItem<String?>(
                                    value: a.id,
                                    child: Text(a.name),
                                  ),
                              ],
                              onChanged: (val) {
                                setState(() => _selectedAssetId = val);
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectTriggerType(TriggerType next, AppLocalizations l10n) {
    setState(() {
      _triggerType = next;
      if (next == TriggerType.time) {
        _unitCtrl.text = l10n.unitDays;
      } else if (_unitCtrl.text == 'hari' || _unitCtrl.text == l10n.unitDays) {
        _unitCtrl.text = 'km';
      }
    });
  }

  Widget _buildAdaptiveTriggerSelector(
    BuildContext context,
    AppLocalizations l10n,
  ) {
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
                label: Text(l10n.triggerTimeShort),
                selected: _triggerType == TriggerType.time,
                onSelected: (_) => _selectTriggerType(TriggerType.time, l10n),
              ),
              ChoiceChip(
                avatar: const Icon(Icons.speed_rounded, size: 16),
                label: Text(l10n.triggerUsageShort),
                selected: _triggerType == TriggerType.usage,
                onSelected: (_) => _selectTriggerType(TriggerType.usage, l10n),
              ),
            ],
          );
        }

        return SegmentedButton<TriggerType>(
          segments: [
            ButtonSegment<TriggerType>(
              value: TriggerType.time,
              icon: const Icon(Icons.calendar_today_outlined, size: 16),
              label: Text(
                l10n.triggerTimeShort,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ButtonSegment<TriggerType>(
              value: TriggerType.usage,
              icon: const Icon(Icons.speed_rounded, size: 16),
              label: Text(
                l10n.triggerUsageShort,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          selected: <TriggerType>{_triggerType},
          onSelectionChanged: (selection) {
            final next = selection.firstOrNull;
            if (next != null) {
              _selectTriggerType(next, l10n);
            }
          },
        );
      },
    );
  }

  Widget _buildAdaptiveScopeSelector(
    BuildContext context,
    AppLocalizations l10n,
  ) {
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
                label: Text(l10n.scopePersonal),
                selected: _scope == MaintenanceScope.personal,
                onSelected: (_) =>
                    setState(() => _scope = MaintenanceScope.personal),
              ),
              ChoiceChip(
                avatar: const Icon(Icons.home_outlined, size: 16),
                label: Text(l10n.scopeHouseholdFull),
                selected: _scope == MaintenanceScope.household,
                onSelected: (_) =>
                    setState(() => _scope = MaintenanceScope.household),
              ),
            ],
          );
        }

        return SegmentedButton<MaintenanceScope>(
          segments: [
            ButtonSegment<MaintenanceScope>(
              value: MaintenanceScope.personal,
              icon: const Icon(Icons.person_outline_rounded, size: 16),
              label: Text(l10n.scopePersonal),
            ),
            ButtonSegment<MaintenanceScope>(
              value: MaintenanceScope.household,
              icon: const Icon(Icons.home_outlined, size: 16),
              label: Text(l10n.scopeHouseholdFull),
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
@Preview(
  name: 'Tambah Barang Tablet (1024dp)',
  group: 'Responsive Audit',
  size: Size(1024, 768),
  brightness: Brightness.light,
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
