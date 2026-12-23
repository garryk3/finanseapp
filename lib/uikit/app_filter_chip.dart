// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Chip фильтра с опциональной иконкой и счётчиком совпадений.
///
/// Собран на [Clickable] с центрированной строкой «иконка + текст»:
/// shadcn-`Chip` с `leading` уводит иконку и текст на разные вертикальные
/// оси (22.43). Компактная высота фильтра — 32dp (24.2).
///
/// Экраны: фильтры журналов и аналитики — Операции (тип/категория/счёт),
/// Активы (вид/архив), Аналитика (период/kind/категория), Аудит (тип).
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.count,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final IconData? icon;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final text = count == null ? label : '$label ($count)';
    final foreground = selected ? scheme.onPrimary : scheme.onSurface;
    return AppShadcnLocalTheme(
      // Компактная высота фильтра — 32dp (24.2): standalone-чипс тоже
      // фиксированной высоты, а не растягивается по Align/родителю.
      child: SizedBox(
        height: AppSpacing.controlHeight,
        child: Clickable(
          onPressed: () => onSelected(!selected),
          decoration: WidgetStatePropertyAll<Decoration>(
            BoxDecoration(
              color: selected ? scheme.primary : scheme.surface,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outline,
              ),
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
          ),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xxs,
            ),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: AppSpacing.xs),
                ],
                AppText(
                  text,
                  style: theme.textTheme.labelLarge.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
