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

/// Круговая диаграмма долей категорий с процентами на секторах (27.5).
///
/// Только presentation: доли и проценты приходят из feature-слоя, цвета
/// секторов совпадают с цветами строк списка категорий. Canvas исключён из
/// Semantics — [accessibleSummary] содержит текстовую альтернативу.
class AppPieChart extends StatelessWidget {
  const AppPieChart({
    super.key,
    required this.slices,
    required this.accessibleSummary,
    this.size = 180,
  });

  final List<AppPieSlice> slices;
  final String accessibleSummary;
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
    return Semantics(
      label: accessibleSummary,
      child: ExcludeSemantics(
        child: Center(
          child: SizedBox(
            width: size,
            height: size,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 0,
                startDegreeOffset: -90,
                sections: [
                  for (final slice in visible)
                    PieChartSectionData(
                      value: slice.value,
                      color: slice.color,
                      radius: radius,
                      showTitle: slice.percentText.isNotEmpty,
                      title: slice.percentText,
                      titlePositionPercentageOffset: 0.55,
                      titleStyle: theme.textTheme.labelSmall.copyWith(
                        color: slice.color.computeLuminance() > 0.5
                            ? const Color(0xFF000000)
                            : const Color(0xFFFFFFFF),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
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
