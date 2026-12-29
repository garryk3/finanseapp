// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/uikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
// AppFilterBar использует shadcn Scrollbar — finder должен знать его тип.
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
  group('высоты полей форм — единые 36dp (24.2)', () {
    Widget framed(Widget child) => Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 360, child: child),
    );

    testWidgets('AppTextField: инпут 36dp, текст по центру', (tester) async {
      await tester.pumpWidget(testApp(framed(AppTextField(label: 'Название'))));
      await tester.pump();
      final field = find.byType(shadcn.TextField);
      expect(
        tester.getRect(field).height,
        closeTo(AppSpacing.controlHeight, 0.5),
      );
      final offset =
          (tester.getCenter(find.byType(shadcn.EditableText)).dy -
                  tester.getCenter(field).dy)
              .abs();
      expect(offset, lessThan(1.5));
    });

    testWidgets('AppSelect: триггер 36dp', (tester) async {
      await tester.pumpWidget(
        testApp(
          framed(
            AppSelect<String>(
              label: 'Тип',
              items: const [AppSelectItem(value: 'a', label: 'Акция')],
              value: 'a',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        tester.getRect(find.byType(shadcn.Select<String>)).height,
        closeTo(AppSpacing.controlHeight, 0.5),
      );
    });

    testWidgets('AppSelect с placeholder: триггер не ниже 36dp (24.2)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          framed(
            AppSelect<String?>(
              label: 'Тип актива',
              items: const [
                AppSelectItem<String?>(value: null, label: 'Все'),
                AppSelectItem<String?>(value: 'a', label: 'Акция'),
              ],
              value: null,
              hint: 'Все',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        tester.getRect(find.byType(shadcn.Select<String?>)).height,
        greaterThanOrEqualTo(AppSpacing.controlHeight - 0.5),
      );
    });

    testWidgets('AppSelectField и AppMultiSelect: поля 36dp', (tester) async {
      await tester.pumpWidget(
        testApp(framed(const AppSelectField(valueText: '01.11.2026'))),
      );
      await tester.pump();
      expect(
        tester.getRect(find.byType(shadcn.Clickable)).height,
        closeTo(AppSpacing.controlHeight, 0.5),
      );

      await tester.pumpWidget(
        testApp(
          framed(
            AppMultiSelect<String>(
              items: const [AppSelectItem(value: 'a', label: 'Акция')],
              values: const {'a'},
              onChanged: (_) {},
              placeholder: 'Все',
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

    testWidgets(
      'AppSearchField, AppPeriodField и AppDatePickerField: поля 36dp (24.2)',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            framed(
              AppSearchField(
                controller: TextEditingController(),
                label: 'Поиск',
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          tester.getRect(find.byType(shadcn.TextField)).height,
          closeTo(AppSpacing.controlHeight, 0.5),
        );

        await tester.pumpWidget(
          testApp(
            framed(
              AppPeriodField(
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
        );
        await tester.pump();
        expect(
          tester.getRect(find.byType(shadcn.Clickable)).height,
          closeTo(AppSpacing.controlHeight, 0.5),
        );

        await tester.pumpWidget(
          testApp(
            framed(
              AppDatePickerField(
                label: 'Дата',
                valueText: '15.12.2026',
                firstDate: DateTime(2026, 1, 1),
                lastDate: DateTime(2026, 12, 31),
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await tester.pump();
        // Поле даты — такой же компактный контрол 36dp (24.2).
        final dateRect = tester.getRect(find.byType(shadcn.DatePicker));
        expect(dateRect.height, closeTo(AppSpacing.controlHeight, 0.5));
      },
    );

    testWidgets('AppSwitch: строка 48dp по-прежнему (24.2)', (tester) async {
      await tester.pumpWidget(
        testApp(
          framed(
            AppSwitch(label: 'Только активные', value: true, onChanged: (_) {}),
          ),
        ),
      );
      await tester.pump();
      expect(tester.getRect(find.byType(AppSwitch)).height, closeTo(48, 0.5));
    });
  });

  group('AppAmountInputFormatter', () {
    TextEditingValue apply(String oldText, String newText) {
      final formatter = AppAmountInputFormatter(maxFractionDigits: 2);
      return formatter.formatEditUpdate(
        TextEditingValue(text: oldText),
        TextEditingValue(text: newText),
      );
    }

    test('принимает целое и дробное через точку и запятую', () {
      expect(apply('', '1000').text, '1000');
      expect(apply('', '1000.25').text, '1000.25');
      expect(apply('', '1000,25').text, '1000.25');
    });

    test('отклоняет экспоненту, минус и буквы', () {
      expect(apply('100', '100e').text, '100');
      expect(apply('', '-5').text, '');
      expect(apply('12', '12a').text, '12');
    });

    test('третий дробный знак при maxFractionDigits=2 отклонён', () {
      expect(apply('12.34', '12.345').text, '12.34');
    });

    test('второй разделитель отклонён', () {
      expect(apply('1.2', '1.2.3').text, '1.2');
    });
  });

  group('зазор подпись–поле (22.16)', () {
    testWidgets('AppTextField: единый AppSpacing.labelGap', (tester) async {
      for (final dark in [false, true]) {
        await tester.pumpWidget(
          testApp(
            const AppTextField(label: 'Название', hint: 'hint'),
            dark: dark,
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        final labelRect = tester.getRect(find.text('Название'));
        final fieldRect = tester.getRect(find.byType(shadcn.TextField));
        expect(
          fieldRect.top - labelRect.bottom,
          closeTo(AppSpacing.labelGap, 0.5),
          reason: dark ? 'тёмная тема' : 'светлая тема',
        );
      }
    });

    testWidgets('AppSelect: единый AppSpacing.labelGap', (tester) async {
      await tester.pumpWidget(
        testApp(
          AppSelect<String>(
            label: 'Категория',
            hint: 'hint',
            items: const [AppSelectItem(value: 'a', label: 'A')],
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final labelRect = tester.getRect(find.text('Категория'));
      final fieldRect = tester.getRect(
        find.descendant(
          of: find.byType(AppSelect<String>),
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString().startsWith('Select<'),
          ),
        ),
      );
      expect(
        fieldRect.top - labelRect.bottom,
        closeTo(AppSpacing.labelGap, 0.5),
      );
    });

    testWidgets('попап короткого списка не растягивается до 240dp (22.35)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          AppSelect<String>(
            label: 'Категория',
            value: 'a',
            items: const [
              AppSelectItem(value: 'a', label: 'A'),
              AppSelectItem(value: 'b', label: 'B'),
            ],
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('A'));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('B'), findsOneWidget);
      // shrinkWrap: высота списка = контент, без пустого хвоста до
      // дефолтного потолка пакета (240dp).
      expect(tester.getSize(find.byType(ListView)).height, lessThan(200));
    });

    testWidgets(
      'Android вне диалога: AppSelect открывается попапом у поля, а не drawer',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          testApp(
            AppSelect<String>(
              label: 'Категория',
              value: 'a',
              items: const [
                AppSelectItem(value: 'a', label: 'A'),
                AppSelectItem(value: 'b', label: 'B'),
              ],
              onChanged: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('A'));
        await tester.pumpAndSettle();

        expect(find.text('B'), findsOneWidget);
        expect(find.byType(shadcn.PopoverOverlayWidget), findsOneWidget);
        expect(find.byType(shadcn.DrawerWrapper), findsNothing);
      },
    );

    testWidgets('nullable-селект: выбор пункта null («Все») доходит (22.62)', (
      tester,
    ) async {
      // Высокая поверхность: попап селекта целиком на экране.
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      String? selected = 'investment';
      await tester.pumpWidget(
        testApp(
          AppSelect<String?>(
            label: 'Вид актива',
            value: selected,
            items: const [
              AppSelectItem<String?>(value: null, label: 'Все'),
              AppSelectItem<String?>(value: 'investment', label: 'Инвестиция'),
              AppSelectItem<String?>(value: 'account', label: 'Счёт'),
            ],
            onChanged: (value) => selected = value,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Открываем попап и выбираем «Все» (значение null).
      await tester.tap(find.text('Инвестиция'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Все'));
      await tester.pumpAndSettle();

      expect(selected, isNull);
    });

    testWidgets('попап длинного списка ограничен по высоте и скроллится', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          AppSelect<String>(
            label: 'Категория',
            value: 'a',
            items: [
              const AppSelectItem(value: 'a', label: 'A'),
              for (var i = 0; i < 30; i++)
                AppSelectItem(value: 'v$i', label: 'Пункт $i'),
            ],
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('A'));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Пункт 0'), findsOneWidget);
      // Потолок пакета (240×scaling темы) сохранён: список ограничен
      // по высоте (контент целиком был бы заметно выше) и скроллится.
      expect(tester.getSize(find.byType(ListView)).height, lessThan(400));
      await tester.dragUntilVisible(
        find.text('Пункт 29'),
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Пункт 29'), findsOneWidget);
    });
  });

  group('AppTextField', () {
    testWidgets('рендерит label, hint и inline error', (tester) async {
      await tester.pumpWidget(
        testApp(
          const AppTextField(
            label: 'Название',
            hint: 'Введите название',
            errorText: 'Обязательное поле',
          ),
        ),
      );
      expect(find.text('Название'), findsOneWidget);
      expect(find.text('Обязательное поле'), findsOneWidget);
    });

    testWidgets('длинная ошибка переносится, а не обрезается', (tester) async {
      await tester.pumpWidget(
        testApp(
          const AppTextField(
            label: 'Курс',
            errorText:
                'Курс на эту дату уже используется операциями и не может быть '
                'изменён. Оставьте поле пустым, чтобы взять сохранённый курс.',
          ),
        ),
      );
      final error = tester.widget<AppText>(
        find.ancestor(
          of: find.textContaining('Курс на эту дату уже используется'),
          matching: find.byType(AppText),
        ),
      );
      expect(error.maxLines, isNull);
    });

    testWidgets('радиус поля — AppRadii.input, как у селектов (22.41)', (
      tester,
    ) async {
      BorderRadiusGeometry radiusOf() => tester
          .widget<shadcn.TextField>(find.byType(shadcn.TextField))
          .borderRadius!;

      await tester.pumpWidget(testApp(const AppTextField(label: 'Название')));
      await tester.pump();
      expect(radiusOf(), AppRadii.input);

      final search = TextEditingController();
      addTearDown(search.dispose);
      await tester.pumpWidget(
        testApp(AppSearchField(controller: search, label: 'Поиск')),
      );
      await tester.pump();
      expect(radiusOf(), AppRadii.input);

      final amount = TextEditingController();
      addTearDown(amount.dispose);
      await tester.pumpWidget(
        testApp(
          AppAmountField(
            controller: amount,
            label: 'Сумма',
            currencySuffix: '₽',
          ),
        ),
      );
      await tester.pump();
      expect(radiusOf(), AppRadii.input);
    });

    testWidgets('onChanged приходит с введённым текстом', (tester) async {
      var captured = '';
      await tester.pumpWidget(
        testApp(
          AppTextField(
            label: 'Название',
            onChanged: (value) => captured = value,
          ),
        ),
      );
      await tester.enterText(find.byType(shadcn.TextField), 'Счёт в банке');
      expect(captured, 'Счёт в банке');
    });
  });

  group('AppSegmentedControl', () {
    testWidgets('выбор сегмента вызывает callback с одним значением', (
      tester,
    ) async {
      Set<String> selected = <String>{'cashflow'};
      await tester.pumpWidget(
        testApp(
          StatefulBuilder(
            builder: (context, setState) => AppSegmentedControl<String>(
              segments: const <AppSegment<String>>[
                AppSegment<String>(value: 'cashflow', label: 'Денежный поток'),
                AppSegment<String>(value: 'transactions', label: 'Транзакции'),
              ],
              selected: selected,
              onSelectionChanged: (value) => setState(() => selected = value),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Транзакции'));
      await tester.pump();
      expect(selected, <String>{'transactions'});
    });

    testWidgets(
      'height 48 и полная ширина контейнера, сегменты равны (22.60/22.71)',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 360,
                child: AppSegmentedControl<String>(
                  segments: const <AppSegment<String>>[
                    AppSegment<String>(value: 'a', label: 'Все активы'),
                    AppSegment<String>(value: 'b', label: 'Счёт'),
                    AppSegment<String>(value: 'c', label: 'Инвестиция'),
                  ],
                  selected: const <String>{'a'},
                  onSelectionChanged: (_) {},
                  height: 48,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);

        final controlRect = tester.getRect(
          find.byType(AppSegmentedControl<String>),
        );
        expect(controlRect.width, closeTo(360, 0.5));
        expect(controlRect.height, closeTo(48, 0.5));

        final buttons = find.byType(shadcn.SelectedButton);
        expect(buttons, findsNWidgets(3));
        final widths = <double>[
          for (var i = 0; i < 3; i++) tester.getRect(buttons.at(i)).width,
        ];
        // Три сегмента равной ширины (Expanded), суммарно — внутренняя ширина трека.
        expect(widths[1], closeTo(widths[0], 0.5));
        expect(widths[2], closeTo(widths[0], 0.5));
        // Трек: рамка (1+1) + внутренний отступ (2+2) = 8, из которых в
        // ширину раскладки входят только отступы 2+2 (24.3).
        expect(
          widths.fold<double>(0, (sum, w) => sum + w),
          closeTo(controlRect.width - 4, 0.5),
        );
        // Подписи по центру своих сегментов (22.71).
        for (var i = 0; i < 3; i++) {
          final segment = tester.getRect(buttons.at(i));
          final label = tester.getRect(
            find
                .descendant(
                  of: buttons.at(i),
                  matching: find.byType(shadcn.Text),
                )
                .first,
          );
          expect(label.center.dx, closeTo(segment.center.dx, 1.5));
        }
      },
    );

    testWidgets(
      'узкий контейнер: без скролла, подпись — бегущей строкой по наведению (22.72)',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 220,
                child: AppSegmentedControl<String>(
                  segments: const <AppSegment<String>>[
                    AppSegment<String>(value: 'a', label: 'Все активы'),
                    AppSegment<String>(value: 'b', label: 'Инвестиции'),
                    AppSegment<String>(value: 'c', label: 'Недвижимость'),
                  ],
                  selected: const <String>{'a'},
                  onSelectionChanged: (_) {},
                  height: 48,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        // Ни overflow, ни горизонтального скролла: контрол вжат в 220dp,
        // подпись обрезана по ширине своего сегмента.
        expect(tester.takeException(), isNull);
        final controlRect = tester.getRect(
          find.byType(AppSegmentedControl<String>),
        );
        expect(controlRect.width, closeTo(220, 0.5));
        expect(controlRect.right, lessThanOrEqualTo(220.5));
        final segment = tester.getRect(
          find.byType(shadcn.SelectedButton).first,
        );
        final label = tester.getRect(find.byType(shadcn.Text).first);
        expect(label.left, greaterThanOrEqualTo(segment.left - 0.5));
        expect(label.right, lessThanOrEqualTo(segment.right + 0.5));
        // В покое бегущей строки нет — без постоянной анимации.
        expect(find.byType(shadcn.OverflowMarquee), findsNothing);

        // При наведении не влезающая подпись прокручивается OverflowMarquee.
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(segment.center);
        await tester.pump();
        expect(find.byType(shadcn.OverflowMarquee), findsOneWidget);
        await mouse.moveTo(Offset.zero);
        await tester.pump();
        expect(find.byType(shadcn.OverflowMarquee), findsNothing);
      },
    );

    testWidgets('высота по умолчанию 36dp без явного height (24.2)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: AppSegmentedControl<String>(
                segments: const <AppSegment<String>>[
                  AppSegment<String>(value: 'a', label: 'Расход'),
                  AppSegment<String>(value: 'b', label: 'Доход'),
                ],
                selected: const <String>{'a'},
                onSelectionChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final controlRect = tester.getRect(
        find.byType(AppSegmentedControl<String>),
      );
      expect(controlRect.height, closeTo(AppSpacing.controlHeight, 0.5));
      expect(controlRect.width, closeTo(360, 0.5));
    });

    testWidgets(
      'светлая и тёмная темы: подписи сегментов не обрезаются снизу (24.3)',
      (tester) async {
        Future<void> check({
          required double width,
          required double textScale,
          bool dark = false,
        }) async {
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            testApp(
              dark: dark,
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  child: AppSegmentedControl<String>(
                    segments: const <AppSegment<String>>[
                      AppSegment<String>(value: 'a', label: 'Все'),
                      AppSegment<String>(value: 'b', label: 'Доход'),
                      AppSegment<String>(value: 'c', label: 'Расход'),
                      AppSegment<String>(value: 'd', label: 'Перевод'),
                      AppSegment<String>(value: 'e', label: 'Пополнение'),
                    ],
                    selected: const <String>{'a'},
                    onSelectionChanged: (_) {},
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
          final controlRect = tester.getRect(
            find.byType(AppSegmentedControl<String>),
          );
          final buttons = find.byType(shadcn.SelectedButton);
          expect(buttons, findsNWidgets(5));
          for (var i = 0; i < 5; i++) {
            final button = buttons.at(i);
            final segmentRect = tester.getRect(button);
            final labelRect = tester.getRect(
              find
                  .descendant(of: button, matching: find.byType(shadcn.Text))
                  .first,
            );
            expect(
              segmentRect.top,
              greaterThanOrEqualTo(controlRect.top - 0.5),
            );
            expect(
              segmentRect.bottom,
              lessThanOrEqualTo(controlRect.bottom + 0.5),
            );
            expect(
              labelRect.top,
              greaterThanOrEqualTo(segmentRect.top - 0.5),
              reason: 'верх подписи #$i внутри сегмента',
            );
            expect(
              labelRect.bottom,
              lessThanOrEqualTo(segmentRect.bottom + 0.5),
              reason: 'низ подписи #$i не обрезается сегментом',
            );
            expect(
              labelRect.bottom,
              lessThanOrEqualTo(controlRect.bottom + 0.5),
              reason: 'низ подписи #$i внутри контрола',
            );
            // RenderParagraph не должен быть вжат по высоте: иначе
            // textPainter рисует глифы, обрезанные снизу (24.3).
            final paragraph = tester.renderObject<RenderParagraph>(
              find
                  .descendant(of: button, matching: find.byType(RichText))
                  .first,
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
              reason:
                  'высота RenderParagraph #$i (${paragraph.size.height}) '
                  'не меньше строки (${painter.height})',
            );
          }
        }

        await check(width: 360, textScale: 1.0);
        await check(width: 360, textScale: 1.3);
        await check(width: 360, textScale: 1.0, dark: true);
        await check(width: 360, textScale: 1.3, dark: true);
      },
    );

    testWidgets('трек и выбранный сегмент отличаются от фона страницы', (
      tester,
    ) async {
      // 22.9: в тёмной теме невыбранные сегменты сливались с фоном.
      await tester.pumpWidget(
        testApp(
          AppSegmentedControl<String>(
            segments: const <AppSegment<String>>[
              AppSegment<String>(value: 'expense', label: 'Расход'),
              AppSegment<String>(value: 'income', label: 'Доход'),
            ],
            selected: const <String>{'expense'},
            onSelectionChanged: (_) {},
          ),
        ),
      );
      final scheme = AppTheme.of(tester.element(find.text('Расход')))
          .colorScheme;
      final track = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byType(shadcn.ButtonGroup),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (track.decoration as BoxDecoration).color,
        scheme.surfaceContainerHighest,
      );
      expect(scheme.surfaceContainerHighest, isNot(scheme.surface));

      final selectedButton = tester.widget<shadcn.SelectedButton>(
        find.byType(shadcn.SelectedButton).first,
      );
      final pill = selectedButton.selectedStyle.decoration(
        tester.element(find.text('Расход')),
        const <WidgetState>{},
      ) as BoxDecoration;
      expect(pill.color, scheme.surface);
      // 24.1.1: радиус подсветки концентричен треку (12dp - отступ 2dp).
      expect(
        pill.borderRadius,
        const BorderRadius.all(Radius.circular(AppRadii.md - 2)),
      );
    });
  });

  group('AppFilterBar', () {
    testWidgets('иконка и текст чипса на одной вертикальной оси (22.43)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          AppFilterChip(
            label: 'Этот месяц',
            selected: true,
            icon: shadcn.LucideIcons.calendarDays,
            onSelected: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final chipCenter = tester.getCenter(find.byType(AppFilterChip)).dy;
      final iconCenter = tester
          .getCenter(find.byIcon(shadcn.LucideIcons.calendarDays))
          .dy;
      final textCenter = tester.getCenter(find.text('Этот месяц')).dy;
      expect((iconCenter - chipCenter).abs(), lessThan(2));
      expect((textCenter - chipCenter).abs(), lessThan(2));
      expect((iconCenter - textCenter).abs(), lessThan(2));
    });

    testWidgets('высота чипса фильтра — 36dp standalone и в баре (24.2)', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: AppFilterChip(
              label: 'Доходы',
              icon: shadcn.LucideIcons.arrowUp,
              selected: false,
              onSelected: (_) {},
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(AppFilterChip)).height,
        closeTo(AppSpacing.controlHeight, 0.5),
      );

      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: AppFilterBar(
              children: [
                AppFilterChip(
                  label: 'Расходы',
                  selected: true,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(AppFilterBar)).height,
        closeTo(AppSpacing.controlHeight, 0.5),
      );
      expect(
        tester.getSize(find.byType(AppFilterChip)).height,
        closeTo(AppSpacing.controlHeight, 0.5),
      );
    });

    testWidgets('Reset виден только при activeCount > 0', (tester) async {
      await tester.pumpWidget(
        testApp(
          const AppFilterBar(
            activeCount: 0,
            onReset: _noop,
            resetLabel: 'Сбросить фильтры',
            children: <Widget>[SizedBox.shrink()],
          ),
        ),
      );
      expect(find.text('Сбросить фильтры'), findsNothing);

      await tester.pumpWidget(
        testApp(
          const AppFilterBar(
            activeCount: 2,
            onReset: _noop,
            resetLabel: 'Сбросить фильтры',
            children: <Widget>[SizedBox.shrink()],
          ),
        ),
      );
      expect(find.text('Сбросить фильтры'), findsOneWidget);
    });

    testWidgets('выбранный чип подводится в видимую область на узком экране', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          AppFilterBar(
            children: <Widget>[
              for (final label in <String>[
                'Месяц',
                '3 месяца',
                '6 месяцев',
                'Год',
                'Всё время',
              ])
                AppFilterChip(
                  label: label,
                  selected: label == 'Всё время',
                  onSelected: (_) {},
                ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final rect = tester.getRect(find.text('Всё время'));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320));
      expect(find.byType(shadcn.Scrollbar), findsOneWidget);
    });

    testWidgets('программный сброс подводит первый чип в видимую область', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final selected = ValueNotifier<String>('Всё время');
      addTearDown(selected.dispose);
      await tester.pumpWidget(
        testApp(
          ValueListenableBuilder<String>(
            valueListenable: selected,
            builder: (context, value, _) => AppFilterBar(
              children: <Widget>[
                for (final label in <String>[
                  'Месяц',
                  '3 месяца',
                  '6 месяцев',
                  'Год',
                  'Всё время',
                ])
                  AppFilterChip(
                    label: label,
                    selected: label == value,
                    onSelected: (_) {},
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      selected.value = 'Месяц';
      await tester.pumpAndSettle();

      final rect = tester.getRect(find.text('Месяц'));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320));
    });
  });

  group('AppFilterField (22.77)', () {
    testWidgets('пусто: плейсхолдер, высота 36dp, тап открывает фильтры', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: AppFilterField(
                  placeholder: 'Все фильтры',
                  semanticLabel: 'Фильтры',
                  onTap: () => taps++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Все фильтры'), findsOneWidget);
      final rect = tester.getRect(find.byType(AppFilterField));
      expect(rect.height, closeTo(AppSpacing.controlHeight, 0.5));
      expect(find.bySemanticsLabel('Фильтры'), findsOneWidget);

      await tester.tap(find.text('Все фильтры'));
      await tester.pump();
      expect(taps, 1);
      semantics.dispose();
    });

    testWidgets('чипы в поле: блок растёт, крестик не открывает попап', (
      tester,
    ) async {
      var taps = 0;
      final labels = <String>['Продукты', 'Квартира', 'Второй счёт'];
      await tester.pumpWidget(
        testApp(
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: 220,
              child: StatefulBuilder(
                builder: (context, setState) => AppFilterField(
                  placeholder: 'Все фильтры',
                  semanticLabel: 'Фильтры',
                  onTap: () => taps++,
                  chips: [
                    for (final label in labels)
                      AppChip(
                        label: label,
                        compact: true,
                        onDeleted: () => setState(() => labels.remove(label)),
                        deleteTooltip: 'Сбросить фильтр',
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Чипы в две-три строки — блок выше пустого поля.
      expect(find.text('Все фильтры'), findsNothing);
      expect(
        tester.getRect(find.byType(AppFilterField)).height,
        greaterThan(AppSpacing.controlHeight),
      );

      final chips = find.byType(AppChip);
      expect(chips, findsNWidgets(3));
      final heights = tester
          .widgetList(chips)
          .map((chip) => tester.getSize(find.byWidget(chip)).height)
          .toSet();
      expect(heights, {AppSpacing.filterChipHeight});
      final labelRect = tester.getRect(find.text('Продукты'));
      final xRect = tester.getRect(
        find.descendant(
          of: chips.first,
          matching: find.byIcon(shadcn.LucideIcons.x),
        ),
      );
      expect(labelRect.center.dy, closeTo(xRect.center.dy, 0.5));

      await tester.tap(
        find.descendant(
          of: chips.first,
          matching: find.byIcon(shadcn.LucideIcons.x),
        ),
      );
      await tester.pump();
      // Крестик сбрасывает фильтр и не открывает попап.
      expect(labels, ['Квартира', 'Второй счёт']);
      expect(taps, 0);
    });

    testWidgets('28.2: крестик общего сброса в правом краю, без попапа', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      var resets = 0;
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: 300,
                child: AppFilterField(
                  placeholder: 'Все фильтры',
                  semanticLabel: 'Фильтры',
                  onTap: () => taps++,
                  onReset: () => resets++,
                  resetTooltip: 'Сбросить фильтры',
                  chips: [
                    AppChip(
                      label: 'Продукты',
                      compact: true,
                      onDeleted: () {},
                      deleteTooltip: 'Сбросить фильтр',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final reset = find.bySemanticsLabel('Сбросить фильтры');
      expect(reset, findsOneWidget);
      final fieldRect = tester.getRect(find.byType(AppFilterField));
      final resetRect = tester.getRect(reset);
      final chipRect = tester.getRect(find.byType(AppChip));
      expect(fieldRect.height, closeTo(AppSpacing.controlHeight, 0.5));
      expect(chipRect.height, closeTo(AppSpacing.filterChipHeight, 0.5));
      expect(resetRect.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
      expect(resetRect.height, closeTo(AppSpacing.controlHeight, 0.5));
      expect(fieldRect.right - resetRect.right, lessThanOrEqualTo(16));
      expect(
        resetRect.left - chipRect.right,
        greaterThanOrEqualTo(AppSpacing.xs),
      );

      await tester.tap(reset);
      await tester.pump();
      expect(resets, 1);
      expect(taps, 0);
      semantics.dispose();
    });

    testWidgets(
      '29.4: чипсы в одну строку не меняют высоту поля, перенос — растёт',
      (tester) async {
        Future<double> fieldHeight(List<Widget> chips) async {
          await tester.pumpWidget(
            testApp(
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: 360,
                    child: AppFilterField(
                      placeholder: 'Все фильтры',
                      semanticLabel: 'Фильтры',
                      onReset: chips.isEmpty ? null : () {},
                      chips: chips,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          return tester.getRect(find.byType(AppFilterField)).height;
        }

        final empty = await fieldHeight(const []);
        final oneRow = await fieldHeight([
          AppChip(
            label: 'Продукты',
            compact: true,
            onDeleted: () {},
            deleteTooltip: 'Сбросить фильтр',
          ),
        ]);
        expect(empty, closeTo(AppSpacing.controlHeight, 0.5));
        expect(oneRow, closeTo(empty, 0.5));
        expect(
          tester.getRect(find.byType(AppChip)).height,
          closeTo(AppSpacing.filterChipHeight, 0.5),
        );

        final twoRows = await fieldHeight([
          for (final label in const ['Продукты', 'Квартира', 'Второй счёт'])
            AppChip(
              label: label,
              compact: true,
              onDeleted: () {},
              deleteTooltip: 'Сбросить фильтр',
            ),
        ]);
        expect(twoRows, greaterThan(empty));
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('AppFormSection', () {
    testWidgets('рендерит title, subtitle и error', (tester) async {
      await tester.pumpWidget(
        testApp(
          const AppFormSection(
            title: 'Счёт',
            subtitle: 'Основные параметры',
            errorText: 'Проверьте поля',
            children: <Widget>[SizedBox(height: 8)],
          ),
        ),
      );
      expect(find.text('Счёт'), findsOneWidget);
      expect(find.text('Основные параметры'), findsOneWidget);
      expect(find.text('Проверьте поля'), findsOneWidget);
    });
  });

  group('AppSearchField', () {
    testWidgets('очистка вызывает onClear', (tester) async {
      final controller = TextEditingController(text: 'руб');
      addTearDown(controller.dispose);
      var cleared = 0;
      await tester.pumpWidget(
        testApp(
          AppSearchField(
            controller: controller,
            label: 'Поиск',
            onClear: () => cleared++,
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Очистить'));
      expect(cleared, 1);
    });

    testWidgets('тултип крестика — плашка AppTooltip с фоном (22.65)', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'руб');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        testApp(AppSearchField(controller: controller, label: 'Поиск')),
      );
      await tester.pump();

      // Сырой shadcn Tooltip рисовал голый текст без фона.
      expect(find.byType(AppTooltip), findsOneWidget);

      final scheme = AppTheme.of(tester.element(find.byType(AppSearchField)))
          .colorScheme;
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.byIcon(shadcn.LucideIcons.x)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final surface = find.ancestor(
        of: find.text('Очистить'),
        matching: find.byType(DecoratedBox),
      );
      expect(surface, findsWidgets);
      final decorations = tester
          .widgetList<DecoratedBox>(surface)
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .toList();
      expect(decorations.any((d) => d.color == scheme.inverseSurface), isTrue);
      await gesture.removePointer();
    });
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

  group('AppMultiSelect: кнопка Готово (28.5)', () {
    testWidgets('футер: сброс слева, «Готово» справа закрывает попап', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Set<String> selected = <String>{};
      await tester.pumpWidget(
        testApp(
          Center(
            child: SizedBox(
              width: 300,
              child: StatefulBuilder(
                builder: (context, setState) => AppMultiSelect<String>(
                  items: const [
                    AppSelectItem(value: 'a', label: 'Актив A'),
                    AppSelectItem(value: 'b', label: 'Актив B'),
                  ],
                  values: selected,
                  placeholder: 'Все активы',
                  doneLabel: 'Готово',
                  onChanged: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byType(AppMultiSelect<String>));
      await tester.pumpAndSettle();

      final reset = find.text('Сбросить');
      final done = find.text('Готово');
      expect(reset, findsOneWidget);
      expect(done, findsOneWidget);
      expect(
        tester.getRect(reset).center.dy,
        closeTo(tester.getRect(done).center.dy, 1),
      );
      expect(
        tester.getRect(done).right,
        greaterThan(tester.getRect(reset).right),
      );

      await tester.tap(find.text('Актив A'));
      await tester.pumpAndSettle();
      expect(selected, {'a'});

      await tester.tap(done);
      await tester.pumpAndSettle();
      expect(find.text('Готово'), findsNothing);
      expect(selected, {'a'});
    });
  });

  group('AppMultiSelect: высокий список (22.80)', () {
    testWidgets('скроллится, последний пункт достижим, футер закреплён', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      Set<String> selected = <String>{};
      final items = <AppSelectItem<String>>[
        for (var i = 1; i <= 20; i++)
          AppSelectItem<String>(
            value: 'item$i',
            label: 'Актив $i',
            subtitle: 'RUB',
            group: i <= 7
                ? 'Счета'
                : i <= 14
                ? 'Инвестиции'
                : 'Недвижимость',
          ),
      ];
      await tester.pumpWidget(
        testApp(
          Center(
            child: SizedBox(
              width: 300,
              child: StatefulBuilder(
                builder: (context, setState) => AppMultiSelect<String>(
                  items: items,
                  values: selected,
                  placeholder: 'Все активы',
                  resetLabel: 'Сбросить',
                  onChanged: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Все активы'));
      await tester.pumpAndSettle();

      // Высокий список не переполняет попап: он прокручивается.
      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsWidgets);

      final scrollable = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(
        find.text('Актив 20 · RUB'),
        120,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Актив 20 · RUB'));
      await tester.pump();
      expect(selected, contains('item20'));

      // Футер сброса остаётся видимым и работает.
      await tester.tap(find.text('Сбросить'));
      await tester.pump();
      expect(selected, isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  group('AppMultiSelect: длинный список (22.80)', () {
    testWidgets('360x640/1.3: попап прокручивается, последний пункт достижим', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final selected = <int>{};
      final items = <AppSelectItem<int>>[
        for (var i = 1; i <= 20; i++)
          AppSelectItem<int>(
            value: i,
            label: 'Актив $i',
            subtitle: 'Счёт',
            group: i <= 10 ? 'Счета' : 'Инвестиции',
          ),
      ];
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: 328,
                child: StatefulBuilder(
                  builder: (context, setState) => AppMultiSelect<int>(
                    items: items,
                    values: selected,
                    placeholder: 'Все активы',
                    onChanged: (value) => setState(
                      () => selected
                        ..clear()
                        ..addAll(value),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Все активы'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final last = find.text('Актив 20 · Счёт');
      await tester.scrollUntilVisible(
        last,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(last);
      await tester.pumpAndSettle();
      expect(selected, contains(20));
      expect(tester.takeException(), isNull);
    });
  });

  group('AppDatePickerField', () {
    testWidgets('календарь открывается диалогом без исключений', (
      tester,
    ) async {
      // Регрессия: диалог shadcn открывается в корневом Overlay выше
      // AppShadcnLocalTheme, поэтому локализация shadcn должна стоять в корне
      // MaterialApp (иначе ShadcnLocalizations.of → null check).
      await tester.pumpWidget(
        testApp(
          AppDatePickerField(
            label: 'Дата',
            valueText: '13.12.2026',
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            onChanged: (_) {},
          ),
        ),
      );
      final errors = <FlutterErrorDetails>[];
      final oldOnError = FlutterError.onError;
      FlutterError.onError = errors.add;
      await tester.tap(find.byType(AppDatePickerField));
      await tester.pumpAndSettle();
      FlutterError.onError = oldOnError;

      expect(errors, isEmpty);
      expect(find.textContaining('2026'), findsWidgets);
    });
  });
}

void _noop() {}
