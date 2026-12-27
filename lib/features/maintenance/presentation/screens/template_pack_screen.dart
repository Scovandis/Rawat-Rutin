import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/widgets/empty_state_view.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/template_pack.dart';
import 'package:rawat/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:uuid/uuid.dart';

class TemplatePackScreen extends ConsumerStatefulWidget {
  const TemplatePackScreen({
    required this.onSaved,
    super.key,
  });

  final VoidCallback onSaved;

  @override
  ConsumerState<TemplatePackScreen> createState() => _TemplatePackScreenState();
}

class _TemplatePackScreenState extends ConsumerState<TemplatePackScreen> {
  MaintenanceCategory? _selectedCategory;
  TemplatePack? _selectedPack;
  final Map<String, bool> _checkedTasks = <String, bool>{};
  final Map<String, DateTime> _startDates = <String, DateTime>{};
  late final TextEditingController _assetNameCtrl;
  MaintenanceScope _scope = MaintenanceScope.personal;
  bool _createAsset = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _assetNameCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _assetNameCtrl.dispose();
    super.dispose();
  }

  void _selectPack(TemplatePack pack, String localeName) {
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    setState(() {
      _selectedPack = pack;
      _assetNameCtrl.text = pack.localizedTitle(localeName);
      _checkedTasks.clear();
      _startDates.clear();
      for (final task in pack.tasks) {
        _checkedTasks[task.id] = true;
        _startDates[task.id] = today;
      }
    });
  }

  Future<void> _pickTaskStartDate(TemplateTaskPreset task) async {
    final now = ref.read(clockProvider)();
    final initial = _startDates[task.id] ??
        DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _startDates[task.id] = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _saveSelected() async {
    final pack = _selectedPack;
    if (pack == null || _isSaving) {
      return;
    }
    final l10n = context.l10n;
    final chosenTasks = pack.tasks
        .where((t) => _checkedTasks[t.id] ?? false)
        .toList(growable: false);
    if (chosenTasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.templatePickAtLeastOne)),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      const uuid = Uuid();
      final now = ref.read(clockProvider)();
      final today = DateTime(now.year, now.month, now.day);
      final assetName = _assetNameCtrl.text.trim().isEmpty
          ? pack.localizedTitle(l10n.localeName)
          : _assetNameCtrl.text.trim();

      AssetIdentity? linkedAsset;
      if (_createAsset) {
        linkedAsset = AssetIdentity(
          id: uuid.v4(),
          name: assetName,
          category: pack.category,
        );
      }

      final items = chosenTasks.map((task) {
        final taskName = task.localizedName(l10n.localeName);
        final itemName = _createAsset && chosenTasks.length > 1
            ? '$assetName — $taskName'
            : taskName;
        return MaintenanceItem(
          id: uuid.v4(),
          name: itemName,
          category: pack.category,
          scope: _scope,
          triggerType: task.triggerType,
          intervalValue: task.intervalValue,
          unitLabel: task.triggerType == TriggerType.time
              ? 'hari'
              : task.unitLabel,
          lastCompletedAt: _startDates[task.id] ?? today,
          techSpecNote: task.localizedTechSpec(l10n.localeName),
          sparePartName: task.localizedSparePart(l10n.localeName),
          assetId: linkedAsset?.id,
        );
      }).toList(growable: false);

      final err = await ref
          .read(dashboardNotifierProvider.notifier)
          .saveItemBatch(items, linkedAsset: linkedAsset);
      if (!mounted) {
        return;
      }
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err.localizedMessage(l10n))),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.templateSavedToast(items.length))),
      );
      widget.onSaved();
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final packsAsync = ref.watch(templatePacksProvider);
    final selectedCount = _selectedPack == null
        ? 0
        : _selectedPack!.tasks
            .where((t) => _checkedTasks[t.id] ?? false)
            .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.templatePacksTitle),
      ),
      bottomNavigationBar: _selectedPack == null
          ? null
          : SafeArea(
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const ValueKey<String>('template_save_batch_button'),
                        onPressed: _isSaving ? null : _saveSelected,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.check_rounded),
                        label: Text(
                          l10n.templateSaveSelectedButton(selectedCount),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
      body: packsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => EmptyStateView(
          icon: Icons.error_outline_rounded,
          title: l10n.loadErrorTitle,
          description: localizedErrorMessage(err, l10n),
          actionLabel: l10n.reloadAction,
          onAction: () => ref.invalidate(templatePacksProvider),
        ),
        data: (packs) {
          final visiblePacks = _selectedCategory == null
              ? packs
              : packs
                  .where((p) => p.category == _selectedCategory)
                  .toList(growable: false);

          return CustomScrollView(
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
                          Text(
                            l10n.templatePacksSubtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.72),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              ChoiceChip(
                                label: Text(l10n.templateAllCategories),
                                selected: _selectedCategory == null,
                                onSelected: (_) {
                                  setState(() => _selectedCategory = null);
                                },
                              ),
                              for (final cat in MaintenanceCategory.values)
                                if (packs.any((p) => p.category == cat))
                                  ChoiceChip(
                                    key: ValueKey<String>(
                                      'tpl_cat_${cat.name}',
                                    ),
                                    label: Text(cat.localizedLabel(l10n)),
                                    selected: _selectedCategory == cat,
                                    onSelected: (_) {
                                      setState(() {
                                        _selectedCategory = cat;
                                      });
                                    },
                                  ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          for (final pack in visiblePacks) ...[
                            Card(
                              color: _selectedPack?.id == pack.id
                                  ? theme.colorScheme.primaryContainer
                                      .withValues(alpha: 0.35)
                                  : null,
                              child: InkWell(
                                key: ValueKey<String>('pack_card_${pack.id}'),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.lg),
                                onTap: () => _selectPack(pack, l10n.localeName),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              pack.localizedTitle(
                                                l10n.localeName,
                                              ),
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          Chip(
                                            label: Text(
                                              l10n.templateTaskCountChip(
                                                pack.tasks.length,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        pack.localizedSubtitle(l10n.localeName),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                          if (_selectedPack != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    TextField(
                                      controller: _assetNameCtrl,
                                      decoration: InputDecoration(
                                        labelText: l10n.templateAssetNameLabel,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    SegmentedButton<MaintenanceScope>(
                                      segments: [
                                        ButtonSegment(
                                          value: MaintenanceScope.personal,
                                          label: Text(l10n.scopePersonal),
                                        ),
                                        ButtonSegment(
                                          value: MaintenanceScope.household,
                                          label: Text(l10n.scopeHousehold),
                                        ),
                                      ],
                                      selected: <MaintenanceScope>{_scope},
                                      onSelectionChanged: (v) {
                                        setState(() => _scope = v.first);
                                      },
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    SwitchListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title:
                                          Text(l10n.templateCreateAssetToggle),
                                      value: _createAsset,
                                      onChanged: (v) {
                                        setState(() => _createAsset = v);
                                      },
                                    ),
                                    const Divider(),
                                    for (final task in _selectedPack!.tasks)
                                      _ChecklistTaskRow(
                                        task: task,
                                        checked: _checkedTasks[task.id] ?? true,
                                        startDate: _startDates[task.id] ??
                                            ref.read(clockProvider)(),
                                        onChanged: (v) {
                                          setState(() {
                                            _checkedTasks[task.id] = v ?? false;
                                          });
                                        },
                                        onPickDate: () =>
                                            _pickTaskStartDate(task),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ChecklistTaskRow extends StatelessWidget {
  const _ChecklistTaskRow({
    required this.task,
    required this.checked,
    required this.startDate,
    required this.onChanged,
    required this.onPickDate,
  });

  final TemplateTaskPreset task;
  final bool checked;
  final DateTime startDate;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final unit = task.triggerType == TriggerType.time
        ? l10n.unitDays
        : (task.unitLabel.toLowerCase() == 'liter'
            ? l10n.unitLiters
            : task.unitLabel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: checked,
          onChanged: onChanged,
          title: Text(
            task.localizedName(l10n.localeName),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            '${l10n.intervalEvery(RawatFormatters.number(task.intervalValue, localeName: l10n.localeName), unit)}'
            '${task.localizedTechSpec(l10n.localeName).isNotEmpty ? ' • ${task.localizedTechSpec(l10n.localeName)}' : ''}',
          ),
        ),
        if (checked)
          Padding(
            padding: const EdgeInsets.only(left: 40, bottom: AppSpacing.xs),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: onPickDate,
                icon: const Icon(Icons.event_outlined, size: 16),
                label: Text(
                  '${l10n.templateStartDatePrefix} ${RawatFormatters.shortDate(startDate, localeName: l10n.localeName)}',
                ),
              ),
            ),
          ),
      ],
    );
  }
}
