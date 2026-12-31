import 'package:glfuikit/glfuikit.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_summary.dart';
import 'package:finanseapp/core/features/categories/domain/cashflow_category.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Итоги cashflow по категориям с долей от доходов/расходов (9.4, 26.4, 27.4–27.5).
///
/// Следует фильтру денежного потока [cashflowKind] без собственного
/// переключателя: «Все операции» (`null`) — доходы, затем расходы; конкретный
/// вид — только его категории. Группировка, сортировка и форматирование
/// остаются здесь; презентацию групп с кольцевой диаграммой и строками
/// обеспечивает `AppBreakdownSection` из `glfuikit`.
class CategoryTotalsSection extends StatelessWidget {
  const CategoryTotalsSection({
    super.key,
    required this.totals,
    required this.categories,
    required this.l10n,
    required this.formatMoney,
    required this.shareOf,
    required this.showShare,
    this.cashflowKind,
  });

  final List<CategoryTotal> totals;
  final Map<int, CashflowCategory> categories;
  final AppLocalizations l10n;
  final String Function(Money) formatMoney;
  final double Function(CategoryTotal) shareOf;
  final bool showShare;

  /// Активный фильтр по типу cashflow; `null` — «Все операции».
  final CashflowKind? cashflowKind;

  String _percentText(CategoryTotal total) {
    final share = shareOf(total);
    final percent = share * 100;
    return share > 0 && percent < 1 ? '<1%' : '${percent.round()}%';
  }

  List<CategoryTotal> _sortedFor(CashflowKind kind) {
    final list = [
      for (final total in totals)
        if (categories[total.categoryId]?.kind == kind) total,
    ]..sort((a, b) => b.total.minorUnits.compareTo(a.total.minorUnits));
    return list;
  }

  String _name(CategoryTotal total) =>
      categories[total.categoryId]?.name ?? l10n.analyticsUnknownCategory;

  Color _colorFor(BuildContext context, CategoryTotal total, int index) {
    final category = categories[total.categoryId];
    return resolveCategoryPaletteColor(context, category?.colorKey, index);
  }

  String _kindLabel(CashflowKind kind) => switch (kind) {
    CashflowKind.income => l10n.analyticsCashflowIncome,
    CashflowKind.expense => l10n.analyticsCashflowExpense,
  };

  String _emptyMessage(CashflowKind kind) => kind == CashflowKind.income
      ? l10n.analyticsCategoriesEmptyIncome
      : l10n.analyticsCategoriesEmptyExpense;

  AppBreakdownGroup _group(
    BuildContext context,
    CashflowKind kind,
    List<CategoryTotal> sorted,
  ) {
    final kindLabel = _kindLabel(kind);
    return AppBreakdownGroup(
      id: kind,
      title: kindLabel,
      centerLabel: kindLabel,
      emptyText: _emptyMessage(kind),
      items: [
        for (var i = 0; i < sorted.length; i++)
          AppBreakdownItem(
            id: sorted[i].categoryId,
            label: _name(sorted[i]),
            amountText: formatMoney(sorted[i].total),
            share: shareOf(sorted[i]),
            percentText: showShare ? _percentText(sorted[i]) : null,
            icon: switch (categories[sorted[i].categoryId]?.kind) {
              CashflowKind.income => shadcn.LucideIcons.trendingUp,
              CashflowKind.expense => shadcn.LucideIcons.trendingDown,
              null => null,
            },
            color: _colorFor(context, sorted[i], i),
            tone: switch (categories[sorted[i].categoryId]?.kind) {
              CashflowKind.income => AppMoneyTone.income,
              CashflowKind.expense => AppMoneyTone.expense,
              null => AppMoneyTone.neutral,
            },
            badgeLabel: categories[sorted[i].categoryId]?.archivedAt != null
                ? l10n.accountArchivedBadge
                : null,
            semanticLabel: '$kindLabel: ${formatMoney(sorted[i].total)}',
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (totals.isEmpty) return const SizedBox.shrink();
    final filterKind = cashflowKind;
    final kinds = filterKind != null
        ? [filterKind]
        : [
            for (final kind in const [
              CashflowKind.income,
              CashflowKind.expense,
            ])
              if (_sortedFor(kind).isNotEmpty) kind,
          ];
    return AppBreakdownSection(
      title: l10n.analyticsCategoriesTitle,
      groups: [
        for (final kind in kinds) _group(context, kind, _sortedFor(kind)),
      ],
    );
  }
}
