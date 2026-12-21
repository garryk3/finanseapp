// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:finanseapp/uikit/uikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';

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
  group('AppDialog', () {
    testWidgets('системный BACK закрывает диалог и возвращает null', (
      tester,
    ) async {
      Object? result = 'не вызывалось';
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (context) => AppButton(
              label: 'Открыть',
              onPressed: () async {
                result = await showAppDialog<String>(
                  context: context,
                  builder: (_) => const AppDialog(title: AppText('Заголовок')),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();
      expect(find.text('Заголовок'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Заголовок'), findsNothing);
      expect(result, isNull);
    });

    testWidgets('Navigator.pop внутри контента закрывает диалог, экран цел', (
      tester,
    ) async {
      String? result;
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (context) => AppButton(
              label: 'Открыть',
              onPressed: () async {
                result = await showAppDialog<String>(
                  context: context,
                  builder: (dialogContext) => AppDialog(
                    title: const AppText('Выбор'),
                    actions: <Widget>[
                      AppButton(
                        label: 'Да',
                        onPressed: () => Navigator.of(dialogContext).pop('да'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Да'));
      await tester.pumpAndSettle();

      expect(result, 'да');
      expect(find.text('Открыть'), findsOneWidget);
    });

    testWidgets('blocking-диалог не закрывается тапом по скриму', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (context) => AppButton(
              label: 'Открыть',
              onPressed: () => showAppDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => const AppDialog(title: AppText('Импорт')),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Импорт'), findsOneWidget);
    });

    testWidgets('scrollable контент не overflow при 320dp', (tester) async {
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (context) => AppButton(
              label: 'Открыть',
              onPressed: () => showAppDialog<void>(
                context: context,
                builder: (_) => AppDialog(
                  scrollable: true,
                  content: AppText(
                    List<String>.filled(
                      20,
                      'Строка данных, которая повторяется много раз, чтобы '
                      'проверить прокрутку длинного содержимого диалога.',
                    ).join('\n'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('AppPopupMenu', () {
    testWidgets('тап мимо меню закрывает его без выбора', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        testApp(
          AppPopupMenu<String>(
            tooltip: 'Действия',
            items: const <AppPopupMenuItem<String>>[
              AppPopupMenuItem<String>(value: 'edit', label: 'Изменить'),
            ],
            onSelected: (_) => calls++,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Действия'));
      await tester.pumpAndSettle();
      expect(find.text('Изменить'), findsOneWidget);

      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();

      expect(find.text('Изменить'), findsNothing);
      expect(calls, 0);
    });

    testWidgets('системный BACK закрывает меню без выбора', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        testApp(
          AppPopupMenu<String>(
            tooltip: 'Действия',
            items: const <AppPopupMenuItem<String>>[
              AppPopupMenuItem<String>(value: 'edit', label: 'Изменить'),
            ],
            onSelected: (_) => calls++,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Действия'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Изменить'), findsNothing);
      expect(calls, 0);
    });
  });

  group('AppBottomSheet', () {
    testWidgets('системный BACK закрывает шторку', (tester) async {
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (context) => AppButton(
              label: 'Открыть',
              onPressed: () => showAppBottomSheet<void>(
                context: context,
                builder: (_) =>
                    const AppBottomSheet(title: 'Счёт', child: AppText('Тело')),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();
      expect(find.text('Тело'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Тело'), findsNothing);
      expect(find.text('Открыть'), findsOneWidget);
    });

    testWidgets('свайп вниз за drag-handle закрывает шторку (22.80)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (context) => AppButton(
              label: 'Открыть',
              onPressed: () => showAppBottomSheet<void>(
                context: context,
                builder: (_) =>
                    const AppBottomSheet(title: 'Счёт', child: AppText('Тело')),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();
      expect(find.text('Тело'), findsOneWidget);

      final handle = find.byKey(const ValueKey<String>('appSheetDragHandle'));
      expect(handle, findsOneWidget);
      await tester.fling(handle, const Offset(0, 200), 1500);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Тело'), findsNothing);
    });

    testWidgets('не scroll-controlled шторка не выше 9/16 экрана', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (context) => AppButton(
              label: 'Открыть',
              onPressed: () => showAppBottomSheet<void>(
                context: context,
                isScrollControlled: false,
                builder: (_) => const AppBottomSheet(
                  child: SizedBox(
                    key: ValueKey<String>('content'),
                    height: 400,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();
      final height = tester
          .getSize(find.byKey(const ValueKey<String>('content')))
          .height;
      final screen = tester.getSize(find.byType(shadcn.Scaffold)).height;
      expect(height, lessThanOrEqualTo(screen * 9 / 16 + 1));
    });
  });

  group('AppTooltip', () {
    testWidgets('семантика и find.byTooltip видят подсказку', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(const AppTooltip(message: 'Удалить', child: AppText('×'))),
      );
      expect(find.byTooltip('Удалить'), findsOneWidget);
      handle.dispose();
    });
  });
}
