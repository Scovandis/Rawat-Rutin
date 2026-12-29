import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/services/media_service.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/presentation/providers/asset_providers.dart';
import 'package:rawat/features/maintenance/presentation/widgets/receipt_scan_sheet.dart';
import 'package:uuid/uuid.dart';

class AssetFormScreen extends ConsumerStatefulWidget {
  const AssetFormScreen({
    required this.onSaved,
    super.key,
    this.existingAsset,
  });

  final AssetIdentity? existingAsset;
  final VoidCallback onSaved;

  @override
  ConsumerState<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _SpecControllerPair {
  _SpecControllerPair(String keyText, String valText)
      : keyCtrl = TextEditingController(text: keyText),
        valCtrl = TextEditingController(text: valText);

  final TextEditingController keyCtrl;
  final TextEditingController valCtrl;

  void dispose() {
    keyCtrl.dispose();
    valCtrl.dispose();
  }
}

class _AssetFormScreenState extends ConsumerState<AssetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _vendorCtrl;
  late final TextEditingController _serialCtrl;
  late MaintenanceCategory _category;
  DateTime? _purchaseDate;
  DateTime? _warrantyDate;
  String? _photoPath;
  String? _receiptPhotoPath;
  late final List<_SpecControllerPair> _specRows;
  bool _isSaving = false;

