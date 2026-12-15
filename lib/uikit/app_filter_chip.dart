// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';

/// Chip фильтра с опциональной иконкой и счётчиком совпадений.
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
    final text = count == null ? label : '$label ($count)';
    return AppShadcnLocalTheme(
      // Высота хит-зоны — не ниже контракта 48dp (22.30); визуальная
      // плашка по умолчанию у shadcn Chip заметно ниже.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
        child: Chip(
          onPressed: () => onSelected(!selected),
          style: selected ? ButtonStyle.primary() : ButtonStyle.outline(),
          leading: icon == null ? null : Icon(icon, size: 18),
          child: Text(text),
        ),
      ),
    );
  }
}
