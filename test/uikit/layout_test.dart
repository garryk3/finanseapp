// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/uikit/uikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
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

/// Минимальный попап-маршрут над страницей (как anchored popup 22.13):
/// сам по себе Navigator.canPop() делает true даже над корнем ветки.
class _TestPopupRoute extends PopupRoute<void> {
  @override
  bool get barrierDismissible => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return const Align(
      alignment: Alignment.bottomCenter,
      child: AppText('Попап'),
    );
  }
}

/// Записывает вызовы paintChild — проверка, что RenderObject реально
/// рисует детей, а не только лейаутит их (регрессия 22.28).
class _RecordingPaintingContext extends PaintingContext {
  _RecordingPaintingContext()
    : super(ContainerLayer(), const Rect.fromLTWH(0, 0, 800, 900));

  final List<RenderObject> paintedChildren = <RenderObject>[];

  @override
  void paintChild(RenderObject child, Offset offset) {
    paintedChildren.add(child);
  }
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

  group('AppNavigationBar (22.14)', () {
    testWidgets('пункты распределены равномерно по ширине бара', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 400,
              child: AppNavigationBar(
                destinations: const [
                  AppNavigationDestination(
                    label: 'А',
                    icon: shadcn.LucideIcons.house,
                  ),
                  AppNavigationDestination(
                    label: 'Б',
                    icon: shadcn.LucideIcons.settings,
                  ),
                  AppNavigationDestination(
                    label: 'В',
                    icon: shadcn.LucideIcons.star,
                  ),
                  AppNavigationDestination(
                    label: 'Г',
                    icon: shadcn.LucideIcons.user,
                  ),
                  AppNavigationDestination(
                    label: 'Д',
                    icon: shadcn.LucideIcons.ellipsis,
                  ),
                ],
                selectedIndex: 0,
                onDestinationSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final items = find.descendant(
        of: find.byType(AppNavigationBar),
        matching: find.byType(shadcn.NavigationItem),
      );
      expect(items, findsNWidgets(5));
      final rects = [for (var i = 0; i < 5; i++) tester.getRect(items.at(i))];
      // Равные слоты (23.6): ширина и шаг центров одинаковы у всех пунктов.
      for (var i = 1; i < rects.length; i++) {
        expect(rects[i].width, closeTo(rects.first.width, 0.5));
        expect(
          rects[i].center.dx - rects[i - 1].center.dx,
          closeTo(rects.first.width, 0.5),
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '360dp/1.3: выбор любого пункта не меняет Rect пунктов (23.6)',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        const labels = ['Главная', 'Операции', 'Активы', 'Цели', 'Ещё'];
        var selected = 0;
        late StateSetter setHostState;
        await tester.pumpWidget(
          testApp(
            StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: 360,
                    child: AppNavigationBar(
                      destinations: [
                        for (var i = 0; i < labels.length; i++)
                          AppNavigationDestination(
                            label: labels[i],
                            icon: shadcn.LucideIcons.house,
                          ),
                      ],
                      selectedIndex: selected,
                      onDestinationSelected: (index) =>
                          setState(() => selected = index),
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final items = find.descendant(
          of: find.byType(AppNavigationBar),
          matching: find.byType(shadcn.NavigationItem),
        );
        expect(items, findsNWidgets(5));
        final before = [
          for (var i = 0; i < 5; i++) tester.getRect(items.at(i)),
        ];
        for (var i = 0; i < labels.length; i++) {
          // 24.1: подписей нет, название — в tooltip/Semantics.
          expect(
            find.descendant(
              of: find.byType(AppNavigationBar),
              matching: find.text(labels[i]),
            ),
            findsNothing,
            reason: labels[i],
          );
          expect(find.byTooltip(labels[i]), findsOneWidget, reason: labels[i]);
          await tester.tap(items.at(i));
          await tester.pump();
          expect(selected, i);
          for (var j = 0; j < 5; j++) {
            final rect = tester.getRect(items.at(j));
            expect(rect.left, closeTo(before[j].left, 0.5), reason: labels[j]);
            expect(rect.top, closeTo(before[j].top, 0.5), reason: labels[j]);
            expect(
              rect.width,
              closeTo(before[j].width, 0.5),
              reason: labels[j],
            );
            expect(
              rect.height,
              closeTo(before[j].height, 0.5),
              reason: labels[j],
            );
          }
          expect(tester.takeException(), isNull);
        }
        // Хост реально перестроился (setState не потерялся).
        setHostState(() {});
        await tester.pump();
        expect(selected, labels.length - 1);
      },
    );
  });

  group('AppMasonryGrid (22.17)', () {
    Widget box(String key, double height) =>
        SizedBox(key: Key(key), height: height);

    testWidgets('expanded: третий блок встаёт под короткий, без пустоты', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          AppMasonryGrid(
            children: [box('a', 300), box('b', 100), box('c', 100)],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final a = tester.getTopLeft(find.byKey(const Key('a')));
      final b = tester.getTopLeft(find.byKey(const Key('b')));
      final c = tester.getTopLeft(find.byKey(const Key('c')));
      // Первый ряд: два столбца от верха.
      expect(b.dy, a.dy);
      expect(b.dx, greaterThan(a.dx));
      // Третий блок — под коротким (высота 100 + gap), не под высоким (300):
      // построчная сетка оставила бы здесь пустоту до 300.
      expect(c.dx, b.dx);
      expect(c.dy - a.dy, lessThan(300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('compact: одна колонка в порядке списка', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          AppMasonryGrid(
            children: [box('a', 300), box('b', 100), box('c', 100)],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final a = tester.getTopLeft(find.byKey(const Key('a')));
      final b = tester.getTopLeft(find.byKey(const Key('b')));
      final c = tester.getTopLeft(find.byKey(const Key('c')));
      expect(b.dx, a.dx);
      expect(c.dx, a.dx);
      expect(b.dy - a.dy, 300 + AppSpacing.sm);
      expect(c.dy - b.dy, 100 + AppSpacing.sm);
      expect(tester.takeException(), isNull);
    });

    testWidgets('порядок элементов (TalkBack) не меняется', (tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          AppMasonryGrid(
            children: [box('a', 300), box('b', 100), box('c', 100)],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final order = find
          .byType(SizedBox)
          .evaluate()
          .map((e) => (e.widget as SizedBox).key)
          .whereType<Key>()
          .map((k) => (k as ValueKey).value)
          .toList();
      expect(order, ['a', 'b', 'c']);
    });

    testWidgets('дети отрисовываются: paint вызывает defaultPaint (22.28)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(AppMasonryGrid(children: [box('a', 100), box('b', 100)])),
      );
      await tester.pump();

      // RenderObject сетки — предок ребёнка по дереву рендера.
      RenderObject? masonry;
      RenderObject? node = tester.renderObject(find.byKey(const Key('a')));
      while (node != null) {
        if (node.runtimeType.toString() == '_RenderMasonryGrid') {
          masonry = node;
          break;
        }
        node = node.parent;
      }
      expect(masonry, isNotNull, reason: 'RenderObject сетки не найден');

      final context = _RecordingPaintingContext();
      masonry!.paint(context, Offset.zero);
      expect(context.paintedChildren, hasLength(2));
    });
  });

  group('AppBreadcrumbs (22.14)', () {
    testWidgets('предок кликабелен, текущий пункт виден и не ведёт никуда', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        testApp(
          AppTopAppBar(
            title: 'Вклад',
            breadcrumbs: [
              AppBreadcrumbItem(label: 'Активы', onTap: () => tapped = true),
              const AppBreadcrumbItem(label: 'Вклад'),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Активы'), findsOneWidget);
      expect(find.byType(AppBreadcrumbs), findsOneWidget);

      await tester.tap(find.text('Активы'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('стрелка на уровне заголовка, крошки над ними (22.42)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          AppTopAppBar(
            title: 'Вклад',
            leading: const SizedBox(
              key: ValueKey('back'),
              width: 48,
              height: 48,
            ),
            breadcrumbs: const [
              AppBreadcrumbItem(label: 'Активы'),
              AppBreadcrumbItem(label: 'Вклад'),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final backCenter = tester.getCenter(find.byKey(const ValueKey('back')));
      final titleCenter = tester.getCenter(find.text('Вклад').last);
      // Стрелка и заголовок — одна строка: центры по Y совпадают.
      expect(backCenter.dy, closeTo(titleCenter.dy, 1));
      // Крошки — строго выше строки заголовка.
      final crumbsBottom = tester.getRect(find.byType(AppBreadcrumbs)).bottom;
      expect(crumbsBottom, lessThanOrEqualTo(titleCenter.dy));
      expect(tester.takeException(), isNull);
    });

    testWidgets('заголовок центрируется в строке шапки (23.10)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          const AppTopAppBar(
            title: 'Инвестиция',
            leading: SizedBox(width: 48, height: 48),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final title = tester.widget<AppText>(
        find.ancestor(
          of: find.text('Инвестиция'),
          matching: find.byType(AppText),
        ),
      );
      expect(title.textAlign, TextAlign.center);
      // Центр текста — центр полной ширины экрана (400), а не остатка
      // после стрелки «назад» (23.10).
      final center = tester.getCenter(find.text('Инвестиция'));
      expect(center.dx, closeTo(400, 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '23.10: pushed с 0/1/2 actions и large — заголовок по центру экрана',
      (tester) async {
        tester.view.physicalSize = const Size(800, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        const leading = SizedBox(key: ValueKey('back'), width: 48, height: 48);
        const action1 = SizedBox(key: ValueKey('a1'), width: 48, height: 48);
        const action2 = SizedBox(key: ValueKey('a2'), width: 48, height: 48);
        final variants = <({String name, AppTopAppBar bar})>[
          (
            name: 'pushed-0',
            bar: const AppTopAppBar(title: 'Счёт', leading: leading),
          ),
          (
            name: 'pushed-1',
            bar: const AppTopAppBar(
              title: 'Счёт',
              leading: leading,
              actions: [action1],
            ),
          ),
          (
            name: 'pushed-2',
            bar: const AppTopAppBar(
              title: 'Счёт',
              leading: leading,
              actions: [action1, action2],
            ),
          ),
          (
            name: 'root-2',
            bar: const AppTopAppBar(
              title: 'Главная',
              actions: [action1, action2],
            ),
          ),
          (
            name: 'large-2',
            bar: const AppTopAppBar(
              title: 'Аналитика',
              leading: leading,
              actions: [action1, action2],
              large: true,
            ),
          ),
        ];
        for (final variant in variants) {
          await tester.pumpWidget(testApp(variant.bar));
          await tester.pump(const Duration(milliseconds: 300));

          final titleRect = tester.getRect(find.text(variant.bar.title));
          expect(titleRect.center.dx, closeTo(400, 1), reason: variant.name);
          final back = find.byKey(const ValueKey('back'));
          if (back.evaluate().isNotEmpty) {
            final backRect = tester.getRect(back);
            expect(
              titleRect.left,
              greaterThanOrEqualTo(backRect.right),
              reason: variant.name,
            );
          }
          final a1 = find.byKey(const ValueKey('a1'));
          if (a1.evaluate().isNotEmpty) {
            expect(
              titleRect.right,
              lessThanOrEqualTo(tester.getRect(a1).left),
              reason: variant.name,
            );
          }
          expect(tester.takeException(), isNull, reason: variant.name);
        }
      },
    );

    testWidgets(
      '23.10: длинный заголовок со стрелкой и действиями не заходит под них',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        const longTitle = 'Очень длинное название экрана для проверки';
        await tester.pumpWidget(
          testApp(
            const AppTopAppBar(
              title: longTitle,
              leading: SizedBox(key: ValueKey('back'), width: 48, height: 48),
              actions: [
                SizedBox(key: ValueKey('a1'), width: 48, height: 48),
                SizedBox(key: ValueKey('a2'), width: 48, height: 48),
              ],
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        final titleRect = tester.getRect(find.text(longTitle));
        final backRect = tester.getRect(find.byKey(const ValueKey('back')));
        final a2Rect = tester.getRect(find.byKey(const ValueKey('a2')));
        expect(titleRect.left, greaterThanOrEqualTo(backRect.right));
        expect(titleRect.right, lessThanOrEqualTo(a2Rect.left));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('длинное имя текущего пункта обрезается на 320dp (22.29)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      const longName = 'Мой очень длинный счёт для вкладов и накоплений';
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(
          AppTopAppBar(
            title: 'Счёт',
            breadcrumbs: [
              AppBreadcrumbItem(label: 'Активы', onTap: () {}),
              const AppBreadcrumbItem(label: longName),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(AppBreadcrumbs)).width,
        lessThanOrEqualTo(320),
      );
      // Видимо — обрезанная подпись, в семантике — полное имя.
      expect(find.bySemanticsLabel(longName), findsOneWidget);
      // Тап-цель предка — не ниже 48dp.
      final ancestor = find.ancestor(
        of: find.text('Активы'),
        matching: find.byType(shadcn.Clickable),
      );
      expect(
        tester.getSize(ancestor).height,
        greaterThanOrEqualTo(AppSpacing.minTouchTarget),
      );
      semantics.dispose();
    });

    testWidgets(
      'длинный промежуточный пункт крошек обрезается на 320dp (22.80)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        const longAncestor =
            'Очень длинное название раздела для проверки переполнения крошек';
        await tester.pumpWidget(
          testApp(
            AppTopAppBar(
              title: 'Экран',
              breadcrumbs: [
                AppBreadcrumbItem(label: longAncestor, onTap: () {}),
                const AppBreadcrumbItem(label: 'Изменить'),
              ],
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.text('Изменить')).right,
          lessThanOrEqualTo(320),
        );
      },
    );

    testWidgets('без breadcrumbs шапка не показывает крошки', (tester) async {
      await tester.pumpWidget(testApp(const AppTopAppBar(title: 'Главная')));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(AppBreadcrumbs), findsNothing);
      expect(find.text('Главная'), findsOneWidget);
    });

    testWidgets(
      'заголовок таб-экрана с действием справа — по центру экрана (22.66)',
      (tester) async {
        tester.view.physicalSize = const Size(420, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          testApp(
            const AppTopAppBar(
              title: 'Главная',
              actions: [SizedBox(width: 48, height: 48)],
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // Равные слоты слева/справа: центр заголовка — центр экрана,
        // действие справа не сдвигает заголовок влево.
        final titleCenter = tester.getCenter(find.text('Главная'));
        expect(titleCenter.dx, closeTo(210, 1));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'стрелка по глубине: корень без стрелки, вторая страница — со стрелкой (22.46)',
      (tester) async {
        await tester.pumpWidget(
          shadcn.ShadcnApp(
            theme: AppShadcnTheme.light(),
            darkTheme: AppShadcnTheme.dark(),
            themeMode: shadcn.ThemeMode.light,
            localizationsDelegates: const [AppLocalizations.delegate],
            supportedLocales: const [Locale('ru')],
            home: Builder(
              builder: (context) => Column(
                children: [
                  const AppTopAppBar(title: 'Корень'),
                  AppButton(
                    label: 'push',
                    onPressed: () => Navigator.of(context).push(
                      PageRouteBuilder<void>(
                        pageBuilder: (_, _, _) =>
                            const AppTopAppBar(title: 'Вторая'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // L1 (корень): стрелки «назад» нет.
        expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsNothing);

        await tester.tap(find.text('push'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 500));

        // L2: стрелка есть и возвращает на корень.
        expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsOneWidget);
        await tester.tap(find.byIcon(shadcn.LucideIcons.arrowLeft));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Корень'), findsOneWidget);
      },
    );

    testWidgets('без Navigator выше по дереву шапка не падает (лок-скрин)', (
      tester,
    ) async {
      // Репродукция реальной топологии: лок-скрин живёт в `builder` у
      // ShadcnApp — выше Navigator. `Navigator.of` здесь бросал null-check.
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          builder: (context, child) =>
              const AppTopAppBar(title: 'Защищённый экран'),
          home: const SizedBox.shrink(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Защищённый экран'), findsOneWidget);
      expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'попап над корневой страницей не добавляет стрелку «назад» и не двигает заголовок (22.44)',
      (tester) async {
        Widget host() => testApp(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Без const: новый экземпляр виджета при host() — иначе
              // идентичный виджет не перестраивает элемент шапки.
              AppTopAppBar(title: 'Операции'),
              Builder(
                builder: (context) => GestureDetector(
                  onTap: () =>
                      Navigator.of(context).push<void>(_TestPopupRoute()),
                  child: const AppText('Открыть попап'),
                ),
              ),
            ],
          ),
        );
        await tester.pumpWidget(host());
        await tester.pump(const Duration(milliseconds: 300));

        final titleFinder = find.text('Операции', skipOffstage: false);
        final titleLeftBefore = tester.getTopLeft(titleFinder).dx;
        expect(
          find.byIcon(shadcn.LucideIcons.arrowLeft, skipOffstage: false),
          findsNothing,
        );

        await tester.tap(find.text('Открыть попап'));
        await tester.pumpAndSettle();
        // Перестройка страницы под попапом — как в приложении при
        // переходе маршрута/взаимодействиях нижележащего экрана.
        await tester.pumpWidget(host());
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Попап'), findsOneWidget);
        // Под попапом Navigator.canPop() — true, но страница по-прежнему
        // корень ветки: стрелки нет, заголовок не сдвинулся.
        expect(
          find.byIcon(shadcn.LucideIcons.arrowLeft, skipOffstage: false),
          findsNothing,
        );
        expect(tester.getTopLeft(titleFinder).dx, titleLeftBefore);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
