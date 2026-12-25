// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_ink_well.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_tooltip.dart';

/// Chip: подпись + опциональная иконка, selectable, опциональный delete.
/// Delete-кнопка имеет собственный target с обязательным [deleteTooltip].
///
/// Удаляемый чип высотой 36dp рисует подпись и крестик на одной
/// вертикальной оси (28.1); `compact` (этап 29) сжимает его до 28dp для поля
/// выбранных фильтров, чтобы один ряд чипсов не увеличивал высоту поля.
/// Обычные/selectable-чипы остаются на shadcn-Chip.
///
/// Экраны: фильтры и подсказки-статусы — Операции, Активы, Аналитика,
/// Аудит; выбранные связи в формах (CashflowForm, TransactionForm).
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.deleteTooltip,
    this.color,
    this.compact = false,
  }) : assert(onDeleted == null || deleteTooltip != null);

  final String label;
  final IconData? icon;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;
  final String? deleteTooltip;

  /// Цвет иконки (category colorKey и т.п.); `null` — цвет по умолчанию.
  final Color? color;

  /// Компактная высота 28dp для удаляемых чипсов поля фильтров.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurface;
    final Widget? leading = icon == null
        ? null
        : Icon(icon, size: 18, color: color);
    if (onDeleted != null) {
      final height = compact
          ? AppSpacing.filterChipHeight
          : AppSpacing.controlHeight;
      return AppShadcnLocalTheme(
        child: SizedBox(
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primary
                  : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  IconTheme.merge(
                    data: IconThemeData(color: foreground),
                    child: leading,
                  ),
                ],
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: icon == null
                          ? (compact ? AppSpacing.xs : AppSpacing.sm)
                          : AppSpacing.xs,
                      right: AppSpacing.xxs,
                    ),
                    child: AppText(
                      label,
                      style: theme.textTheme.labelLarge.copyWith(
                        color: foreground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                AppTooltip(
                  message: deleteTooltip!,
                  child: AppInkWell(
                    onTap: onDeleted,
                    semanticLabel: deleteTooltip,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(AppRadii.sm),
                    ),
                    child: SizedBox(
                      width: compact
                          ? AppSpacing.filterChipHeight
                          : AppSpacing.minTouchTarget,
                      height: height,
                      child: Center(
                        child: Icon(
                          LucideIcons.x,
                          size: 16,
                          color: selected
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final Widget chip = onSelected == null
        ? Chip(child: Text(label), leading: leading)
        : Chip(
            onPressed: () => onSelected!(!selected),
            style: selected ? ButtonStyle.primary() : ButtonStyle.outline(),
            child: Text(label),
            leading: leading,
          );
    return AppShadcnLocalTheme(child: chip);
  }
}
