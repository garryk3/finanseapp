// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/presentation/app_period_field.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_uikit/flutter_uikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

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

void main() {
  testWidgets('AppPeriodField: поле 36dp (24.2)', (tester) async {
    await tester.pumpWidget(
      testApp(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 360,
            child: AppPeriodField(
              label: 'Период',
              value: DateRange(
                start: LocalDate(2026, 12, 1),
                end: LocalDate(2026, 12, 15),
              ),
              today: LocalDate(2026, 12, 15),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      tester.getRect(find.byType(shadcn.Clickable)).height,
      closeTo(AppSpacing.controlHeight, 0.5),
    );
  });

  group('AppPeriodField (22.37)', () {
    testWidgets('показывает точный интервал; пресеты применяют и закрывают', (
      tester,
    ) async {
      DateRange? picked;
      await tester.pumpWidget(
        testApp(
          AppPeriodField(
            value: DateRange(
              start: LocalDate(2026, 12, 1),
              end: LocalDate(2026, 12, 15),
            ),
            today: LocalDate(2026, 12, 15),
            earliest: LocalDate(2026, 1, 5),
            onChanged: (range) => picked = range,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('01.12.2026–15.12.2026'), findsOneWidget);

      // Пресет «Год»: [1 января, сегодня], диалог закрывается.
      await tester.tap(find.text('01.12.2026–15.12.2026'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Год'), findsOneWidget);
      await tester.tap(find.text('Год'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(
        picked,
        DateRange(start: LocalDate(2026, 1, 1), end: LocalDate(2026, 12, 15)),
      );

      // Пресет «Всё время»: от первой записи, конец — сегодня.
      picked = null;
      await tester.pumpWidget(
        testApp(
          AppPeriodField(
            value: DateRange(
              start: LocalDate(2026, 12, 1),
              end: LocalDate(2026, 12, 15),
            ),
            today: LocalDate(2026, 12, 15),
            earliest: LocalDate(2026, 1, 5),
            onChanged: (range) => picked = range,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('01.12.2026–15.12.2026'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Всё время'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(
        picked,
        DateRange(start: LocalDate(2026, 1, 5), end: LocalDate(2026, 12, 15)),
      );
    });

    testWidgets('отмена календаря не меняет значение', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        testApp(
          AppPeriodField(
            value: DateRange(
              start: LocalDate(2026, 12, 1),
              end: LocalDate(2026, 12, 15),
            ),
            today: LocalDate(2026, 12, 15),
            onChanged: (_) => calls++,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('01.12.2026–15.12.2026'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Отмена'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(calls, 0);
      expect(find.text('01.12.2026–15.12.2026'), findsOneWidget);
    });

    testWidgets('узкий экран: диалог периода не обрезается (22.79)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 288,
              child: AppPeriodField(
                value: DateRange(
                  start: LocalDate(2026, 10, 6),
                  end: LocalDate(2026, 12, 21),
                ),
                today: LocalDate(2026, 12, 21),
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('06.10.2026–21.12.2026'));
      await tester.pump(const Duration(milliseconds: 600));

      expect(tester.takeException(), isNull);
      final dialog = tester.getRect(find.byType(AppDialog));
      expect(dialog.left, greaterThanOrEqualTo(0));
      expect(dialog.right, lessThanOrEqualTo(320));

      // Один месяц вместо двух: календарь целиком внутри диалога.
      final calendar = find.byType(shadcn.Calendar);
      expect(calendar, findsOneWidget);
      final calendarRect = tester.getRect(calendar);
      expect(calendarRect.left, greaterThanOrEqualTo(dialog.left));
      expect(calendarRect.right, lessThanOrEqualTo(dialog.right));

      // Все пресеты видны и не выходят за диалог (на узком — столбцом).
      for (final label in <String>['Месяц', 'Год', 'Всё время']) {
        final rect = tester.getRect(find.text(label));
        expect(rect.left, greaterThanOrEqualTo(dialog.left));
        expect(rect.right, lessThanOrEqualTo(dialog.right));
      }
    });

    testWidgets('широкий экран: два месяца целиком внутри диалога (22.79)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 968,
              child: AppPeriodField(
                value: DateRange(
                  start: LocalDate(2026, 10, 6),
                  end: LocalDate(2026, 12, 21),
                ),
                today: LocalDate(2026, 12, 21),
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('06.10.2026–21.12.2026'));
      await tester.pump(const Duration(milliseconds: 600));

      expect(tester.takeException(), isNull);
      final dialog = tester.getRect(find.byType(AppDialog));
      expect(dialog.right, lessThanOrEqualTo(1000));
      final calendars = find.byType(shadcn.Calendar);
      expect(calendars, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        final rect = tester.getRect(calendars.at(i));
        expect(rect.left, greaterThanOrEqualTo(dialog.left));
        expect(rect.right, lessThanOrEqualTo(dialog.right));
      }
    });

    testWidgets('диалог выравнивается левым краем по полю (22.50)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 200, top: 24),
              child: SizedBox(
                width: 300,
                child: AppPeriodField(
                  value: DateRange(
                    start: LocalDate(2026, 12, 1),
                    end: LocalDate(2026, 12, 15),
                  ),
                  today: LocalDate(2026, 12, 15),
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final fieldLeft = tester.getTopLeft(find.byType(AppPeriodField)).dx;
      expect(fieldLeft, closeTo(200, 1));

      await tester.tap(find.text('01.12.2026–15.12.2026'));
      await tester.pump(const Duration(milliseconds: 600));

      // Левый край диалога совпадает с левым краем поля, а не
      // центрируется по окну (22.50).
      final dialogLeft = tester.getTopLeft(find.byType(AppDialog)).dx;
      expect(dialogLeft, closeTo(fieldLeft, 1));
    });
  });
}
