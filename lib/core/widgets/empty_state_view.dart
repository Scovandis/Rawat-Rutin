import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/theme/app_theme.dart';

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    required this.icon,
    required this.title,
    required this.description,
    super.key,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.add_rounded,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Ikon tombol aksi; default "+" untuk aksi tambah barang.
  final IconData actionIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 34,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: onAction,
                icon: Icon(actionIcon),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

void _noopAction() {}

@Preview(
  name: 'Empty State - Light',
  group: 'Core Widgets',
  size: Size(380, 320),
  brightness: Brightness.light,
  wrapper: rawatPreviewHost,
)
@Preview(
  name: 'Empty State - Dark',
  group: 'Core Widgets',
  size: Size(380, 320),
  brightness: Brightness.dark,
  wrapper: rawatPreviewHost,
)
Widget emptyStateViewPreview() {
  return const EmptyStateView(
    icon: Icons.handyman_outlined,
    title: 'Belum Ada Jadwal Perawatan',
    description:
        'Tambahkan barang pertama Anda dari template populer agar tidak lupa servis rutin.',
    actionLabel: 'Tambah Barang Pertama',
    onAction: _noopAction,
  );
}
