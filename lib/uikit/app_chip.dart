// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/uikit/app_tooltip.dart';

/// Chip: подпись + опциональная иконка, selectable, опциональный delete.
/// Delete-кнопка имеет собственный target с обязательным [deleteTooltip].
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
  }) : assert(onDeleted == null || deleteTooltip != null);

  final String label;
  final IconData? icon;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;
  final String? deleteTooltip;

  /// Цвет иконки (category colorKey и т.п.); `null` — цвет по умолчанию.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Widget? leading = icon == null
        ? null
        : Icon(icon, size: 18, color: color);
    final Widget? trailing = onDeleted == null
        ? null
        : AppTooltip(
            message: deleteTooltip!,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSpacing.minTouchTarget,
                minHeight: AppSpacing.minTouchTarget,
              ),
              child: Center(
                child: IconButton(
                  icon: const Icon(LucideIcons.x, size: 18),
                  onPressed: onDeleted,
                  variance: ButtonVariance.ghost,
                  density: ButtonDensity.compact,
                ),
              ),
            ),
          );
    final Widget chip = onSelected == null
        ? Chip(child: Text(label), leading: leading, trailing: trailing)
        : Chip(
            onPressed: () => onSelected!(!selected),
            style: selected ? ButtonStyle.primary() : ButtonStyle.outline(),
            child: Text(label),
            leading: leading,
            trailing: trailing,
          );
    return AppShadcnLocalTheme(child: chip);
  }
}
