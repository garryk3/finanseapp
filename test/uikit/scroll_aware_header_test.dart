// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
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
      expect(find.text('Шапка'), findsOneWidget);
      final listBefore = tester.getRect(find.byType(ListView));

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.byType(AppScrollAwareHeader).hitTestable(), findsNothing);
      // 25.4: место под скрытую шапку резервируется — вьюпорт не меняется.
      expect(tester.getSize(find.byType(AppScrollAwareHeader)).height, 40);
      final listAfter = tester.getRect(find.byType(ListView));
      expect(listAfter.top, closeTo(listBefore.top, 0.5));
      expect(listAfter.height, closeTo(listBefore.height, 0.5));

      await tester.drag(find.byType(ListView), const Offset(0, 120));
      await tester.pumpAndSettle();
      expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);

      // У самого верха шапка видна даже после попытки скролла вниз от края.
      await tester.drag(find.byType(ListView), const Offset(0, 1000));
      await tester.pumpAndSettle();
      expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);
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
    expect(tester.getSize(find.byType(AppScrollAwareHeader)).height, 40);
  });

  testWidgets('24.9: AppScrollAwareArea управляет несколькими шапками', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        AppScrollAwareArea(
          builder: (context, scroll) => Column(
            children: <Widget>[
              AppScrollAwareHeader(
                controller: scroll,
                child: const SizedBox(height: 40, child: AppText('Табы')),
              ),
              AppScrollAwareHeader(
                controller: scroll,
                child: const SizedBox(height: 40, child: AppText('Фильтры')),
              ),
              Expanded(child: listWithRows()),
            ],
          ),
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    final headers = find.byType(AppScrollAwareHeader);
    expect(tester.getSize(headers.at(0)).height, 40);
    expect(tester.getSize(headers.at(1)).height, 40);
    // 25.4: высота полосы зарезервирована — список не прыгает и не
    // разворачивается на освободившееся место.
    final listRect = tester.getRect(find.byType(ListView));
    expect(listRect.top, closeTo(80, 0.5));
    expect(listRect.height, closeTo(600 - 80, 0.5));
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
}
