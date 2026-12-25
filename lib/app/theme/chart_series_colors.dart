// ignore_for_file: type=lint
// Зона дизайн-токенов: chart tokens (см. DESIGN.md §7, uikit/design/charts.md).
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_theme.dart';

/// Ключи цветовых серий графиков.
enum AppChartSeriesKey { netWorth, income, expense, assets, goals }

/// Резолвер цветов серий: netWorth→primary, income→semantic income,
/// expense→semantic expense, assets→secondary, goals→tertiary.
///
/// Различие серий дублируется dash/marker/legend label, не только цветом.
///
/// Экраны: Аналитика (line/bar графики), Dashboard (chart teaser).
abstract final class ChartSeriesColors {
  static Color resolve(BuildContext context, AppChartSeriesKey key) {
    final scheme = AppTheme.of(context).colorScheme;
    final semantic = AppSemanticColors.of(context);
    return switch (key) {
      AppChartSeriesKey.netWorth => scheme.primary,
      AppChartSeriesKey.income => semantic.income,
      AppChartSeriesKey.expense => semantic.expense,
      AppChartSeriesKey.assets => scheme.secondary,
      AppChartSeriesKey.goals => scheme.tertiary,
    };
  }

  /// Различимая палитра категорий для круговой диаграммы и строк списка
  /// (27.5): тона от hue primary с равномерным шагом; светлая/тёмная тема
  /// подбирает светлоту для контраста на surface.
  static List<Color> categoryPalette(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    final baseHue = HSLColor.fromColor(scheme.primary).hue;
    final isDark = scheme.brightness == Brightness.dark;
    final lightness = isDark ? 0.68 : 0.36;
    final saturation = isDark ? 0.55 : 0.62;
    const offsets = <double>[0, 48, 96, 144, 192, 240, 288, 336];
    return [
      for (final offset in offsets)
        HSLColor.fromAHSL(
          1,
          (baseHue + offset) % 360,
          saturation,
          lightness,
        ).toColor(),
    ];
  }
}