  bool get _isEditing => widget.existingAsset != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingAsset;
    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _brandCtrl = TextEditingController(text: existing?.brandModel ?? '');
    _locationCtrl = TextEditingController(
      text: existing?.storageLocation ?? '',
    );
    _priceCtrl = TextEditingController(
      text: existing?.purchasePrice?.toString() ?? '',
    );
    _vendorCtrl = TextEditingController(text: existing?.vendorName ?? '');
    _serialCtrl = TextEditingController(text: existing?.serialNumber ?? '');
    _category = existing?.category ?? MaintenanceCategory.homeElectronics;
    _purchaseDate = existing?.purchaseDate;
    _warrantyDate = existing?.warrantyExpiresAt;
    _photoPath = existing?.photoPath;
    _receiptPhotoPath = existing?.receiptPhotoPath;
    _specRows = existing != null && existing.customSpecs.isNotEmpty
        ? existing.customSpecs
            .map((e) => _SpecControllerPair(e.label, e.value))
            .toList()
        : <_SpecControllerPair>[];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _locationCtrl.dispose();
    _priceCtrl.dispose();
    _vendorCtrl.dispose();
    _serialCtrl.dispose();
    for (final row in _specRows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate({required bool isWarranty}) async {
    final now = ref.read(clockProvider)();
    final initial =
        (isWarranty ? _warrantyDate : _purchaseDate) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 15, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isWarranty) {
          _warrantyDate = DateTime(picked.year, picked.month, picked.day);
        } else {
          _purchaseDate = DateTime(picked.year, picked.month, picked.day);
        }
      });
    }
  }

  Future<void> _pickPhoto({
    required bool isReceipt,
    required MediaPickSource source,
  }) async {
    final path = await ref.read(mediaServiceProvider).pickAndStorePhoto(source);
    if (path != null && mounted) {
      setState(() {
        if (isReceipt) {
          _receiptPhotoPath = path;
        } else {
          _photoPath = path;
        }
      });
    }
  }

  Future<void> _scanReceipt() async {
    final parsed = await showReceiptScanFlow(
      context,
      ref,
      onPhotoSaved: (relPath) {
        if (mounted) {
          setState(() => _receiptPhotoPath = relPath);
        }
      },
    );
    if (parsed == null || !mounted) {
      return;
    }
    setState(() {
      if (parsed.totalAmount != null) {
        _priceCtrl.text = '${parsed.totalAmount}';
      }
      if (parsed.merchantName != null && _vendorCtrl.text.trim().isEmpty) {
        _vendorCtrl.text = parsed.merchantName!;
      }
      if (parsed.receiptDate != null) {
        _purchaseDate = parsed.receiptDate;
      }
    });
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final specs = <AssetSpecEntry>[];
      for (final pair in _specRows) {
        final k = pair.keyCtrl.text.trim();
        final v = pair.valCtrl.text.trim();
        if (k.isNotEmpty || v.isNotEmpty) {
          specs.add(AssetSpecEntry(label: k, value: v));
        }
      }
      final parsedPrice = int.tryParse(
        _priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
      );
      final asset = AssetIdentity(
        id: widget.existingAsset?.id ?? const Uuid().v4(),
        name: _nameCtrl.text.trim(),
        category: _category,
        brandModel: _brandCtrl.text.trim(),
        storageLocation: _locationCtrl.text.trim(),
        photoPath: _photoPath,
        customSpecs: List<AssetSpecEntry>.unmodifiable(specs),
        purchaseDate: _purchaseDate,
        purchasePrice: parsedPrice,
        vendorName: _vendorCtrl.text.trim(),
        serialNumber: _serialCtrl.text.trim(),
        warrantyExpiresAt: _warrantyDate,
        receiptPhotoPath: _receiptPhotoPath,
      );

      final err =
          await ref.read(assetActionsProvider.notifier).saveAsset(asset);
      if (!mounted) {
        return;
      }
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err.localizedMessage(context.l10n))),
        );
        return;
      }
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
    final isWindowsDesktop =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editAssetTitle : l10n.addAssetButton),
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
                  key: const ValueKey<String>('asset_save_button'),
                  onPressed: _isSaving ? null : _submit,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.saveChangesButton),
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
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextFormField(
                                  key: const ValueKey<String>(
                                    'asset_name_field',
                                  ),
                                  controller: _nameCtrl,
                                  decoration: InputDecoration(
                                    labelText: l10n.templateAssetNameLabel,
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? l10n.fieldItemNameError
                                          : null,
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
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _category = v);
                                    }
                                  },
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                TextFormField(
                                  key: const ValueKey<String>(
                                    'asset_brand_field',
                                  ),
                                  controller: _brandCtrl,
                                  decoration: InputDecoration(
                                    labelText: l10n.assetBrandLabel,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                TextFormField(
                                  controller: _locationCtrl,
                                  decoration: InputDecoration(
                                    labelText: l10n.assetLocationLabel,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => _pickPhoto(
                                        isReceipt: false,
                                        source: MediaPickSource.gallery,
                                      ),
                                      icon: const Icon(
                                        Icons.photo_library_outlined,
                                        size: 18,
                                      ),
                                      label: Text(
                                        '${l10n.assetPhotoLabel}: ${l10n.assetPickGallery}',
                                      ),
                                    ),
                                    if (!isWindowsDesktop)
                                      OutlinedButton.icon(
                                        onPressed: () => _pickPhoto(
                                          isReceipt: false,
                                          source: MediaPickSource.camera,
                                        ),
                                        icon: const Icon(
                                          Icons.photo_camera_outlined,
                                          size: 18,
                                        ),
                                        label: Text(l10n.assetTakePhoto),
                                      ),
                                  ],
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
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.assetSpecsCardTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                for (var i = 0; i < _specRows.length; i++) ...[
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          key: ValueKey<String>(
                                            'asset_spec_key_$i',
                                          ),
                                          controller: _specRows[i].keyCtrl,
                                          decoration: InputDecoration(
                                            labelText: l10n.assetSpecKeyLabel,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Expanded(
                                        child: TextField(
                                          key: ValueKey<String>(
                                            'asset_spec_val_$i',
                                          ),
                                          controller: _specRows[i].valCtrl,
                                          decoration: InputDecoration(
                                            labelText: l10n.assetSpecValueLabel,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: MaterialLocalizations.of(
                                          context,
                                        ).deleteButtonTooltip,
                                        onPressed: () {
                                          setState(() {
                                            final removed =
                                                _specRows.removeAt(i);
                                            removed.dispose();
                                          });
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                ],
                                OutlinedButton.icon(
                                  key: const ValueKey<String>(
                                    'asset_add_spec_button',
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _specRows.add(
                                        _SpecControllerPair('', ''),
                                      );
                                    });
                                  },
                                  icon: const Icon(Icons.add_rounded),
                                  label: Text(l10n.assetAddSpecButton),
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
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.assetWarrantyCardTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                TextFormField(
                                  controller: _priceCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: l10n.assetPurchasePriceLabel,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                TextFormField(
                                  controller: _vendorCtrl,
                                  decoration: InputDecoration(
                                    labelText: l10n.assetVendorLabel,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                TextFormField(
                                  controller: _serialCtrl,
                                  decoration: InputDecoration(
                                    labelText: l10n.assetSerialLabel,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          _pickDate(isWarranty: false),
                                      icon: const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 16,
                                      ),
                                      label: Text(
                                        _purchaseDate == null
                                            ? l10n.assetPurchaseDateLabel
                                            : '${l10n.assetPurchaseDateLabel}: ${RawatFormatters.shortDate(_purchaseDate!, localeName: l10n.localeName)}',
                                      ),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          _pickDate(isWarranty: true),
                                      icon: const Icon(
                                        Icons.verified_user_outlined,
                                        size: 16,
                                      ),
                                      label: Text(
                                        _warrantyDate == null
                                            ? l10n.assetWarrantyDateLabel
                                            : '${l10n.assetWarrantyDateLabel}: ${RawatFormatters.shortDate(_warrantyDate!, localeName: l10n.localeName)}',
                                      ),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () => _pickPhoto(
                                        isReceipt: true,
                                        source: MediaPickSource.gallery,
                                      ),
                                      icon: const Icon(
                                        Icons.receipt_long_outlined,
                                        size: 16,
                                      ),
                                      label: Text(l10n.assetReceiptPhotoLabel),
                                    ),
                                    OutlinedButton.icon(
                                      key: const ValueKey<String>(
                                        'asset_scan_receipt_button',
                                      ),
                                      onPressed: _scanReceipt,
                                      icon: const Icon(
                                        Icons.document_scanner_outlined,
                                        size: 16,
                                      ),
                                      label: Text(l10n.scanReceiptButton),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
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
}
