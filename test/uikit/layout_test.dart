// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/uikit/uikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:material_ui/material_ui.dart';
// uikit использует shadcn-классы Row/Column/Expanded — предикаты ищут их.
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

Widget testApp(
  Widget child, {
  bool dark = false,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return shadcn.ShadcnApp(
    theme: AppShadcnTheme.light(),
    darkTheme: AppShadcnTheme.dark(),
    themeMode: dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
    localizationsDelegates: const [AppLocalizations.delegate],
    supportedLocales: const [Locale('ru')],
    home: MediaQuery(
      data: MediaQueryData(textScaler: textScaler),
      child: shadcn.Scaffold(child: child),
    ),
  );
}

void main() {
  group('AppAdaptiveGrid', () {
    Widget grid(double width, {int maxColumns = 2, double? maxWidth}) {
      return testApp(
        // Align: shadcn-Scaffold даёт ребёнку tight-constraints на весь
        // экран, и SizedBox без Align растягивается под поверхность.
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            height: 800,
            child: AppAdaptiveGrid(
              maxColumns: maxColumns,
              maxWidth: maxWidth ?? AppSpacing.contentMaxWidth,
              children: const <Widget>[
                SizedBox(key: Key('c1'), height: 100),
                SizedBox(key: Key('c2'), height: 100),
                SizedBox(key: Key('c3'), height: 100),
              ],
            ),
          ),
        ),
      );
    }

    testWidgets('599dp — одна колонка', (tester) async {
      await tester.pumpWidget(grid(599));
      final colFinder = find.byWidgetPredicate(
        (w) =>
            w is shadcn.Column &&
            w.children.any((c) => c.key == const Key('c1')),
      );
      expect(colFinder, findsOneWidget);
      final rowFinder = find.byWidgetPredicate(
        (w) =>
            w is shadcn.Row && w.children.any((c) => c.key == const Key('c1')),
      );
      expect(rowFinder, findsNothing);
    });

    testWidgets('600dp и 1100dp (fold/планшет) — две колонки', (tester) async {
      for (final width in <double>[600, 1100]) {
        await tester.pumpWidget(grid(width));
        final rowFinder = find.byWidgetPredicate(
          (w) =>
              w is shadcn.Row &&
              w.children.any(
                (c) => c is shadcn.Expanded && c.child.key == const Key('c1'),
              ),
        );
        expect(rowFinder, findsOneWidget, reason: 'width=$width');
      }
    });

    testWidgets('maxColumns: 1 — одна колонка даже на широком экране (формы)', (
      tester,
    ) async {
      await tester.pumpWidget(grid(1100, maxColumns: 1));
      final colFinder = find.byWidgetPredicate(
        (w) =>
            w is shadcn.Column &&
            w.children.any((c) => c.key == const Key('c1')),
      );
      expect(colFinder, findsOneWidget);
      final rowFinder = find.byWidgetPredicate(
        (w) =>
            w is shadcn.Row && w.children.any((c) => c.key == const Key('c1')),
      );
      expect(rowFinder, findsNothing);
    });

    testWidgets('контент центрируется с ограничением maxWidth', (tester) async {
      await tester.pumpWidget(grid(1600, maxWidth: 1200));
      final constrained = find.byWidgetPredicate(
        (w) => w is ConstrainedBox && w.constraints.maxWidth == 1200,
      );
      expect(constrained, findsOneWidget);
    });

    testWidgets('320dp + font scale 1.3 + длинный текст — без overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const SizedBox(
            width: 320,
            height: 640,
            child: AppAdaptiveGrid(
              children: <Widget>[
                AppSummaryCard(
                  title:
                      'Очень длинное название финансовой операции, которое '
                      'должно полностью переноситься без обрезки',
                  value: '−123 456 789 012,34 ₽',
                ),
                AppGoalCard(
                  name: 'Очень длинное название финансовой цели для переноса',
                  progressText: '75 000,50 ₽',
                  targetText: '1 000 000,00 ₽',
                  ratio: 0.075,
                ),
              ],
            ),
          ),
          textScaler: const TextScaler.linear(1.3),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
