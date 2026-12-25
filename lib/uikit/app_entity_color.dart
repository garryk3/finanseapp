// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/app/theme/chart_series_colors.dart';

final RegExp _hexColorPattern = RegExp(r'^#([0-9a-fA-F]{6})$');

/// Пользовательский цвет `#RRGGBB` или null для legacy/неизвестного ключа.
Color? parseEntityHexColor(String? colorKey) {
  if (colorKey == null) return null;
  final match = _hexColorPattern.firstMatch(colorKey.trim());
  if (match == null) return null;
  final rgb = int.parse(match.group(1)!, radix: 16);
  return Color(0xFF000000 | rgb);
}

/// Резолвер colorKey сущности: `#RRGGBB`, legacy allowlist UIKit или
/// нейтральный fallback onSurfaceVariant (finance.md §2).
Color resolveEntityColor(BuildContext context, String? colorKey) {
  final custom = parseEntityHexColor(colorKey);
  if (custom != null) return custom;
  final scheme = AppTheme.of(context).colorScheme;
  return switch (colorKey) {
    'primary' => scheme.primary,
    'secondary' => scheme.secondary,
    'tertiary' => scheme.tertiary,
    'surfaceContainerHighest' => scheme.surfaceContainerHighest,
    _ => scheme.onSurfaceVariant,
  };
}

/// Совместимый алиас резолвера цвета категории.
Color resolveCategoryColor(BuildContext context, String? colorKey) =>
    resolveEntityColor(context, colorKey);

/// Контрастный цвет (чёрный/белый) поверх заливки [background] — для
/// иконки внутри цветного круглого бейджа категории (этап 29). Порог
/// luminance 0.179 — точка равного контраста чёрного и белого по WCAG
/// (29.9).
Color contrastOnEntityColor(Color background) =>
    background.computeLuminance() > 0.179
    ? const Color(0xFF000000)
    : const Color(0xFFFFFFFF);

/// Цвет категории для диаграммы и строки списка (27.5): явный
/// пользовательский/legacy `colorKey`, иначе — цвет из палитры по индексу.
Color resolveCategoryPaletteColor(
  BuildContext context,
  String? colorKey,
  int index,
) {
  if (colorKey != null && colorKey.trim().isNotEmpty) {
    return resolveEntityColor(context, colorKey);
  }
  final palette = ChartSeriesColors.categoryPalette(context);
  return palette[index % palette.length];
}
