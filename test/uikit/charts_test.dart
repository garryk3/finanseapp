// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_theme_tokens.dart';
import 'package:finanseapp/app/theme/chart_series_colors.dart';
import 'package:finanseapp/uikit/uikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as sc;

Widget testApp(Widget child, {bool dark = false}) {
  return shadcn.ShadcnApp(
    theme: AppShadcnTheme.light(),
    darkTheme: AppShadcnTheme.dark(),
    themeMode: dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
    localizationsDelegates: const [AppLocalizations.delegate],
    supportedLocales: const [Locale('ru')],
    home: shadcn.Scaffold(child: child),
  );
}

AppChartPoint point(double y, {String? label}) => AppChartPoint(
  x: DateTime(2026, 11, 1),
  y: y,
  label: label ?? 'нояб',
  valueText: '${y.toStringAsFixed(2)} ₽',
);

void main() {
  group('chart models', () {
    test('NaN/бесконечность отклоняются assert', () {
      expect(
        () => AppChartPoint(
          x: DateTime(2026),
          y: double.nan,
          label: 'x',
          valueText: 'x',
        ),
        throwsAssertionError,
      );
      expect(
        () => AppCashflowBarGroup(
          label: 'нояб',
          income: -1,
          expense: 0,
          incomeText: '0',
          expenseText: '0',
          netText: '0',
        ),
        throwsAssertionError,
      );
    });
  });

  group('AppLineChart', () {
    testWidgets('пустая серия и одна точка — без crash', (tester) async {
      await tester.pumpWidget(
        testApp(
          const SizedBox(
            height: 240,
            child: AppLineChart(
              series: <AppLineChartSeries>[],
              accessibleSummary: 'Нет данных за период.',
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(AppLineChart), findsOneWidget);

      await tester.pumpWidget(
        testApp(
          SizedBox(
            height: 240,
            child: AppLineChart(
              series: <AppLineChartSeries>[
                AppLineChartSeries(
                  id: 'netWorth',
                  label: 'Net worth',
                  colorKey: AppChartSeriesKey.netWorth,
                  points: <AppChartPoint>[point(100)],
                ),
              ],
              accessibleSummary: 'Net worth 100,00 ₽ на ноябрь 2026.',
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(AppLineChart), findsOneWidget);
    });

    testWidgets('tooltip точки у края не уходит за границу графика (22.38)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          SizedBox(
            height: 240,
            child: AppLineChart(
              series: <AppLineChartSeries>[
                AppLineChartSeries(
                  id: 'netWorth',
                  label: 'Net worth',
                  colorKey: AppChartSeriesKey.netWorth,
                  points: <AppChartPoint>[point(100), point(200)],
                ),
              ],
              accessibleSummary: 'Серия.',
            ),
          ),
        ),
      );
      await tester.pump();
      final tooltip = tester
          .widget<LineChart>(find.byType(LineChart))
          .data
          .lineTouchData
          .touchTooltipData;
      expect(tooltip.fitInsideHorizontally, isTrue);
      expect(tooltip.fitInsideVertically, isTrue);
    });

    testWidgets('accessibleSummary доступен в Semantics', (tester) async {
      await tester.pumpWidget(
        testApp(
          SizedBox(
            height: 240,
            child: AppLineChart(
              series: <AppLineChartSeries>[
                AppLineChartSeries(
                  id: 'netWorth',
                  label: 'Net worth',
                  colorKey: AppChartSeriesKey.netWorth,
                  points: <AppChartPoint>[point(1), point(2), point(3)],
                ),
              ],
              accessibleSummary: 'Net worth вырос с 1 до 3 за период.',
            ),
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('Net worth вырос с 1 до 3 за период.'),
        findsOneWidget,
      );
    });

    testWidgets('крайние подписи оси внутри границ графика (22.9)', (
      tester,
    ) async {
      final labels = <String>[
        '01.12.26',
        for (var i = 1; i <= 11; i++) '${i.toString().padLeft(2, '0')}.12',
        '13.12.26',
      ];
      await tester.pumpWidget(
        testApp(
          SizedBox(
            width: 320,
            height: 240,
            child: AppLineChart(
              series: <AppLineChartSeries>[
                AppLineChartSeries(
                  id: 'netWorth',
                  label: 'Net worth',
                  colorKey: AppChartSeriesKey.netWorth,
                  points: <AppChartPoint>[
                    for (var i = 0; i < labels.length; i++)
                      point(100 + i.toDouble(), label: labels[i]),
                  ],
                ),
              ],
              accessibleSummary: 'Динамика за период.',
            ),
          ),
        ),
      );
      await tester.pump();
      // fitInside замеряет ширину подписей пост-кадром и сдвигает их внутрь.
      await tester.pump();
      final chartRect = tester.getRect(find.byType(AppLineChart));
      final firstRect = tester.getRect(find.text(labels.first));
      final lastRect = tester.getRect(find.text(labels.last));
      expect(
        firstRect.left,
        greaterThanOrEqualTo(chartRect.left - 0.5),
        reason: 'первая подпись не должна выходить за левый край графика',
      );
      expect(
        lastRect.right,
        lessThanOrEqualTo(chartRect.right + 0.5),
        reason: 'последняя подпись не должна выходить за правый край графика',
      );
    });
  });

  group('AppCashflowChart', () {
    testWidgets('maxY покрывает больший столбец в обе стороны', (tester) async {
      Future<double> maxYFor(double income, double expense) async {
        await tester.pumpWidget(
          testApp(
            SizedBox(
              width: 320,
              height: 160,
              child: AppCashflowChart(
                groups: [
                  AppCashflowBarGroup(
                    label: '15–21.11',
                    income: income,
                    expense: expense,
                    incomeText: '$income €',
                    expenseText: '$expense €',
                    netText: '0,00 €',
                  ),
                ],
                accessibleSummary: 'Неделя.',
              ),
            ),
          ),
        );
        await tester.pump();
        return tester.widget<BarChart>(find.byType(BarChart)).data.maxY;
      }

      expect(await maxYFor(0.5, 1.0), closeTo(1.15, 1e-9));
      expect(await maxYFor(2.0, 0.5), closeTo(2.3, 1e-9));
    });

    testWidgets('tooltip высокого столбца внутри границ графика (22.38)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          SizedBox(
            height: 240,
            child: AppCashflowChart(
              groups: <AppCashflowBarGroup>[
                AppCashflowBarGroup(
                  label: '14.12',
                  income: 923434,
                  expense: 10000,
                  incomeText: '923 434,00 ₽',
                  expenseText: '10 000,00 ₽',
                  netText: '+913 434,00 ₽',
                ),
              ],
              accessibleSummary: '14 декабря.',
            ),
          ),
        ),
      );
      await tester.pump();
      final tooltip = tester
          .widget<BarChart>(find.byType(BarChart))
          .data
          .barTouchData
          .touchTooltipData;
      expect(tooltip.fitInsideHorizontally, isTrue);
      expect(tooltip.fitInsideVertically, isTrue);
    });

    testWidgets('320dp/1.3: подписи недель не пересекаются, последняя видна', (
      tester,
    ) async {
      const labels = [
        '01–07.11',
        '08–14.11',
        '15–21.11',
        '22–28.11',
        '29–30.11',
      ];
      Future<void> pump(double width, double scale) async {
        await tester.pumpWidget(
          testApp(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              // Align: shadcn-Scaffold растягивает SizedBox под поверхность.
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  height: 160,
                  child: AppCashflowChart(
                    groups: [
                      for (final label in labels)
                        AppCashflowBarGroup(
                          label: label,
                          income: 1,
                          expense: 0.5,
                          incomeText: '1,00 €',
                          expenseText: '0,50 €',
                          netText: '0,50 €',
                        ),
                    ],
                    accessibleSummary: '5 недель.',
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
      }

      await pump(234, 1.3);
      final data = tester.widget<BarChart>(find.byType(BarChart)).data;
      expect(
        data.titlesData.bottomTitles.sideTitles.reservedSize,
        greaterThan(28),
      );
      final visible = [
        for (final label in labels)
          if (find.text(label).evaluate().isNotEmpty) label,
      ];
      expect(visible.length, greaterThanOrEqualTo(2));
      // 25.3: ширина слота считается по подписи, поэтому при скролле
      // подписи не пропадают и не пересекаются; последняя всегда видна.
      expect(visible.last, labels.last);
      final rects = [
        for (final label in visible) tester.getRect(find.text(label)),
      ]..sort((left, right) => left.left.compareTo(right.left));
      for (var i = 1; i < rects.length; i++) {
        expect(rects[i].left, greaterThanOrEqualTo(rects[i - 1].right - 0.5));
      }

      await pump(1000, 1);
      for (final label in labels) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('группы рендерятся, summary доступен', (tester) async {
      await tester.pumpWidget(
        testApp(
          SizedBox(
            height: 240,
            child: AppCashflowChart(
              groups: <AppCashflowBarGroup>[
                AppCashflowBarGroup(
                  label: 'окт',
                  income: 150,
                  expense: 90,
                  incomeText: '150 000,00 ₽',
                  expenseText: '90 000,00 ₽',
                  netText: '+60 000,00 ₽',
                ),
                AppCashflowBarGroup(
                  label: 'нояб',
                  income: 0,
                  expense: 0,
                  incomeText: '0,00 ₽',
                  expenseText: '0,00 ₽',
                  netText: '0,00 ₽',
                ),
              ],
              accessibleSummary: 'Октябрь: доход 150, расход 90. Ноябрь: нули.',
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(AppCashflowChart), findsOneWidget);
      expect(
        find.bySemanticsLabel('Октябрь: доход 150, расход 90. Ноябрь: нули.'),
        findsOneWidget,
      );
    });

    testWidgets('много групп в узкой ширине — горизонтальный скролл', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          SizedBox(
            width: 320,
            height: 240,
            child: AppCashflowChart(
              groups: [
                for (var i = 0; i < 30; i++)
                  AppCashflowBarGroup(
                    label: '$i',
                    income: 100,
                    expense: 50,
                    incomeText: '100,00 ₽',
                    expenseText: '50,00 ₽',
                    netText: '50,00 ₽',
                  ),
              ],
              accessibleSummary: '30 периодов.',
            ),
          ),
        ),
      );
      await tester.pump();

      final scroll = tester.widgetList<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      expect(
        scroll.any((widget) => widget.scrollDirection == Axis.horizontal),
        isTrue,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox &&
              widget.width != null &&
              widget.width! >= 30 * 24,
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      '25.3: 12 коротких месяцев компактнее полных и не перекрываются',
      (tester) async {
        const shortLabels = [
          'Янв',
          'Фев',
          'Мар',
          'Апр',
          'Май',
          'Июн',
          'Июл',
          'Авг',
          'Сен',
          'Окт',
          'Ноя',
          'Дек',
        ];
        const fullLabels = [
          'Январь',
          'Февраль',
          'Март',
          'Апрель',
          'Май',
          'Июнь',
          'Июль',
          'Август',
          'Сентябрь',
          'Октябрь',
          'Ноябрь',
          'Декабрь',
        ];

        Future<double> pumpChart(List<String> labels, double width) async {
          await tester.pumpWidget(
            testApp(
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  height: 140,
                  child: AppCashflowChart(
                    groups: [
                      for (final label in labels)
                        AppCashflowBarGroup(
                          label: label,
                          income: 100,
                          expense: 50,
                          incomeText: '100,00 ₽',
                          expenseText: '50,00 ₽',
                          netText: '50,00 ₽',
                        ),
                    ],
                    accessibleSummary: '12 месяцев.',
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
          final bar = find.descendant(
            of: find.byType(AppCashflowChart),
            matching: find.byType(BarChart),
          );
          return tester.getSize(bar).width;
        }

        final shortWidth = await pumpChart(shortLabels, 302);
        final rects = [
          for (final label in shortLabels) tester.getRect(find.text(label)),
        ];
        for (var i = 1; i < rects.length; i++) {
          expect(
            rects[i].left,
            greaterThanOrEqualTo(rects[i - 1].right - 0.5),
            reason: 'подписи ${shortLabels[i - 1]} и ${shortLabels[i]}',
          );
        }
        // Короткие подписи заметно компактнее полных при той же ширине.
        final fullWidth = await pumpChart(fullLabels, 302);
        expect(shortWidth, lessThan(fullWidth));

        // На достаточной ширине все 12 коротких подписей помещаются без
        // горизонтального скролла (в тестовом Ahem-шрифте ширина глифа
        // равна fontSize, на реальном пропорциональном шрифте уже).
        await pumpChart(shortLabels, 640);
        expect(
          find.descendant(
            of: find.byType(AppCashflowChart),
            matching: find.byType(SingleChildScrollView),
          ),
          findsNothing,
        );
        for (final label in shortLabels) {
          expect(find.text(label), findsOneWidget, reason: label);
        }
      },
    );
  });

  group('AppChartFrame', () {
    testWidgets('canvas исключён из Semantics, summary — нет', (tester) async {
      await tester.pumpWidget(
        testApp(
          const AppChartFrame(
            title: 'Динамика',
            subtitle: 'Net worth, ₽',
            accessibleSummary: 'Последнее значение 1 234,00 ₽.',
            child: SizedBox.expand(),
          ),
        ),
      );
      final semantics = tester.getSemantics(find.byType(AppChartFrame));
      expect(semantics.label, contains('Динамика'));
      expect(semantics.label, contains('Последнее значение 1 234,00 ₽'));
    });
  });

  group('AppChartLegend', () {
    testWidgets('переносится при 320dp без overflow', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        testApp(
          const AppChartLegend(
            items: <AppChartLegendItem>[
              AppChartLegendItem(
                label: 'Очень длинная подпись серии номер один для переноса',
                colorKey: AppChartSeriesKey.income,
              ),
              AppChartLegendItem(
                label: 'Очень длинная подпись серии номер два для переноса',
                colorKey: AppChartSeriesKey.expense,
                dashed: true,
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      // RenderFlex overflow попадает в binding и всплывает через takeException.
      expect(tester.takeException(), isNull);
    });
  });

  group('theme foundations', () {
    testWidgets('semantic colors доступны на light/dark и lerp не null', (
      tester,
    ) async {
      for (final shadcnTheme in <sc.ThemeData>[
        AppShadcnTheme.light(),
        AppShadcnTheme.dark(),
      ]) {
        await tester.pumpWidget(
          sc.Theme(data: shadcnTheme, child: const SizedBox.shrink()),
        );
        final context = tester.element(find.byType(SizedBox));
        final tokens = AppThemeTokens.of(context);
        final semantic = AppSemanticColors.of(context);
        expect(semantic.expense, tokens.colorScheme.tertiary);
        expect(semantic.income, tokens.colorScheme.primary);
        expect(semantic.transfer, tokens.colorScheme.secondary);
        expect(semantic.lerp(semantic, 0.5), isNotNull);
      }
    });

    testWidgets('ChartSeriesColors.resolve маппит ключи серий', (tester) async {
      final theme = AppShadcnTheme.light();
      final tokens = AppThemeTokens.fromShadcn(theme);
      final semantic = AppSemanticColors.fromScheme(tokens.colorScheme);
      await tester.pumpWidget(
        sc.Theme(
          data: theme,
          child: Builder(
            builder: (context) {
              expect(
                ChartSeriesColors.resolve(context, AppChartSeriesKey.netWorth),
                tokens.colorScheme.primary,
              );
              expect(
                ChartSeriesColors.resolve(context, AppChartSeriesKey.income),
                semantic.income,
              );
              expect(
                ChartSeriesColors.resolve(context, AppChartSeriesKey.expense),
                semantic.expense,
              );
              expect(
                ChartSeriesColors.resolve(context, AppChartSeriesKey.assets),
                tokens.colorScheme.secondary,
              );
              expect(
                ChartSeriesColors.resolve(context, AppChartSeriesKey.goals),
                tokens.colorScheme.tertiary,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });
  });
}
