// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_scroll_aware_header.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

Widget testApp(Widget child, {bool reduceMotion = false}) {
  return shadcn.ShadcnApp(
    theme: AppShadcnTheme.light(),
    darkTheme: AppShadcnTheme.dark(),
    themeMode: shadcn.ThemeMode.light,
    localizationsDelegates: const [AppLocalizations.delegate],
    supportedLocales: const [Locale('ru')],
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: shadcn.Scaffold(child: child),
    ),
  );
}

Widget listWithRows() => AppListView(
  children: <Widget>[
    for (var i = 0; i < 40; i++)
      SizedBox(height: 56, child: AppText('Строка $i')),
  ],
);

void main() {
  testWidgets(
    '24.9: скролл вниз скрывает шапку, вверх возвращает; у верха видна',
    (tester) async {
      await tester.pumpWidget(
        testApp(
          AppScrollAwareSection(
            header: const SizedBox(height: 40, child: AppText('Шапка')),
            child: listWithRows(),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Шапка'), findsOneWidget);
      final listBefore = tester.getRect(find.byType(ListView));
      expect(listBefore.top, closeTo(0, 0.5));
      expect(listBefore.height, closeTo(600, 0.5));
      // Место шапки (26.5) — верхний отступ внутри скролла: первая строка
      // начинается под шапкой и уезжает вместе с контентом.
      final rowBefore = tester.getRect(find.text('Строка 0'));
      expect(rowBefore.top, closeTo(40, 1));

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.byType(AppScrollAwareHeader).hitTestable(), findsNothing);
      // Вьюпорт списка не меняется и не появляется фиксированная полоса:
      // список занимает всю высоту, а spacer уехал со скроллом.
      final listAfter = tester.getRect(find.byType(ListView));
      expect(listAfter.top, closeTo(0, 0.5));
      expect(listAfter.height, closeTo(600, 0.5));
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      final pixelsAfterDown = position.pixels;
      expect(pixelsAfterDown, greaterThan(250));
      // Spacer 40dp уехал выше вьюпорта: строки идут под шапкой.
      expect(tester.getRect(find.text('Строка 5')).top, lessThan(40));

      await tester.drag(find.byType(ListView), const Offset(0, 120));
      await tester.pumpAndSettle();
      expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);
      expect(
        tester.getRect(find.byType(AppScrollAwareHeader)).top,
        closeTo(0, 1),
      );
      expect(
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
        lessThan(pixelsAfterDown - 80),
      );

      // У самого верха шапка видна и spacer снова на месте.
      await tester.drag(find.byType(ListView), const Offset(0, 1000));
      await tester.pumpAndSettle();
      expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);
      expect(tester.getRect(find.text('Строка 0')).top, closeTo(40, 1));
    },
  );

  testWidgets('24.9: горизонтальный скролл не скрывает шапку', (tester) async {
    await tester.pumpWidget(
      testApp(
        AppScrollAwareSection(
          header: const SizedBox(height: 40, child: AppText('Шапка')),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 2000,
              height: 600,
              child: Row(
                children: <Widget>[
                  for (var i = 0; i < 20; i++)
                    SizedBox(width: 100, child: AppText('Чип $i')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);
  });

  testWidgets('24.9: forceVisible держит шапку при скролле вниз', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        AppScrollAwareSection(
          forceVisible: true,
          header: const SizedBox(height: 40, child: AppText('Шапка')),
          child: listWithRows(),
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);
  });

  testWidgets('24.9: скрытая шапка исключена из семантики и не ловит тапы', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      testApp(
        AppScrollAwareSection(
          header: GestureDetector(
            onTap: () => taps++,
            child: const SizedBox(height: 40, child: AppText('Шапка')),
          ),
          child: listWithRows(),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Шапка'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Шапка'), findsNothing);
    expect(find.byType(AppScrollAwareHeader).hitTestable(), findsNothing);
    handle.dispose();
  });

  testWidgets('24.9: disableAnimations — скрытие без анимации', (tester) async {
    await tester.pumpWidget(
      testApp(
        reduceMotion: true,
        AppScrollAwareSection(
          header: const SizedBox(height: 40, child: AppText('Шапка')),
          child: listWithRows(),
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(find.byType(AppScrollAwareHeader).hitTestable(), findsNothing);
    expect(tester.getRect(find.byType(ListView)).top, closeTo(0, 0.5));
  });

  testWidgets('26.5: AppScrollAwareArea управляет составной шапкой', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        AppScrollAwareSection(
          header: const Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(height: 40, child: AppText('Табы')),
              SizedBox(height: 40, child: AppText('Фильтры')),
            ],
          ),
          child: listWithRows(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.getRect(find.text('Строка 0')).top, closeTo(80, 1));

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.byType(AppScrollAwareHeader).hitTestable(), findsNothing);
    // Список занимает весь вьюпорт, spacer 80dp уехал вместе с контентом.
    final listRect = tester.getRect(find.byType(ListView));
    expect(listRect.top, closeTo(0, 0.5));
    expect(listRect.height, closeTo(600, 0.5));

    await tester.drag(find.byType(ListView), const Offset(0, 150));
    await tester.pumpAndSettle();
    expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);
    expect(AppSpacing.controlHeight, greaterThan(0));
  });
  testWidgets(
    '24.16: forceVisible игнорирует скролл и после снятия шапка видима',
    (tester) async {
      final force = ValueNotifier<bool>(true);
      addTearDown(force.dispose);
      await tester.pumpWidget(
        testApp(
          ValueListenableBuilder<bool>(
            valueListenable: force,
            builder: (context, forced, _) => AppScrollAwareSection(
              forceVisible: forced,
              header: const SizedBox(height: 40, child: AppText('Шапка')),
              child: listWithRows(),
            ),
          ),
        ),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);

      force.value = false;
      await tester.pumpAndSettle();
      expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);
      expect(tester.getSize(find.byType(AppScrollAwareHeader)).height, 40);
    },
  );

  testWidgets('26.5: изменение высоты шапки обновляет место в скролле', (
    tester,
  ) async {
    final expanded = ValueNotifier<bool>(false);
    addTearDown(expanded.dispose);
    await tester.pumpWidget(
      testApp(
        ValueListenableBuilder<bool>(
          valueListenable: expanded,
          builder: (context, open, _) => AppScrollAwareSection(
            header: SizedBox(
              height: open ? 100 : 40,
              child: const AppText('Шапка'),
            ),
            child: listWithRows(),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.getRect(find.text('Строка 0')).top, closeTo(40, 1));

    expanded.value = true;
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Строка 0')).top, closeTo(100, 1));
  });

  testWidgets('26.5: шапка непрозрачна, не-списочный child получает inset', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        AppScrollAwareSection(
          header: const SizedBox(height: 40, child: AppText('Шапка')),
          child: const AppScrollAwarePadded(
            child: SizedBox(key: ValueKey('state'), height: 200),
          ),
        ),
      ),
    );
    await tester.pump();
    final context = tester.element(find.byType(AppScrollAwareHeader));
    final surface = AppTheme.of(context).colorScheme.surface;
    final backgrounds = tester.widgetList<ColoredBox>(
      find.descendant(
        of: find.byType(AppScrollAwareHeader),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(backgrounds.any((box) => box.color == surface), isTrue);
    expect(tester.getRect(find.byKey(const ValueKey('state'))).top, 40);
  });
}
