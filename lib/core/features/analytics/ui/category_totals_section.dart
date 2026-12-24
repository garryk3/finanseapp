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
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Итоги cashflow по категориям с долей от доходов/расходов (9.4, 26.4).
///
/// Следует фильтру денежного потока [cashflowKind] без собственного
/// переключателя: «Все операции» (`null`) — две раздельные группы доходов и
/// расходов с подписями, конкретный вид — только его категории.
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

  String _shareText(CategoryTotal total) {
    if (!showShare) return '';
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

  Widget _kindHeader(BuildContext context, String label) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppText(
        label,
        style: textTheme.bodySmall.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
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

  Widget _row(BuildContext context, CategoryTotal total) {
    final textTheme = AppTheme.of(context).textTheme;
    final category = categories[total.categoryId];
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (category != null) ...[
                        AppIcon(
                          category.kind == CashflowKind.income
                              ? shadcn.LucideIcons.trendingUp
                              : shadcn.LucideIcons.trendingDown,
                          size: 16,
                          color: resolveEntityColor(context, category.colorKey),
                          semanticLabel: null,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      Flexible(
                        child: AppText(
                          category?.name ?? l10n.analyticsUnknownCategory,
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      if (category?.archivedAt != null) ...[
                        const SizedBox(width: AppSpacing.xs),
                        AppChip(label: l10n.accountArchivedBadge),
                      ],
                    ],
                  ),
                  if (_shareText(total).isNotEmpty)
                    AppText(_shareText(total), style: textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppMoneyText(
              formatMoney(total.total),
              style: textTheme.bodyMedium,
              textAlign: TextAlign.end,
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

  Widget _singleKind(BuildContext context, CashflowKind kind) {
    final sorted = _sortedFor(kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kindHeader(
          context,
          kind == CashflowKind.income
              ? l10n.analyticsCashflowIncome
              : l10n.analyticsCashflowExpense,
        ),
        if (sorted.isEmpty)
          _emptyMessage(context, kind)
        else
          for (final total in sorted) _row(context, total),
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
          if (filterKind != null)
            _singleKind(context, filterKind)
          else
            for (var i = 0; i < groups.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              _kindHeader(
                context,
                groups[i] == CashflowKind.income
                    ? l10n.analyticsCashflowIncome
                    : l10n.analyticsCashflowExpense,
              ),
              for (final total in _sortedFor(groups[i])) _row(context, total),
            ],
        ],
      ),
    );
  }
}
