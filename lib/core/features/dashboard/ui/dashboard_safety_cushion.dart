import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/dashboard/logic/safety_cushion.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_amount_blur.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_dialog.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Карточка «Подушка безопасности» (19.2, формула C; вид — 22.20):
/// «При текущих тратах хватит на …» (годы+месяцы при сроке больше года,
/// иначе месяцы), средний ежемесячный расход, статус цели: достигнута —
/// иконка успеха, не достигнута — иконка и недостача в базовой валюте.
/// Иконка «i» — тултип с формулой и цифрами пользователя.
///
/// При неустранимой ошибке курса карточка остаётся видимой с inline-состоянием
/// «Курс недоступен» и повтором (D21.5/S5), а не исчезает.
class DashboardSafetyCushion extends StatelessWidget {
  const DashboardSafetyCushion({
    super.key,
    this.cushion,
    this.error,
    required this.l10n,
    required this.formatMoney,
    this.onRetry,
    this.embedded = false,
  }) : assert(cushion != null || error != null);

  /// Расчёт подушки; null — расчёта нет (см. [error]).
  final SafetyCushion? cushion;

  /// Причина отсутствия расчёта; null — расчёт есть.
  final DomainErrorCode? error;

  final AppLocalizations l10n;
  final String Function(Money) formatMoney;

  /// Повторный расчёт при ошибке курса (S5).
  final VoidCallback? onRetry;

  /// true — ячейка группы «Информация» (24.13): без AppSection/AppCard.
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    final cushion = this.cushion;
    if (cushion == null) {
      final errorBody = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            error == DomainErrorCode.rateUnavailable
                ? l10n.assetBaseUnavailable
                : l10n.dashboardNetWorthUnavailable,
            style: textTheme.titleMedium.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.retry,
              variant: AppButtonVariant.text,
              onPressed: onRetry,
            ),
          ],
        ],
      );
      if (embedded) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(l10n.dashboardSafetyTitle, style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              errorBody,
            ],
          ),
        );
      }
      return AppSection(
        header: l10n.dashboardSafetyTitle,
        padded: false,
        child: AppCard(child: errorBody),
      );
    }
    final secondary = textTheme.bodySmall.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final success = resolveStatusToneColor(context, AppStatusTone.success);
    final failure = resolveStatusToneColor(context, AppStatusTone.error);

    final months = cushion.months;
    final String phrase;
    final bool showRunwayLabel;
    if (months == 0) {
      phrase = cushion.cash.isZero
          ? l10n.dashboardSafetyNoReserve
          : l10n.dashboardSafetyLessThanMonth;
      showRunwayLabel = false;
    } else if (months > 1200) {
      phrase = l10n.dashboardSafetyMoreThan100Years;
      showRunwayLabel = false;
    } else if (months >= 12) {
      final years = months ~/ 12;
      final restMonths = months % 12;
      phrase = restMonths == 0
          ? l10n.dashboardSafetyYears(years)
          : l10n.dashboardSafetyYearsMonths(
              l10n.dashboardSafetyYears(years),
              restMonths,
            );
      showRunwayLabel = true;
    } else {
      phrase = l10n.dashboardSafetyMonths(months);
      showRunwayLabel = true;
    }

    final hidden = AppMoneyVisibility.of(context);
    final avgAmount = formatMoney(cushion.avgExpenses);
    final shortfallAmount = formatMoney(cushion.shortfall);
    // D21.4/24.17: при скрытых суммах тултип/диалог не раскрывают значения.
    final masked = AppAmountBlur.hiddenDots;
    final tooltip = hidden
        ? l10n.dashboardSafetyTooltip(masked, masked, masked)
        : l10n.dashboardSafetyTooltip(
            formatMoney(cushion.cash),
            avgAmount,
            formatMoney(cushion.target),
          );

    final String statusText;
    final Widget status;
    final double iconSize = MediaQuery.textScalerOf(context).scale(18);
    if (cushion.reached) {
      statusText = l10n.dashboardSafetyReached;
      status = Row(
        children: [
          AppIcon(
            shadcn.LucideIcons.circleCheck,
            color: success,
            size: iconSize,
          ),
          const SizedBox(width: AppSpacing.xs),
          AppText(statusText, style: secondary.copyWith(color: success)),
        ],
      );
    } else {
      statusText = '${l10n.dashboardSafetyShortfallPrefix} $shortfallAmount';
      status = Row(
        children: [
          AppIcon(shadcn.LucideIcons.circleX, color: failure, size: iconSize),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Wrap(
              spacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppText(l10n.dashboardSafetyShortfallPrefix, style: secondary),
                AppAmountBlur(
                  child: AppText(shortfallAmount, style: secondary),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // D21.4: суммы (средний расход, недостача) прячутся и не читаются
    // TalkBack'ом; неденежные строки (сроки, «Достигнута») остаются.
    final semanticsLabel = [
      if (showRunwayLabel) '${l10n.dashboardSafetyRunway} $phrase' else phrase,
      if (!hidden) '${l10n.dashboardSafetyAvgExpensesLabel} $avgAmount',
      if (!hidden || cushion.reached) statusText,
    ].join('. ');

    final contentColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showRunwayLabel)
          AppText(l10n.dashboardSafetyRunway, style: secondary),
        if (showRunwayLabel) const SizedBox(height: AppSpacing.xxs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AppText(phrase, style: textTheme.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.xs),
        // D21.4/H3: подпись среднего расхода остаётся читаемой —
        // блюрится только сумма.
        Wrap(
          spacing: AppSpacing.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppText(l10n.dashboardSafetyAvgExpensesLabel, style: secondary),
            AppAmountBlur(child: AppText(avgAmount, style: secondary)),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        status,
      ],
    );
    final semanticContent = Semantics(
      container: true,
      excludeSemantics: true,
      label: semanticsLabel,
      child: contentColumn,
    );
    final infoButton = AppIconButton(
      icon: shadcn.LucideIcons.info,
      tooltip: tooltip,
      onPressed: () => _showInfo(context, tooltip),
    );
    if (embedded) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(
                    l10n.dashboardSafetyTitle,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  semanticContent,
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            infoButton,
          ],
        ),
      );
    }
    return AppSection(
      header: l10n.dashboardSafetyTitle,
      padded: false,
      // Как у налога/заблокированных активов: иконка «i» по центру
      // карточки справа (24.11/24.14), без Stack/Positioned.
      child: AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: semanticContent),
            const SizedBox(width: AppSpacing.sm),
            infoButton,
          ],
        ),
      ),
    );
  }

  /// Диалог с формулой подушки по тапу на «i» — как у заблокированных
  /// активов (22.63); тот же текст, что у hover-тултипа.
  Future<void> _showInfo(BuildContext context, String tooltip) =>
      showAppDialog<void>(
        context: context,
        builder: (context) => AppDialog(
          title: AppText(l10n.dashboardSafetyTitle),
          content: AppText(tooltip),
          scrollable: true,
          actions: [
            AppButton(
              label: l10n.commonDone,
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );
}
