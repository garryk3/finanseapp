import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_summary.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Блок «Доходы и расходы за 3 месяца» на Главной (23.1).
///
/// Показывает знак и величину разницы доходов и расходов за три
/// календарных месяца в базовой валюте. Положительная/отрицательная
/// ветки — с иконкой и подписью; при ошибке курса — inline-сообщение
/// как у месячного денежного потока.
class DashboardCashflowDifference extends StatelessWidget {
  const DashboardCashflowDifference({
    super.key,
    required this.summary,
    required this.error,
    required this.l10n,
    required this.formatMoney,
    required this.onEnterRate,
    this.padded = true,
    this.embedded = false,
  });

  /// Итоги за 3 месяца; null — нет расчёта (ошибка, см. [error]).
  final CashflowSummary? summary;

  /// Причина отсутствия расчёта; null — расчёт есть.
  final DomainErrorCode? error;

  final AppLocalizations l10n;
  final String Function(Money) formatMoney;

  /// Переход к вводу курса при [DomainErrorCode.rateUnavailable].
  final VoidCallback onEnterRate;

  /// false — секция внутри контейнера с готовым горизонтальным отступом.
  final bool padded;

  /// true — ячейка группы «Информация» (24.13): без AppSection/AppCard.
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final Widget content;
    if (error != null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText(
            error == DomainErrorCode.rateUnavailable
                ? l10n.dashboardCashflowDifferenceRateUnavailable
                : l10n.dashboardCashflowDifferenceUnavailable,
          ),
          if (error == DomainErrorCode.rateUnavailable) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: l10n.analyticsEnterRate,
                variant: AppButtonVariant.text,
                onPressed: onEnterRate,
              ),
            ),
          ],
        ],
      );
    } else if (summary == null) {
      content = const SizedBox.shrink();
    } else {
      final net = summary!.net;
      if (net.isZero) {
        content = AppText(
          l10n.dashboardCashflowDifferenceZero,
          style: textTheme.bodyMedium,
        );
      } else {
        final positive = !net.isNegative;
        final semantic = AppSemanticColors.of(context);
        final iconColor = positive ? semantic.success : scheme.tertiary;
        final amount = positive
            ? net
            : Money(
                minorUnits: -net.minorUnits,
                currencyCode: net.currencyCode,
              );
        final prefix = positive
            ? l10n.dashboardCashflowDifferencePositivePrefix
            : l10n.dashboardCashflowDifferenceNegativePrefix;
        content = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: AppIcon(
                positive
                    ? shadcn.LucideIcons.circleCheck
                    : shadcn.LucideIcons.triangleAlert,
                color: iconColor,
                size: 18,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: AppSpacing.xxs,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppText(prefix, style: textTheme.bodyMedium),
                      AppMoneyText(
                        formatMoney(amount),
                        tone: positive
                            ? AppMoneyTone.income
                            : AppMoneyTone.expense,
                        style: textTheme.titleMedium,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }
    }

    if (embedded) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              l10n.dashboardCashflowDifferenceTitle,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            content,
          ],
        ),
      );
    }
    return AppSection(
      header: l10n.dashboardCashflowDifferenceTitle,
      padded: padded,
      child: AppCard(child: content),
    );
  }
}
