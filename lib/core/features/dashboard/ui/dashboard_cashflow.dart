import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/chart_series_colors.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/money_math.dart';
import 'package:finanseapp/core/features/analytics/domain/cashflow_period_point.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_summary.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_amount_blur.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_cashflow_chart.dart';
import 'package:finanseapp/uikit/app_cashflow_summary.dart';
import 'package:finanseapp/uikit/app_chart_data.dart';
import 'package:finanseapp/uikit/app_chart_frame.dart';
import 'package:finanseapp/uikit/app_chart_legend.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';

/// Денежный поток года на главной: итоги и помесячные bars (24.12).
class DashboardCashflow extends StatelessWidget {
  const DashboardCashflow({
    super.key,
    required this.summary,
    required this.points,
    required this.baseCurrency,
    required this.periodLabel,
    required this.l10n,
    required this.formatMoney,
    required this.onOpenAnalytics,
    required this.onOpenDetails,
    required this.onAddExpense,
    this.padded = true,
  });

  final CashflowSummary summary;
  final List<CashflowPeriodPoint> points;
  final Currency baseCurrency;
  final String periodLabel;
  final AppLocalizations l10n;
  final String Function(Money) formatMoney;
  final VoidCallback onOpenAnalytics;
  final VoidCallback onOpenDetails;
  final VoidCallback onAddExpense;

  /// false — секция внутри контейнера с готовым горизонтальным отступом.
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final incomeText = formatMoney(summary.income);
    final expenseText = formatMoney(summary.expense);
    final netText = formatMoney(summary.net);
    final empty = summary.income.isZero && summary.expense.isZero;
    final accessible = l10n.analyticsCashflowChartSummary(
      periodLabel,
      incomeText,
      expenseText,
      netText,
    );
    return AppSection(
      emphasized: true,
      header: l10n.dashboardCashflowTitle,
      padded: padded,
      child: empty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText(l10n.dashboardCashflowEmpty),
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: l10n.dashboardAddExpense,
                  variant: AppButtonVariant.outlined,
                  onPressed: onAddExpense,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCashflowSummary(
                  incomeText: incomeText,
                  expenseText: expenseText,
                  netText: netText,
                  periodLabel: periodLabel,
                  incomeLabel: l10n.cashflowIncome,
                  expenseLabel: l10n.cashflowExpense,
                  netLabel: l10n.cashflowTotalsNet,
                  onTap: onOpenAnalytics,
                ),
                const SizedBox(height: AppSpacing.xs),
                // D21.4: заголовок «Динамика» не блюрится — прячем только
                // сам график (bars + тултипы сумм) и его денежную сводку.
                AppChartFrame(
                  title: l10n.dashboardCashflowDynamics,
                  height: 140,
                  accessibleSummary: accessible,
                  semanticsHidden: AppMoneyVisibility.of(context),
                  child: AppAmountBlur(
                    // Канвас графика: точки (22.25) вместо него сломали бы
                    // layout кадра — остаётся размытие только для графика.
                    mask: AppAmountMask.blur,
                    child: AppCashflowChart(
                      groups: _monthlyGroups(points),
                      accessibleSummary: accessible,
                      incomeLabel: l10n.cashflowIncome,
                      expenseLabel: l10n.cashflowExpense,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppChartLegend(
                  items: [
                    AppChartLegendItem(
                      label: l10n.cashflowIncome,
                      colorKey: AppChartSeriesKey.income,
                    ),
                    AppChartLegendItem(
                      label: l10n.cashflowExpense,
                      colorKey: AppChartSeriesKey.expense,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppButton(
                    label: l10n.analyticsDetailsTitle,
                    variant: AppButtonVariant.text,
                    onPressed: onOpenDetails,
                  ),
                ),
              ],
            ),
    );
  }

  /// Помесячная серия за год: пустые месяцы между точками — нулевые
  /// группы, подписи — названия месяцев (24.12).
  List<AppCashflowBarGroup> _monthlyGroups(List<CashflowPeriodPoint> points) {
    if (points.isEmpty) return const [];
    final totals = <int, _MonthlyTotal>{};
    for (final point in points) {
      final key = _monthKey(point.periodStart.year, point.periodStart.month);
      final current = totals[key];
      totals[key] = current == null
          ? _MonthlyTotal(
              income: point.summary.income,
              expense: point.summary.expense,
              net: point.summary.net,
            )
          : _MonthlyTotal(
              income: MoneyMath.add(current.income, point.summary.income),
              expense: MoneyMath.add(current.expense, point.summary.expense),
              net: MoneyMath.add(current.net, point.summary.net),
            );
    }
    final keys = totals.keys.toList()..sort();
    final zero = Money(minorUnits: 0, currencyCode: baseCurrency.code);
    final groups = <AppCashflowBarGroup>[];
    for (var key = keys.first; key <= keys.last; key++) {
      final total =
          totals[key] ?? _MonthlyTotal(income: zero, expense: zero, net: zero);
      groups.add(
        AppCashflowBarGroup(
          label: _monthName(key % 12 + 1),
          income: _toDouble(total.income),
          expense: _toDouble(total.expense),
          incomeText: formatMoney(total.income),
          expenseText: formatMoney(total.expense),
          netText: formatMoney(total.net),
        ),
      );
    }
    // Диапазон года — не больше 12 месяцев (январь–текущий).
    return groups.length > 12 ? groups.sublist(groups.length - 12) : groups;
  }

  static int _monthKey(int year, int month) => year * 12 + (month - 1);

  String _monthName(int month) => switch (month) {
    1 => l10n.monthShortJanuary,
    2 => l10n.monthShortFebruary,
    3 => l10n.monthShortMarch,
    4 => l10n.monthShortApril,
    5 => l10n.monthShortMay,
    6 => l10n.monthShortJune,
    7 => l10n.monthShortJuly,
    8 => l10n.monthShortAugust,
    9 => l10n.monthShortSeptember,
    10 => l10n.monthShortOctober,
    11 => l10n.monthShortNovember,
    _ => l10n.monthShortDecember,
  };

  double _toDouble(Money money) =>
      MoneyMath.toDecimal(money, baseCurrency).toDouble();
}

final class _MonthlyTotal {
  const _MonthlyTotal({
    required this.income,
    required this.expense,
    required this.net,
  });

  final Money income, expense, net;
}
