// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Дельта суммы: знак + иконка направления + обязательный [directionLabel]
/// («увеличение»/«уменьшение»/«без изменений») — смысл не только цветом
/// (finance.md §1).
///
/// Экраны: Dashboard (изменение net worth за период), Аналитика
/// (динамика по периодам), GoalDetails (surplus/deficit).
///
/// Семантика сосредоточена в одном узле (`excludeSemantics`): под активным
/// [AppMoneyVisibility] сумма из подписи убирается (22.10) — иначе внешний
/// `Semantics(label:)` с суммой оставался читаемым TalkBack'ом поверх
/// скрытого блюром значения.
class AppMoneyDelta extends StatelessWidget {
  const AppMoneyDelta({
    super.key,
    required this.formattedDelta,
    required this.directionLabel,
    this.tone = AppMoneyTone.neutral,
    this.showIcon = true,
  });

  final String formattedDelta;
  final String directionLabel;
  final AppMoneyTone tone;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    final iconData = switch (tone) {
      AppMoneyTone.income => LucideIcons.arrowUp,
      AppMoneyTone.expense => LucideIcons.arrowDown,
      AppMoneyTone.transfer => LucideIcons.arrowLeftRight,
      AppMoneyTone.neutral => LucideIcons.minus,
    };
    final color = resolveMoneyToneColor(context, tone);
    final hidden = AppMoneyVisibility.of(context);
    return Semantics(
      label: hidden ? directionLabel : '$formattedDelta, $directionLabel',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (showIcon) ...<Widget>[
            Icon(iconData, size: 16, color: color),
            const SizedBox(width: 4),
          ],
          AppMoneyText(
            formattedDelta,
            tone: tone,
            style: AppTheme.of(context).textTheme.bodyMedium,
          ),
          if (showIcon) ...<Widget>[
            const SizedBox(width: 8),
            AppText(
              directionLabel,
              style: AppTheme.of(context).textTheme.bodySmall
                  .copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
