import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/dashboard/logic/tax_estimate.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_amount_blur.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_dialog.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Блок «Предполагаемый налог» на Главной (D21.6).
///
/// Показывает сумму процентов по вкладам за текущий год и предполагаемый налог
/// по ставке из Настроек (единственный редактор — 23.4). Инфо-диалог поясняет
/// формулу (X4). При неустранимой ошибке курса блок остаётся видимым с
/// inline-сообщением (X5).
class DashboardTaxEstimate extends StatelessWidget {
  const DashboardTaxEstimate({
    super.key,
    required this.estimate,
    required this.ratePercent,
    required this.error,
    required this.l10n,
    required this.formatMoney,
    this.onEnterKeyRates,
    this.embedded = false,
  });

  /// Расчёт налога; null — нет расчёта (ошибка, см. [error]).
  final TaxEstimate? estimate;

  /// Текущая ставка, % (0..100) — только отображение, меняется в Настройках.
  final int ratePercent;

  /// Причина отсутствия расчёта; null — расчёт есть.
  final DomainErrorCode? error;

  final AppLocalizations l10n;
  final String Function(Money) formatMoney;

  /// Переход к ключевым ставкам ЦБ из состояния «нет ставки» (26.7).
  final VoidCallback? onEnterKeyRates;

  /// true — ячейка группы «Информация» (24.13): без AppSection/AppCard.
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    final secondary = textTheme.bodySmall.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final estimate = this.estimate;

    final Widget value;
    if (estimate != null) {
      final formattedTax = formatMoney(estimate.tax);
      value = AppMoneyText(
        formattedTax,
        style: textTheme.headlineSmall,
        // Две строки вместо обрезки в одну (22.33, DESIGN.md §3 — как
        // AppSummaryCard); полная сумма дублируется в семантике.
        maxLines: 2,
        semanticsLabel: '${l10n.dashboardTaxTitle}: $formattedTax',
      );
    } else {
      value = AppText(switch (error) {
        DomainErrorCode.rateUnavailable => l10n.dashboardTaxRateUnavailable,
        DomainErrorCode.keyRateUnavailable =>
          l10n.dashboardTaxKeyRateUnavailable,
        _ => l10n.dashboardNetWorthUnavailable,
      }, style: textTheme.titleMedium.copyWith(color: scheme.onSurfaceVariant));
    }

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (embedded) ...[
          AppText(l10n.dashboardTaxTitle, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
        ],
        value,
        if (estimate != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          // D21.4/H3: подпись «Проценты по вкладам за год» остаётся
          // читаемой — блюрится только сумма.
          Wrap(
            spacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppText(l10n.dashboardTaxBaseLabel, style: secondary),
              AppAmountBlur(
                child: AppText(formatMoney(estimate.base), style: secondary),
              ),
            ],
          ),
        ],
        if (estimate != null)
          AppText(
            l10n.dashboardTaxKeyRateValue(
              formatKeyRatePercent(estimate.maxKeyRatePercent),
              formatMoney(estimate.nonTaxableLimit),
            ),
            style: secondary,
          ),
        if (estimate != null)
          _limitUsageLine(context, estimate, l10n, secondary),
        if (estimate == null &&
            error == DomainErrorCode.keyRateUnavailable &&
            onEnterKeyRates != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: l10n.dashboardTaxKeyRateAction,
              variant: AppButtonVariant.text,
              onPressed: onEnterKeyRates,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        AppText(l10n.dashboardTaxRateValue(ratePercent), style: secondary),
      ],
    );
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: left),
        const SizedBox(width: AppSpacing.sm),
        AppIconButton(
          icon: shadcn.LucideIcons.info,
          tooltip: l10n.dashboardTaxInfoTitle,
          onPressed: () => _showInfo(context),
        ),
      ],
    );
    if (embedded) {
      return Padding(padding: const EdgeInsets.all(AppSpacing.sm), child: row);
    }
    return AppSection(
      header: l10n.dashboardTaxTitle,
      padded: false,
      child: AppCard(child: row),
    );
  }

  Future<void> _showInfo(BuildContext context) {
    // Диалог уходит в root navigator вне поддерева AppMoneyVisibility
    // Главной — фиксируем скрытие сумм до открытия и переносим провайдер
    // внутрь диалога, иначе скрытый доход раскроется (29.9).
    final hidden = AppMoneyVisibility.of(context);
    return showAppDialog<void>(
      context: context,
      builder: (context) => AppMoneyVisibility(
        hidden: hidden,
        child: AppDialog(
          title: AppText(l10n.dashboardTaxInfoTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(l10n.dashboardTaxInfoBody),
              if (estimate case final value?) ...[
                const SizedBox(height: AppSpacing.sm),
                AppText(
                  l10n.dashboardTaxKeyRateValue(
                    formatKeyRatePercent(value.maxKeyRatePercent),
                    formatMoney(value.nonTaxableLimit),
                  ),
                ),
                _limitUsageLine(
                  context,
                  value,
                  l10n,
                  AppTheme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
          scrollable: true,
          actions: [
            AppButton(
              label: l10n.commonDone,
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _limitUsageLine(
    BuildContext context,
    TaxEstimate estimate,
    AppLocalizations l10n,
    TextStyle style,
  ) {
    final scheme = AppTheme.of(context).colorScheme;
    final lineStyle = estimate.exceedsNonTaxableLimit
        ? style.copyWith(color: scheme.error)
        : style;
    final amountAndPercent = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: AppAmountBlur(
            child: AppText(
              formatMoney(estimate.base),
              style: lineStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xxs),
        AppText(
          l10n.dashboardTaxLimitUsedPercent(estimate.limitUsagePercent),
          style: lineStyle,
        ),
      ],
    );
    return Wrap(
      spacing: AppSpacing.xxs,
      runSpacing: AppSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AppText(l10n.dashboardTaxLimitUsedLabel, style: lineStyle),
        amountAndPercent,
      ],
    );
  }
}
