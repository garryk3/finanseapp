// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';

/// Сектор круговой диаграммы категорий (27.5).
final class AppPieSlice {
  const AppPieSlice({
    required this.id,
    required this.label,
    required this.value,
    required this.percentText,
    required this.color,
  });

  final Object id;
  final String label;
  final double value;
  final String percentText;
  final Color color;
}

/// Круговая (кольцевая) диаграмма долей категорий (27.5, этап 29).
///
/// Только presentation: доли и проценты приходят из feature-слоя, цвета
/// секторов совпадают с цветами строк списка категорий. Проценты на секторах
/// не подписываются (сливаются на малых долях); при [centerText] рисуется
/// кольцо с центральной подписью («Доходы»/«Расходы»). Canvas исключён из
/// Semantics — [accessibleSummary] содержит текстовую альтернативу с долями.
class AppPieChart extends StatelessWidget {
  const AppPieChart({
    super.key,
    required this.slices,
    required this.accessibleSummary,
    this.centerText,
    this.size = 180,
  });

  final List<AppPieSlice> slices;
  final String accessibleSummary;

  /// Подпись в центре кольца; `null`/пусто — полная круговая диаграмма.
  final String? centerText;
  final double size;

  @override
  Widget build(BuildContext context) {
    final visible = [
      for (final slice in slices)
        if (slice.value.isFinite && slice.value > 0) slice,
    ];
    if (visible.isEmpty) return const SizedBox.shrink();
    final theme = AppTheme.of(context);
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    final radius = size / 2;
    final label = centerText?.trim() ?? '';
    final hasCenter = label.isNotEmpty;
    final centerSpace = hasCenter ? size * 0.26 : 0.0;
    final sectionRadius = radius - centerSpace;
    return Semantics(
      label: accessibleSummary,
      child: ExcludeSemantics(
        child: Center(
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: centerSpace,
                    startDegreeOffset: -90,
                    sections: [
                      for (final slice in visible)
                        PieChartSectionData(
                          value: slice.value,
                          color: slice.color,
                          radius: sectionRadius,
                          showTitle: false,
                        ),
                    ],
                  ),
                  duration: disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 250),
                ),
                if (hasCenter)
                  Center(
                    child: SizedBox(
                      width: centerSpace * 1.7,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleSmall.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Заголовок диаграммы для текстовой альтернативы (screen-reader).
String appPieChartSummary(String title, List<AppPieSlice> slices) {
  final parts = [
    for (final slice in slices)
      if (slice.percentText.isNotEmpty)
        '${slice.label} ${slice.percentText}'
      else
        slice.label,
  ];
  if (parts.isEmpty) return title;
  return '$title: ${parts.join(', ')}';
}
