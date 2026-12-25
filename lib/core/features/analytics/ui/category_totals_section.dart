import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_summary.dart';
import 'package:finanseapp/core/features/categories/domain/cashflow_category.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_entity_color.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_chip.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_pie_chart.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Итоги cashflow по категориям с долей от доходов/расходов (9.4, 26.4, 27.4–27.5).
///
/// Следует фильтру денежного потока [cashflowKind] без собственного
/// переключателя: «Все операции» (`null`) — доходы, затем расходы; конкретный
/// вид — только его категории. Над списком — кольцевая диаграмма долей с
/// подписью типа в центре («Доходы»/«Расходы»), сектора и круглые бейджи
/// строк окрашены одним детерминированным цветом; проценты на секторах не
/// подписываются (сливаются на малых долях), а остаются в строках списка и
/// текстовой альтернативе.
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

  String _shareText(CategoryTotal total) =>
      showShare ? _percentText(total) : '';

  List<CategoryTotal> _sortedFor(CashflowKind kind) {
    final list = [
      for (final total in totals)
        if (categories[total.categoryId]?.kind == kind) total,
    ]..sort((a, b) => b.total.minorUnits.compareTo(a.total.minorUnits));
    return list;
  }

  Widget _emptyMessage(BuildContext context, CashflowKind kind) {
    final textTheme = AppTheme.of(context).textTheme;
    return AppText(
      kind == CashflowKind.income
          ? l10n.analyticsCategoriesEmptyIncome
          : l10n.analyticsCategoriesEmptyExpense,
      style: textTheme.bodyMedium,
    );
  }

  String _name(CategoryTotal total) =>
      categories[total.categoryId]?.name ?? l10n.analyticsUnknownCategory;

  Color _colorFor(BuildContext context, CategoryTotal total, int index) {
    final category = categories[total.categoryId];
    return resolveCategoryPaletteColor(context, category?.colorKey, index);
  }

  Widget _row(BuildContext context, CategoryTotal total, Color color) {
    final theme = AppTheme.of(context);
    final textTheme = theme.textTheme;
    final category = categories[total.categoryId];
    final kindLabel = switch (category?.kind) {
      CashflowKind.income => l10n.analyticsCashflowIncome,
      CashflowKind.expense => l10n.analyticsCashflowExpense,
      null => null,
    };
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  if (category != null) ...[
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: DecoratedBox(
                        key: ValueKey('category-badge-${category.id}'),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: AppIcon(
                            category.kind == CashflowKind.income
                                ? shadcn.LucideIcons.trendingUp
                                : shadcn.LucideIcons.trendingDown,
                            size: 16,
                            color: contrastOnEntityColor(color),
                            semanticLabel: null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Flexible(
                    child: AppText(
                      _label(total),
                      style: textTheme.bodyMedium.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  if (category?.archivedAt != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    AppChip(label: l10n.accountArchivedBadge),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppMoneyText(
              formatMoney(total.total),
              style: textTheme.bodyMedium,
              textAlign: TextAlign.end,
              semanticsLabel: kindLabel == null
                  ? null
                  : '$kindLabel: ${formatMoney(total.total)}',
              tone: switch (category?.kind) {
                CashflowKind.income => AppMoneyTone.income,
                CashflowKind.expense => AppMoneyTone.expense,
                null => AppMoneyTone.neutral,
              },
            ),
          ],
        ),
      ),
    );
  }

  String _label(CategoryTotal total) {
    final name = _name(total);
    final share = _shareText(total);
    return share.isEmpty ? name : '$name ($share)';
  }

  Widget _pie(
    BuildContext context,
    List<CategoryTotal> sorted,
    CashflowKind kind,
  ) {
    final slices = <AppPieSlice>[
      for (var i = 0; i < sorted.length; i++)
        AppPieSlice(
          id: sorted[i].categoryId,
          label: _name(sorted[i]),
          value: sorted[i].total.minorUnits.abs().toDouble(),
          percentText: _percentText(sorted[i]),
          color: _colorFor(context, sorted[i], i),
        ),
    ];
    final kindLabel = kind == CashflowKind.income
        ? l10n.analyticsCashflowIncome
        : l10n.analyticsCashflowExpense;
    return AppPieChart(
      slices: slices,
      centerText: kindLabel,
      accessibleSummary: appPieChartSummary(
        '$kindLabel: ${l10n.analyticsCategoriesTitle}',
        slices,
      ),
    );
  }

  Widget _group(
    BuildContext context,
    CashflowKind kind,
    List<CategoryTotal> sorted,
  ) {
    if (sorted.isEmpty) return _emptyMessage(context, kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xs),
        _pie(context, sorted, kind),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < sorted.length; i++)
          _row(context, sorted[i], _colorFor(context, sorted[i], i)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (totals.isEmpty) return const SizedBox.shrink();
    final filterKind = cashflowKind;
    final groups = filterKind == null
        ? [
            for (final kind in const [
              CashflowKind.income,
              CashflowKind.expense,
            ])
              if (_sortedFor(kind).isNotEmpty) kind,
          ]
        : [filterKind];
    return AppSection(
      header: l10n.analyticsCategoriesTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < groups.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.lg),
            _group(context, groups[i], _sortedFor(groups[i])),
          ],
        ],
      ),
    );
  }
}
