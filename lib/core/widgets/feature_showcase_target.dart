import 'dart:math' as math;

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
    final screenWidth = MediaQuery.sizeOf(context).width;
    final actionBarWidth = math.min(
      268.0,
      math.max(160.0, screenWidth - 64),
    );
    final clampedActionScaler = MediaQuery.textScalerOf(context).clamp(
      maxScaleFactor: 1.25,
    );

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
      titleTextStyle: theme.textTheme.titleSmall?.copyWith(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      descTextStyle: theme.textTheme.bodySmall?.copyWith(
        fontSize: 12.5,
        color: colors.onSurface.withValues(alpha: 0.85),
      ),
      titlePadding: const EdgeInsets.only(bottom: 4),
      tooltipPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 4,
        vertical: AppSpacing.sm + 2,
      ),
      tooltipBorderRadius: BorderRadius.circular(AppRadius.md),
      tooltipActionConfig: const TooltipActionConfig(
        alignment: MainAxisAlignment.center,
        gapBetweenContentAndAction: AppSpacing.xs + 2,
      ),
      tooltipActions: <TooltipActionButton>[
        TooltipActionButton.custom(
          button: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: clampedActionScaler,
            ),
            child: SizedBox(
              width: actionBarWidth,
              child: Wrap(
                alignment: isLastStep
                    ? WrapAlignment.end
                    : WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  if (!isLastStep)
                    TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      onPressed: () => ShowcaseView.getNamed(scope).dismiss(),
                      child: Text(l10n.tourSkipButton),
                    ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                    ),
                    onPressed: () =>
                        ShowcaseView.getNamed(scope).next(force: true),
                    child: Text(
                      isLastStep ? l10n.tourDoneButton : l10n.tourNextButton,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      child: child,
    );
  }
}
