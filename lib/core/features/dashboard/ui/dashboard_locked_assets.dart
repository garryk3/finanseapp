import 'package:decimal/decimal.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_dialog.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_ink_well.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:intl/intl.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Блок заблокированных активов на главной (задача 18.4).
///
/// Итог по всем неархивным инвестициям в базовой валюте и его доля от
/// стоимости инвестиций; при нехватке курса показывает «Курс недоступен».
/// Тултип/диалог поясняют, что отметки не уменьшают стоимость инвестиции.
class DashboardLockedAssets extends StatelessWidget {
  const DashboardLockedAssets({
    super.key,
    required this.total,
    required this.share,
    required this.error,
    required this.l10n,
    required this.formatMoney,
    this.onTap,
    this.embedded = false,
  });

  /// Сумма отметок в базовой валюте; null — нет расчёта.
  final Money? total;

  /// Доля от стоимости инвестиций (0..1); null — знаменателя нет.
  final Decimal? share;

  /// Причина отсутствия суммы; null — ещё считается.
  final DomainErrorCode? error;

  final AppLocalizations l10n;
  final String Function(Money) formatMoney;
  final VoidCallback? onTap;

  /// true — ячейка группы «Информация» (24.13): без AppSection/AppCard.
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    final secondary = textTheme.bodySmall.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final lockedShare = share;
    final subtitle = lockedShare == null
        ? null
        : l10n.dashboardLockedShare(_percent(context, lockedShare));
    final total = this.total;
    final Widget value;
    if (total != null) {
      final formattedTotal = formatMoney(total);
      value = AppMoneyText(
        formattedTotal,
        style: textTheme.titleLarge,
        // Две строки вместо обрезки в одну (22.33, DESIGN.md §3 — как
        // AppSummaryCard); полная сумма дублируется в семантике.
        maxLines: 2,
        semanticsLabel: '${l10n.dashboardLockedTitle}: $formattedTotal',
      );
    } else {
      final text = switch (error) {
        DomainErrorCode.rateUnavailable => l10n.assetBaseUnavailable,
        null => '—',
        _ => l10n.dashboardNetWorthUnavailable,
      };
      value = AppText(
        text,
        style: textTheme.titleMedium.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    final valueBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        value,
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          AppText(subtitle, style: secondary),
        ],
      ],
    );
    final infoButton = AppIconButton(
      icon: shadcn.LucideIcons.info,
      tooltip: l10n.dashboardLockedInfoLabel,
      onPressed: () => _showInfo(context),
    );
    if (embedded) {
      final content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(l10n.dashboardLockedTitle, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          valueBlock,
        ],
      );
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Ссылка только на контент: info-кнопка и её тултип вне
            // области перехода (26.8).
            Expanded(
              child: onTap == null
                  ? content
                  : AppInkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.zero,
                      child: content,
                    ),
            ),
            const SizedBox(width: AppSpacing.sm),
            infoButton,
          ],
        ),
      );
    }
    return AppSection(
      header: l10n.dashboardLockedTitle,
      padded: false,
      child: AppCard(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: valueBlock),
            const SizedBox(width: AppSpacing.sm),
            infoButton,
          ],
        ),
      ),
    );
  }

  Future<void> _showInfo(BuildContext context) => showAppDialog<void>(
    context: context,
    builder: (context) => AppDialog(
      title: AppText(l10n.dashboardLockedTitle),
      content: AppText(l10n.dashboardLockedTooltip),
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

  /// Один десятичный знак с разделителем локали (например, «8,2»).
  String _percent(BuildContext context, Decimal share) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    ).format(share.toDouble() * 100);
  }
}
