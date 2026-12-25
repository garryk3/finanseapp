import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/uikit/app_entity_color.dart';
import 'package:finanseapp/uikit/app_pie_chart.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

Widget _app({
  required List<AppPieSlice> slices,
  String summary = 'Итоги по категориям',
  String? centerText,
  bool disableAnimations = false,
}) => shadcn.ShadcnApp(
  theme: AppShadcnTheme.light(),
  darkTheme: AppShadcnTheme.dark(),
  themeMode: shadcn.ThemeMode.light,
  builder: disableAnimations
      ? (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        )
      : null,
  home: Center(
    child: AppPieChart(
      slices: slices,
      centerText: centerText,
      accessibleSummary: summary,
    ),
  ),
);

void main() {
  final blue = parseEntityHexColor('#3366CC')!;
  final orange = parseEntityHexColor('#CC6633')!;
  final slices = [
    AppPieSlice(
      id: 1,
      label: 'Транспорт',
      value: 75,
      percentText: '75%',
      color: blue,
    ),
    AppPieSlice(
      id: 2,
      label: 'Продукты',
      value: 25,
      percentText: '25%',
      color: orange,
    ),
  ];

  testWidgets('29.5: кольцо без процентов на секторах, центр и разные цвета', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(slices: slices, centerText: 'Расходы', disableAnimations: true),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<PieChart>(find.byType(PieChart));
    final data = chart.data;
    expect(data.sections, hasLength(2));
    expect(data.sections.every((s) => !s.showTitle), isTrue);
    expect(data.sections.map((s) => s.value), [75, 25]);
    expect(data.sections.map((s) => s.color).toSet(), hasLength(2));
    expect(data.centerSpaceRadius, greaterThan(0));
    expect(find.text('Расходы'), findsOneWidget);
    expect(find.text('75%'), findsNothing);
    expect(find.text('25%'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('27.5: пустые и нулевые сектора скрывают диаграмму', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        slices: [
          AppPieSlice(
            id: 1,
            label: 'Пусто',
            value: 0,
            percentText: '0%',
            color: blue,
          ),
        ],
        disableAnimations: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PieChart), findsNothing);
  });

  testWidgets('27.5: текстовая альтернатива содержит категории и проценты', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        slices: slices,
        summary: appPieChartSummary('Итоги по категориям', slices),
        disableAnimations: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel('Итоги по категориям: Транспорт 75%, Продукты 25%'),
      findsOneWidget,
    );
    expect(appPieChartSummary('Заголовок', const []), 'Заголовок');
    handle.dispose();
  });
}
