import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_view_model.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/goals/domain/financial_goal.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_equal_height_row.dart';
import 'package:finanseapp/uikit/app_goal_card.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';

/// Блок целей на главной: до трёх карточек и переходы (10.1).
class DashboardGoals extends StatelessWidget {
  const DashboardGoals({
    super.key,
    required this.goals,
    required this.l10n,
    required this.formatMoney,
    required this.onGoal,
    required this.onAll,
    required this.onAdd,
    this.padded = true,
  });

  static const visibleLimit = 3;

  final List<DashboardGoal> goals;
  final AppLocalizations l10n;
  final String Function(Money) formatMoney;
  final void Function(int goalId) onGoal;
  final VoidCallback onAll;
  final VoidCallback onAdd;

  /// false — секция внутри контейнера с готовым горизонтальным отступом.
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final visible = goals.take(visibleLimit).toList();
    final twoColumns =
        MediaQuery.sizeOf(context).width >= AppSpacing.twoColumnBreakpoint;
    return AppSection(
      emphasized: true,
      header: l10n.dashboardGoalsTitle,
      padded: padded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (visible.isEmpty) ...[
            AppText(l10n.dashboardGoalsEmpty),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.goalsAdd,
              variant: AppButtonVariant.outlined,
              onPressed: onAdd,
            ),
          ] else ...[
            if (twoColumns)
              for (var i = 0; i < visible.length; i += 2) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                AppEqualHeightRow(
                  gap: AppSpacing.sm,
                  first: _card(visible[i]),
                  second: i + 1 < visible.length
                      ? _card(visible[i + 1])
                      : const SizedBox.shrink(),
                ),
              ]
            else
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.xs),
                _card(visible[i]),
              ],
            if (goals.length > visibleLimit) ...[
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: l10n.dashboardAllGoals,
                variant: AppButtonVariant.text,
                onPressed: onAll,
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _card(DashboardGoal view) => AppGoalCard(
    name: view.goal.name,
    progressText: view.progress == null
        ? l10n.assetBaseUnavailable
        : formatMoney(view.progress!.progress),
    targetText: formatMoney(view.goal.targetAmount),
    ratio: view.progress?.completionRatio.toDouble() ?? 0,
    statusLabel: _status(l10n, view.displayStatus),
    onTap: () => onGoal(view.goal.id),
  );

  static String _status(AppLocalizations l10n, GoalStatus status) =>
      switch (status) {
        GoalStatus.active => l10n.goalStatusActive,
        GoalStatus.achieved => l10n.goalStatusAchieved,
        GoalStatus.closed => l10n.goalStatusClosed,
      };
}
