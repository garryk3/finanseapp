// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/uikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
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
  test('компактные контролы 36dp (26.2)', () {
    expect(AppSpacing.controlHeight, 36);
    expect(AppSpacing.compactButtonHeight, 36);
  });

  group('AppButton', () {
    testWidgets('callback ровно один раз на tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(AppButton(label: 'Сохранить', onPressed: () => taps++)),
      );
      await tester.tap(find.text('Сохранить'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets(
      'визуальная высота 36dp, хит-зона 48dp и тап по полосе срабатывает (24.2)',
      (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          testApp(
            // Align снимает tight-высоту экрана: standalone-кнопка
            // сохраняет хит-зону 48dp, а не растягивается на весь экран.
            Align(
              alignment: Alignment.topCenter,
              child: AppButton(label: 'Сохранить', onPressed: () => taps++),
            ),
          ),
        );
        final outer = tester.getRect(find.byType(AppButton));
        expect(outer.height, AppSpacing.minTouchTarget);
        final visual = tester.getRect(find.byType(shadcn.PrimaryButton));
        expect(visual.height, closeTo(AppSpacing.compactButtonHeight, 0.5));
        expect(visual.center.dy, closeTo(outer.center.dy, 0.5));

        await tester.tap(find.text('Сохранить'));
        await tester.pump();
        expect(taps, 1);

        // Тап в верхнюю полосу хит-зоны (вне визуальной кнопки) тоже
        // запускает действие — цель остаётся 48dp.
        await tester.tapAt(Offset(outer.center.dx, outer.top + 2));
        await tester.pump();
        expect(taps, 2);
      },
    );

    testWidgets(
      '24.1.1: action-кнопки не уже 160dp, подпись по центру; text без минимума',
      (tester) async {
        for (final variant in <AppButtonVariant>[
          AppButtonVariant.filled,
          AppButtonVariant.tonal,
          AppButtonVariant.outlined,
          AppButtonVariant.destructive,
        ]) {
          await tester.pumpWidget(
            testApp(
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 300,
                  child: Wrap(
                    children: [
                      AppButton(
                        label: 'OK',
                        variant: variant,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          final visual = tester.getRect(
            find.descendant(
              of: find.byType(AppButton),
              matching: find.byType(shadcn.Button),
            ),
          );
          expect(visual.width, AppSpacing.buttonMinWidth, reason: '$variant');
          expect(visual.height, AppSpacing.compactButtonHeight);
          expect(
            tester.getCenter(find.text('OK')).dx,
            closeTo(visual.center.dx, 0.5),
            reason: '$variant: подпись по центру',
          );
        }

        // 24.15: в tight-контексте (Column stretch) кнопка заполняет ширину.
        await tester.pumpWidget(
          testApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [AppButton(label: 'OK', onPressed: () {})],
                ),
              ),
            ),
          ),
        );
        expect(
          tester
              .getRect(
                find.descendant(
                  of: find.byType(AppButton),
                  matching: find.byType(shadcn.Button),
                ),
              )
              .width,
          300,
        );

        // Text-навигация остаётся по содержимому.
        await tester.pumpWidget(
          testApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 300,
                child: Wrap(
                  children: [
                    AppButton(
                      label: 'OK',
                      variant: AppButtonVariant.text,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(
          tester
              .getRect(
                find.descendant(
                  of: find.byType(AppButton),
                  matching: find.byType(shadcn.Button),
                ),
              )
              .width,
          lessThan(AppSpacing.buttonMinWidth),
        );

        // Длинная подпись расширяет кнопку сверх минимума.
        await tester.pumpWidget(
          testApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 500,
                child: Wrap(
                  children: [
                    AppButton(
                      label: 'Очень длинная подпись кнопки действия',
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(
          tester
              .getRect(
                find.descendant(
                  of: find.byType(AppButton),
                  matching: find.byType(shadcn.Button),
                ),
              )
              .width,
          greaterThan(AppSpacing.buttonMinWidth),
        );
      },
    );

    testWidgets('disabled и pending не вызывают callback', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(AppButton(label: 'Сохранить', onPressed: () => taps++)),
      );
      await tester.tap(find.text('Сохранить'));
      await tester.pump();
      expect(taps, 1);

      await tester.pumpWidget(
        testApp(
          AppButton(label: 'Сохранить', pending: true, onPressed: () => taps++),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Сохранить'));
      await tester.pump();
      expect(taps, 1, reason: 'pending блокирует повторный callback');
      final semantics = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Сохранить')),
      );
      expect(semantics.value, 'Выполняется');
    });

    testWidgets(
      '25.2: AdaptiveScaling Android и шрифт 1.3 — подписи вариантов не обрезаются',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(() {
          debugDefaultTargetPlatformOverride = null;
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });
        for (final variant in <AppButtonVariant>[
          AppButtonVariant.filled,
          AppButtonVariant.tonal,
          AppButtonVariant.outlined,
          AppButtonVariant.text,
          AppButtonVariant.destructive,
        ]) {
          await tester.pumpWidget(
            testApp(
              Align(
                alignment: Alignment.topLeft,
                child: AppButton(
                  label: 'Сохранить',
                  variant: variant,
                  onPressed: () {},
                ),
              ),
            ),
          );
          await tester.pump();
          final button = find.byType(shadcn.Button);
          final buttonRect = tester.getRect(button);
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: button, matching: find.byType(RichText)).first,
          );
          final painter = TextPainter(
            text: paragraph.text,
            textDirection: paragraph.textDirection,
            textScaler: paragraph.textScaler,
            maxLines: paragraph.maxLines,
            textHeightBehavior: paragraph.textHeightBehavior,
          )..layout();
          addTearDown(painter.dispose);
          expect(
            paragraph.size.height,
            greaterThanOrEqualTo(painter.height - 0.5),
            reason: '$variant: RenderParagraph не вжат по высоте',
          );
          final labelRect = tester.getRect(find.text('Сохранить'));
          expect(
            labelRect.top,
            greaterThanOrEqualTo(buttonRect.top - 0.5),
            reason: '$variant: верх подписи внутри кнопки',
          );
          expect(
            labelRect.bottom,
            lessThanOrEqualTo(buttonRect.bottom + 0.5),
            reason: '$variant: низ подписи внутри кнопки',
          );
          expect(
            buttonRect.height,
            closeTo(AppSpacing.compactButtonHeight, 0.5),
            reason: '$variant: визуальная высота 36dp',
          );
        }
      },
    );

    testWidgets('destructive использует destructive-роль, filled — primary', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const Column(
            children: <Widget>[
              AppButton(
                label: 'Удалить',
                variant: AppButtonVariant.destructive,
              ),
              AppButton(label: 'Расход', variant: AppButtonVariant.filled),
            ],
          ),
        ),
      );
      expect(
        find.ancestor(
          of: find.text('Удалить'),
          matching: find.byType(shadcn.DestructiveButton),
        ),
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: find.text('Расход'),
          matching: find.byType(shadcn.PrimaryButton),
        ),
        findsOneWidget,
      );
    });

    testWidgets('tonal залит secondaryContainer и отличим от фона', (
      tester,
    ) async {
      // 22.9: после перехода на shadcn `tonal` совпадал с фоном карточки.
      await tester.pumpWidget(
        testApp(
          const AppButton(label: 'Доход', variant: AppButtonVariant.tonal),
        ),
      );
      final theme = AppTheme.of(tester.element(find.text('Доход')));
      final button = tester.widget<shadcn.Button>(
        find
            .ancestor(
              of: find.text('Доход'),
              matching: find.byType(shadcn.Button),
            )
            .first,
      );
      final decoration = button.style.decoration(
        tester.element(find.text('Доход')),
        <WidgetState>{},
      ) as BoxDecoration;
      expect(decoration.color, theme.colorScheme.secondaryContainer);
      expect(decoration.color, isNot(theme.colorScheme.surface));
    });
  });

  group('AppIconButton', () {
    testWidgets('tooltip доступен и callback один раз', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          AppIconButton(
            icon: shadcn.LucideIcons.ellipsisVertical,
            tooltip: 'Действия',
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.bySemanticsLabel('Действия'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Действия'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('хит-зона не меньше 48×48dp (22.30)', (tester) async {
      await tester.pumpWidget(
        testApp(
          AppIconButton(
            icon: shadcn.LucideIcons.ellipsisVertical,
            tooltip: 'Действия',
            onPressed: () {},
          ),
        ),
      );
      final size = tester.getSize(find.byType(AppIconButton));
      expect(size.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
      expect(size.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
    });
  });

  group('AppCard / AppListTile', () {
    testWidgets('AppCard onTap с semanticLabel', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          AppCard(
            semanticLabel: 'Карточка итогов',
            onTap: () => taps++,
            child: const SizedBox(height: 48),
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Карточка итогов'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('23.7: AppListTile selected — фон и семантика selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(AppListTile(title: 'Валюты', selected: true, onTap: () {})),
      );
      final context = tester.element(find.byType(AppListTile));
      final scheme = AppTheme.of(context).colorScheme;
      final clickable = tester.widget<shadcn.Clickable>(
        find.descendant(
          of: find.byType(AppListTile),
          matching: find.byType(shadcn.Clickable),
        ),
      );
      final selectedDecoration =
          clickable.decoration?.resolve(<WidgetState>{}) as BoxDecoration?;
      expect(selectedDecoration?.color, scheme.secondaryContainer);
      final pressedDecoration = clickable.decoration?.resolve(<WidgetState>{
        WidgetState.pressed,
      }) as BoxDecoration?;
      expect(pressedDecoration?.color, isNotNull);
      expect(
        tester
            .getSemantics(find.byType(AppListTile))
            .flagsCollection
            .isSelected
            .toBoolOrNull(),
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('AppListTile disabled не вызывает callback', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          AppListTile(title: 'Валюты', enabled: false, onTap: () => taps++),
        ),
      );
      await tester.tap(find.text('Валюты'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets(
      'компактные размеры: AppCard padding 12, AppListTile 48dp, шапка секции 12/4 (24.2)',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppSectionHeader(title: 'Секция'),
                AppCard(child: SizedBox(height: 20)),
                SizedBox(width: 360, child: AppListTile(title: 'Валюты')),
              ],
            ),
          ),
        );

        final card = tester.widget<AppCard>(find.byType(AppCard));
        expect(card.padding, const EdgeInsets.all(AppSpacing.sm));

        final headerPadding = tester.widget<Padding>(
          find
              .descendant(
                of: find.byType(AppSectionHeader),
                matching: find.byType(Padding),
              )
              .first,
        );
        expect(
          headerPadding.padding,
          const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xxs,
          ),
        );

        expect(
          tester.getSize(find.byType(AppListTile)).height,
          AppSpacing.minTouchTarget,
        );
      },
    );
  });

  group('AppChip', () {
    testWidgets('onDeleted без deleteTooltip падает assert', (tester) async {
      expect(() => AppChip(label: 'x', onDeleted: () {}), throwsAssertionError);
    });
  });

  group('AppSwitch / AppCheckbox', () {
    testWidgets('переключение по label вызывает onChanged', (tester) async {
      var value = false;
      await tester.pumpWidget(
        testApp(
          StatefulBuilder(
            builder: (context, setState) => AppSwitch(
              value: value,
              label: 'Влияет на баланс',
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Влияет на баланс'));
      await tester.pump();
      expect(value, isTrue);
    });

    testWidgets(
      'подпись свитча у левого края, без внутреннего отступа (22.52)',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            AppSwitch(value: true, label: 'Биометрия', onChanged: (_) {}),
          ),
        );
        final switchRect = tester.getRect(find.byType(AppSwitch));
        final labelRect = tester.getRect(find.text('Биометрия'));
        expect(labelRect.left - switchRect.left, closeTo(0, 0.5));
      },
    );

    testWidgets(
      'бокс чекбокса у левого края, без внутреннего отступа (22.56)',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            AppCheckbox(value: true, label: 'Основной', onChanged: (_) {}),
          ),
        );
        final outerRect = tester.getRect(find.byType(AppCheckbox));
        final checkboxRect = tester.getRect(find.byType(shadcn.Checkbox));
        expect(checkboxRect.left - outerRect.left, closeTo(0, 0.5));
      },
    );

    testWidgets('подпись отделена от бокса зазором AppSpacing.sm', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(AppCheckbox(value: true, label: 'Основной', onChanged: (_) {})),
      );
      final checkboxRect = tester.getRect(find.byType(shadcn.Checkbox));
      final labelRect = tester.getRect(find.text('Основной'));
      expect(labelRect.left - checkboxRect.right, closeTo(AppSpacing.sm, 0.5));
    });
  });

  group('AppPopupMenu', () {
    testWidgets('выбор пункта возвращает значение', (tester) async {
      String? selected;
      await tester.pumpWidget(
        testApp(
          AppPopupMenu<String>(
            tooltip: 'Действия',
            items: const <AppPopupMenuItem<String>>[
              AppPopupMenuItem<String>(value: 'edit', label: 'Изменить'),
              AppPopupMenuItem<String>(value: 'archive', label: 'В архив'),
            ],
            onSelected: (value) => selected = value,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Действия'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('В архив'));
      await tester.pump();
      expect(selected, 'archive');
    });
  });

  group('showAppSnackBar', () {
    testWidgets('тост не перекрывает FAB на узкой ширине (22.9)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              height: 600,
              child: AppScaffold(
                body: Builder(
                  builder: (context) => AppButton(
                    label: 'Показать',
                    onPressed: () =>
                        showAppSnackBar(context, message: 'Готово.'),
                  ),
                ),
                floatingActionButton: AppFloatingActionButton(
                  icon: shadcn.LucideIcons.plus,
                  tooltip: 'Добавить',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Показать'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      // Короткое подтверждение: в реальном шрифте оно ещё уже — тестовый
      // шрифт рисует глифы заметно шире, длинная строка задела бы FAB
      // даже при bottomLeft (компромисс зафиксирован в PLAN 22.9).
      final toastRect = tester.getRect(find.text('Готово.'));
      final fabRect = tester.getRect(find.byType(AppFloatingActionButton));
      expect(
        toastRect.overlaps(fabRect),
        isFalse,
        reason: 'тост не должен пересекаться с FAB',
      );
      // Автоскрытие тоста (4 с) — иначе висящий Timer после теста.
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
    });

    testWidgets('29.6: тост поднимается над плавающим нижним баром', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          AppScaffold(
            bottomNavigationBar: AppNavigationBar(
              destinations: const [
                AppNavigationDestination(
                  label: 'Главная',
                  icon: shadcn.LucideIcons.house,
                ),
                AppNavigationDestination(
                  label: 'Ещё',
                  icon: shadcn.LucideIcons.ellipsis,
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
            floatingActionButton: AppFloatingActionButton(
              icon: shadcn.LucideIcons.plus,
              tooltip: 'Добавить',
            ),
            body: Builder(
              builder: (context) => Align(
                alignment: Alignment.topLeft,
                child: AppButton(
                  label: 'Показать',
                  onPressed: () => showAppSnackBar(context, message: 'Готово.'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Показать'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final toastBox = find
          .ancestor(
            of: find.text('Готово.'),
            matching: find.byType(DecoratedBox),
          )
          .first;
      final toastRect = tester.getRect(toastBox);
      final barRect = tester.getRect(find.byType(AppNavigationBar));
      final fabRect = tester.getRect(find.byType(AppFloatingActionButton));
      expect(toastRect.bottom, lessThanOrEqualTo(barRect.top));
      expect(toastRect.overlaps(fabRect), isFalse);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
    });

    testWidgets('действие тоста — тап-цель не ниже 48dp (22.30)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (context) => AppButton(
              label: 'Показать',
              onPressed: () => showAppSnackBar(
                context,
                message: 'Готово.',
                actionLabel: 'Отменить',
                onAction: () {},
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Показать'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester.getSize(find.byType(AppTapRegion)).height,
        greaterThanOrEqualTo(AppSpacing.minTouchTarget),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
    });
  });

  group('AppNavigationBar', () {
    const destinations = <AppNavigationDestination>[
      AppNavigationDestination(
        label: 'Главная',
        icon: shadcn.LucideIcons.house,
      ),
      AppNavigationDestination(
        label: 'Операции',
        icon: shadcn.LucideIcons.receiptText,
      ),
    ];

    testWidgets('отражает selection и вызывает callback', (tester) async {
      var index = -1;
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 400,
              child: AppNavigationBar(
                selectedIndex: 0,
                onDestinationSelected: (i) => index = i,
                destinations: destinations,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(shadcn.NavigationItem).at(1));
      expect(index, 1);
    });

    testWidgets('24.1: без подписей, tooltip и Semantics несут название', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 400,
              child: AppNavigationBar(
                selectedIndex: 1,
                onDestinationSelected: (_) {},
                destinations: destinations,
              ),
            ),
          ),
        ),
      );
      final bar = find.byType(AppNavigationBar);
      final navigationBar = tester.widget<shadcn.NavigationBar>(
        find.descendant(of: bar, matching: find.byType(shadcn.NavigationBar)),
      );
      expect(navigationBar.labelType, shadcn.NavigationLabelType.none);
      for (final label in ['Главная', 'Операции']) {
        // Подписей под иконками нет (24.1).
        expect(
          find.descendant(of: bar, matching: find.text(label)),
          findsNothing,
        );
        expect(find.byTooltip(label), findsOneWidget, reason: label);
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
    });

    testWidgets('активный пункт подсвечен иконкой, а не контейнером (22.59)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 400,
              child: AppNavigationBar(
                selectedIndex: 1,
                onDestinationSelected: (_) {},
                destinations: destinations,
              ),
            ),
          ),
        ),
      );
      final scheme = AppTheme.of(tester.element(find.byType(AppNavigationBar)))
          .colorScheme;
      final icons = tester
          .widgetList<AppIcon>(
            find.descendant(
              of: find.byType(AppNavigationBar),
              matching: find.byType(AppIcon),
            ),
          )
          .toList();
      expect(icons, hasLength(2));
      expect(icons[0].color, scheme.onSurfaceVariant);
      expect(icons[1].color, scheme.primary);
      // Контейнер пункта без заливки: selectedStyle — ghost.
      final items = tester
          .widgetList<shadcn.NavigationItem>(
            find.descendant(
              of: find.byType(AppNavigationBar),
              matching: find.byType(shadcn.NavigationItem),
            ),
          )
          .toList();
      expect(items[1].selectedStyle, isNotNull);
    });

    testWidgets(
      '24.1.1: иконка по центру пункта, подсветка фона полностью прозрачна',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 400,
                child: AppNavigationBar(
                  selectedIndex: 0,
                  onDestinationSelected: (_) {},
                  destinations: destinations,
                ),
              ),
            ),
          ),
        );
        final items = tester
            .widgetList<shadcn.NavigationItem>(
              find.descendant(
                of: find.byType(AppNavigationBar),
                matching: find.byType(shadcn.NavigationItem),
              ),
            )
            .toList();
        final itemFinder = find.descendant(
          of: find.byType(AppNavigationBar),
          matching: find.byType(shadcn.NavigationItem),
        );
        for (var i = 0; i < 2; i++) {
          final itemRect = tester.getRect(itemFinder.at(i));
          final iconRect = tester.getRect(
            find.descendant(
              of: itemFinder.at(i),
              matching: find.byType(AppIcon),
            ),
          );
          // Вертикальные отступы сверху/снизу равны: иконка по центру пункта.
          expect(iconRect.center.dy, closeTo(itemRect.center.dy, 0.5));
          expect(iconRect.center.dx, closeTo(itemRect.center.dx, 0.5));
        }
        final context = tester.element(find.byType(AppNavigationBar));
        for (final states in <Set<WidgetState>>[
          <WidgetState>{},
          <WidgetState>{WidgetState.hovered},
          <WidgetState>{WidgetState.pressed},
          <WidgetState>{WidgetState.focused},
          <WidgetState>{WidgetState.selected},
        ]) {
          for (final style in <shadcn.AbstractButtonStyle?>[
            items.first.style,
            items.first.selectedStyle,
          ]) {
            final decoration =
                style!.decoration(context, states) as BoxDecoration;
            expect(
              decoration.color!.a,
              0,
              reason: 'фон пункта без подсветки в состоянии $states',
            );
          }
        }
      },
    );

    testWidgets('24.1: плавающая пилюля с blur и полупрозрачным фоном', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 400,
              child: AppNavigationBar(
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                destinations: destinations,
              ),
            ),
          ),
        ),
      );
      final bar = find.byType(AppNavigationBar);
      final scheme = AppTheme.of(tester.element(bar)).colorScheme;
      // Blur-фон и клип пилюли.
      final clip = find
          .descendant(of: bar, matching: find.byType(ClipRRect))
          .first;
      expect(clip, findsOneWidget);
      expect(
        (tester.widget<ClipRRect>(clip).borderRadius as BorderRadius).topLeft,
        const Radius.circular(AppRadii.pill),
      );
      expect(
        find.descendant(of: bar, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      // Полупрозрачная поверхность + тонкая рамка.
      final barRect = tester.getRect(bar);
      final pillRect = tester.getRect(clip);
      expect(pillRect.height, closeTo(AppNavigationBar.height, 0.5));
      expect(pillRect.left, closeTo(barRect.left + AppSpacing.md, 0.5));
      expect(pillRect.right, closeTo(barRect.right - AppSpacing.md, 0.5));
      final pill = tester.widgetList<DecoratedBox>(
        find.descendant(of: clip, matching: find.byType(DecoratedBox)),
      );
      final surface = pill
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .firstWhere(
            (d) =>
                d.borderRadius ==
                const BorderRadius.all(Radius.circular(AppRadii.pill)),
          );
      expect(
        surface.color,
        scheme.surface.withValues(alpha: AppNavigationBar.backgroundOpacity),
      );
      expect(surface.color!.a, lessThan(1));
      expect(surface.border, isNotNull);
      expect(surface.border!.top.color, scheme.outlineVariant);
    });
  });

  group('AppScaffold floating navigation bar (24.1)', () {
    const destinations = <AppNavigationDestination>[
      AppNavigationDestination(
        label: 'Главная',
        icon: shadcn.LucideIcons.house,
      ),
      AppNavigationDestination(
        label: 'Операции',
        icon: shadcn.LucideIcons.receiptText,
      ),
    ];

    testWidgets('24.1: floatingFooter, контент под баром и inset для FAB', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      late BuildContext bodyContext;
      await tester.pumpWidget(
        testApp(
          AppScaffold(
            bottomNavigationBar: AppNavigationBar(
              destinations: destinations,
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
            body: Builder(
              builder: (context) {
                bodyContext = context;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      final scaffold = tester.widget<shadcn.Scaffold>(
        find
            .descendant(
              of: find.byType(AppScaffold),
              matching: find.byType(shadcn.Scaffold),
            )
            .first,
      );
      expect(scaffold.floatingFooter, isTrue);
      // Тело не резервирует нижний отступ под баром: контент идёт под ним.
      expect(MediaQuery.paddingOf(bodyContext).bottom, 0);
      final barHeight = AppNavigationBar.height + AppNavigationBar.bottomMargin;
      expect(
        AppScaffold.bottomNavigationBarInsetOf(bodyContext),
        closeTo(barHeight, 0.5),
      );
      expect(
        AppScaffold.bottomContentInsetOf(bodyContext),
        closeTo(barHeight, 0.5),
      );
    });

    testWidgets(
      '24.1.1/25.5: AppListView добавляет inset бара и минимальный зазор 24',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const base = EdgeInsets.all(AppSpacing.md);
        final footerHeight =
            AppNavigationBar.height + AppNavigationBar.bottomMargin;

        await tester.pumpWidget(
          testApp(
            AppScaffold(
              bottomNavigationBar: AppNavigationBar(
                destinations: destinations,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
              ),
              body: AppListView(
                padding: base,
                children: const <Widget>[SizedBox(height: 1200)],
              ),
            ),
          ),
        );
        final padded =
            tester.widget<ListView>(find.byType(ListView).last).padding!
                as EdgeInsets;
        expect(padded.top, base.top);
        expect(padded.left, base.left);
        // 25.5: единый AppBottomInset — максимум из собственного bottom (16)
        // и стандартного зазора 24 + высота бара.
        expect(padded.bottom, AppSpacing.scrollBottomGap + footerHeight);

        // Без бара остаётся стандартный нижний зазор списка 24dp.
        await tester.pumpWidget(
          testApp(
            AppScaffold(
              body: AppListView(
                padding: base,
                children: const <Widget>[SizedBox(height: 1200)],
              ),
            ),
          ),
        );
        final plain =
            tester.widget<ListView>(find.byType(ListView).last).padding!
                as EdgeInsets;
        expect(plain.bottom, AppSpacing.scrollBottomGap);
      },
    );

    testWidgets(
      '25.5: AppListView и AppBottomInset учитывают бар + запас под FAB',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final barHeight =
            AppNavigationBar.height + AppNavigationBar.bottomMargin;
        late BuildContext bodyContext;
        await tester.pumpWidget(
          testApp(
            AppScaffold(
              bottomNavigationBar: AppNavigationBar(
                destinations: destinations,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
              ),
              body: AppScaffold(
                floatingActionButton: AppFloatingActionButton(
                  icon: shadcn.LucideIcons.plus,
                  tooltip: 'Добавить',
                ),
                body: Builder(
                  builder: (context) {
                    bodyContext = context;
                    return AppListView(
                      children: const <Widget>[SizedBox(height: 1200)],
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          AppScaffold.bottomNavigationBarInsetOf(bodyContext),
          closeTo(barHeight, 0.5),
        );
        expect(
          AppScaffold.bottomContentInsetOf(bodyContext),
          closeTo(barHeight + AppSpacing.fabClearance, 0.5),
        );
        final padded =
            tester.widget<ListView>(find.byType(ListView).last).padding!
                as EdgeInsets;
        expect(
          padded.bottom,
          closeTo(
            AppSpacing.scrollBottomGap + barHeight + AppSpacing.fabClearance,
            0.5,
          ),
        );

        // Футер страницы через AppBottomInset получает тот же inset.
        await tester.pumpWidget(
          testApp(
            AppScaffold(
              bottomNavigationBar: AppNavigationBar(
                destinations: destinations,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
              ),
              body: AppScaffold(
                floatingActionButton: AppFloatingActionButton(
                  icon: shadcn.LucideIcons.plus,
                  tooltip: 'Добавить',
                ),
                body: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AppBottomInset(
                      child: SizedBox(
                        key: ValueKey('footer'),
                        height: 32,
                        width: double.infinity,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final footer = tester.getRect(find.byKey(const ValueKey('footer')));
        // Низ футера: 800 - (barHeight + fabClearance + 24).
        expect(
          footer.bottom,
          closeTo(
            800 -
                (barHeight +
                    AppSpacing.fabClearance +
                    AppSpacing.scrollBottomGap),
            0.5,
          ),
        );
      },
    );

    testWidgets('24.1: FAB поднят над плавающим баром и не перекрыт', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        testApp(
          AppScaffold(
            bottomNavigationBar: AppNavigationBar(
              destinations: destinations,
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
            body: AppScaffold(
              floatingActionButton: AppFloatingActionButton(
                icon: shadcn.LucideIcons.plus,
                tooltip: 'Добавить',
              ),
              body: const SizedBox.expand(),
            ),
          ),
        ),
      );
      await tester.pump();
      final fabRect = tester.getRect(find.byType(AppFloatingActionButton));
      final barRect = tester.getRect(find.byType(AppNavigationBar));
      expect(barRect.bottom, closeTo(800, 0.5));
      // FAB выше бара с зазором AppSpacing.md.
      expect(fabRect.bottom, closeTo(barRect.top - AppSpacing.md, 0.5));
      expect(fabRect.overlaps(barRect), isFalse);
    });
  });

  group('AppEntityColor', () {
    test('parseEntityHexColor разбирает только #RRGGBB', () {
      expect(parseEntityHexColor('#12abEF'), const Color(0xFF12ABEF));
      expect(parseEntityHexColor(' #000000 '), const Color(0xFF000000));
      expect(parseEntityHexColor('#12345'), isNull);
      expect(parseEntityHexColor('primary'), isNull);
      expect(parseEntityHexColor(null), isNull);
    });

    testWidgets('resolveEntityColor: hex, legacy allowlist, fallback', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (ctx) {
              context = ctx;
              return const SizedBox();
            },
          ),
        ),
      );
      final scheme = AppTheme.of(context).colorScheme;
      expect(resolveEntityColor(context, '#12AB34'), const Color(0xFF12AB34));
      expect(resolveEntityColor(context, 'primary'), scheme.primary);
      expect(resolveEntityColor(context, 'secondary'), scheme.secondary);
      expect(resolveEntityColor(context, 'tertiary'), scheme.tertiary);
      expect(
        resolveEntityColor(context, 'surfaceContainerHighest'),
        scheme.surfaceContainerHighest,
      );
      expect(resolveEntityColor(context, 'unknown'), scheme.onSurfaceVariant);
      expect(resolveEntityColor(context, null), scheme.onSurfaceVariant);
    });
  });

  group('AppColorPicker', () {
    testWidgets('показывает текущий hex и открывает палитру shadcn', (
      tester,
    ) async {
      final changes = <String>[];
      await tester.pumpWidget(
        testApp(
          AppColorPicker(
            label: 'Цвет',
            value: '#12AB34',
            onChanged: changes.add,
          ),
        ),
      );
      expect(find.text('#12AB34'), findsOneWidget);
      await tester.tap(find.text('#12AB34'));
      await tester.pumpAndSettle();
      expect(find.byType(shadcn.ColorPicker), findsOneWidget);

      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
      expect(changes, ['#12AB34']);
    });

    testWidgets('без цвета показывает нейтральный fallback и не падает', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(AppColorPicker(label: 'Цвет', value: null, onChanged: (_) {})),
      );
      expect(find.text('Цвет'), findsOneWidget);
      expect(find.text('По умолчанию'), findsOneWidget);
      expect(find.byType(shadcn.ColorPicker), findsNothing);
    });

    testWidgets('без изменения цвета не сохраняет fallback hex', (
      tester,
    ) async {
      final changes = <String>[];
      await tester.pumpWidget(
        testApp(
          AppColorPicker(label: 'Цвет', value: null, onChanged: changes.add),
        ),
      );
      await tester.tap(find.text('По умолчанию'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
    });
  });
}
