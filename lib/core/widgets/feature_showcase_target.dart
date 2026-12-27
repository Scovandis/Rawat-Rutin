import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:showcaseview/showcaseview.dart';

class FeatureTourScope extends InheritedWidget {
  const FeatureTourScope({
    required this.scope,
    required super.child,
    super.key,
  });

  final String scope;

  static String? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<FeatureTourScope>()?.scope;
  }

  @override
  bool updateShouldNotify(FeatureTourScope oldWidget) =>
      scope != oldWidget.scope;
}

class FeatureShowcaseTarget extends StatelessWidget {
  const FeatureShowcaseTarget({
    required this.showcaseKey,
    required this.title,
    required this.description,
    required this.child,
    super.key,
    this.isLastStep = false,
    this.targetShapeBorder = const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
    ),
    this.targetPadding = const EdgeInsets.all(4),
    this.tooltipPosition,
  });

  final GlobalKey showcaseKey;
  final String title;
  final String description;
  final Widget child;
  final bool isLastStep;
  final ShapeBorder targetShapeBorder;
  final EdgeInsets targetPadding;
  final TooltipPosition? tooltipPosition;

  @override
  Widget build(BuildContext context) {
    final scope = FeatureTourScope.maybeOf(context);
    if (scope == null) {
      return child;
    }

    final theme = Theme.of(context);
    final l10n = context.l10n;
    final colors = theme.colorScheme;

    return Showcase(
      key: showcaseKey,
      scope: scope,
      title: title,
      description: description,
      targetShapeBorder: targetShapeBorder,
      targetPadding: targetPadding,
      tooltipPosition: tooltipPosition,
      tooltipBackgroundColor: colors.surfaceContainerHigh,
      textColor: colors.onSurface,
      titleTextStyle: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      descTextStyle: theme.textTheme.bodyMedium?.copyWith(
        color: colors.onSurface.withValues(alpha: 0.85),
      ),
      tooltipPadding: const EdgeInsets.all(AppSpacing.md),
      tooltipBorderRadius: BorderRadius.circular(AppRadius.md),
      tooltipActionConfig: const TooltipActionConfig(
        alignment: MainAxisAlignment.spaceBetween,
        gapBetweenContentAndAction: AppSpacing.sm,
      ),
      tooltipActions: <TooltipActionButton>[
        if (!isLastStep)
          TooltipActionButton(
            type: TooltipDefaultActionType.skip,
            name: l10n.tourSkipButton,
            backgroundColor: colors.surfaceContainerHighest,
            textStyle: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        TooltipActionButton(
          type: TooltipDefaultActionType.next,
          name: isLastStep ? l10n.tourDoneButton : l10n.tourNextButton,
          backgroundColor: colors.primary,
          textStyle: theme.textTheme.labelLarge?.copyWith(
            color: colors.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
      child: child,
    );
  }
}
