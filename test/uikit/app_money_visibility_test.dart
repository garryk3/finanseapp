// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:finanseapp/uikit/app_amount_blur.dart';
import 'package:finanseapp/uikit/app_goal_card.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Скоуп видимости сумм и блюр (D21.4).
Widget _host({required bool hidden, required Widget child}) => shadcn.ShadcnApp(
  home: AppMoneyVisibility(
    hidden: hidden,
    child: shadcn.Scaffold(child: Center(child: child)),
  ),
);

Widget _scaledHost({
  required bool hidden,
  required Widget child,
  double width = 260,
}) => shadcn.ShadcnApp(
  home: MediaQuery(
    data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
    child: AppMoneyVisibility(
      hidden: hidden,
      child: shadcn.Scaffold(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  ),
);

Widget _alignHost({
  required bool hidden,
  required Widget child,
  TextDirection direction = TextDirection.ltr,
}) => shadcn.ShadcnApp(
  home: Directionality(
    textDirection: direction,
    child: AppMoneyVisibility(
      hidden: hidden,
      child: shadcn.Scaffold(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            key: const ValueKey('alignBox'),
            width: 200,
            child: child,
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('AppMoneyVisibility.of по умолчанию false без провайдера', (
    tester,
  ) async {
    late bool value;
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        home: Builder(
          builder: (context) {
            value = AppMoneyVisibility.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(value, isFalse);
  });

  testWidgets('AppMoneyVisibility.of возвращает состояние провайдера', (
    tester,
  ) async {
    late bool value;
    await tester.pumpWidget(
      _host(
        hidden: true,
        child: Builder(
          builder: (context) {
            value = AppMoneyVisibility.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(value, isTrue);
  });

  testWidgets('AppMoneyText виден без блюра при показанных суммах', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(hidden: false, child: const AppMoneyText('1 000,00 ₽')),
    );

    expect(find.text('1 000,00 ₽'), findsOneWidget);
    expect(find.byType(ImageFiltered), findsNothing);
  });

  testWidgets('AppMoneyText: точки вместо суммы и семантика скрыта (22.25)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        hidden: true,
        child: const AppMoneyText(
          '1 000,00 ₽',
          semanticsLabel: 'Итог: 1 000,00 ₽',
        ),
      ),
    );

    // Суммы нет ни визуально (6 крупных точек), ни в дереве.
    expect(find.text('1 000,00 ₽'), findsNothing);
    expect(find.text(AppAmountBlur.hiddenDots), findsOneWidget);
    expect(find.byType(ImageFiltered), findsNothing);
    expect(
      tester.getSemantics(find.byType(AppAmountBlur)).flagsCollection.isHidden,
      isTrue,
    );
    handle.dispose();
  });

  testWidgets('AppMoneyText остаётся читаемым для семантики при показе', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(hidden: false, child: const AppMoneyText('1 000,00 ₽')),
    );

    expect(
      tester.getSemantics(find.byType(AppAmountBlur)).flagsCollection.isHidden,
      isFalse,
    );
    handle.dispose();
  });

  testWidgets('AppAmountBlur прозрачен при показанных суммах', (tester) async {
    await tester.pumpWidget(
      _host(hidden: false, child: const AppAmountBlur(child: Text('42'))),
    );

    expect(find.byType(ImageFiltered), findsNothing);
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('AppAmountBlur: точки и семантика скрыта при hidden (22.25)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        hidden: true,
        child: const AppAmountBlur(
          child: Text('42', semanticsLabel: 'Сорок два'),
        ),
      ),
    );

    expect(find.byType(ImageFiltered), findsNothing);
    expect(find.text('42'), findsNothing);
    expect(find.text(AppAmountBlur.hiddenDots), findsOneWidget);
    // Фиксированная длина независимо от значения.
    expect(AppAmountBlur.hiddenDots.length, 6);
    expect(
      tester.getSemantics(find.byType(AppAmountBlur)).flagsCollection.isHidden,
      isTrue,
    );
    handle.dispose();
  });

  testWidgets('23.8: AppMoneyText сохраняет размер при скрытии (роль, 1.3)', (
    tester,
  ) async {
    const style = TextStyle(
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w600,
    );
    Widget child() => AppMoneyText(
      '123 456,78 ₽',
      style: style,
      maxLines: 2,
      semanticsLabel: 'Итог: 123 456,78 ₽',
    );
    await tester.pumpWidget(_scaledHost(hidden: false, child: child()));
    await tester.pump();
    final visibleSize = tester.getSize(find.byType(AppMoneyText));

    await tester.pumpWidget(_scaledHost(hidden: true, child: child()));
    await tester.pump();
    final hiddenSize = tester.getSize(find.byType(AppMoneyText));
    expect(hiddenSize.width, closeTo(visibleSize.width, 0.5));
    expect(hiddenSize.height, closeTo(visibleSize.height, 0.5));
    expect(find.text('123 456,78 ₽'), findsNothing);

    final dots = tester.widget<Text>(find.text(AppAmountBlur.hiddenDots));
    expect(dots.style?.fontSize, style.fontSize);
    expect(dots.style?.height, style.height);
    expect(dots.style?.fontWeight, style.fontWeight);
  });

  testWidgets('23.8: AppText в AppAmountBlur сохраняет переносы и высоту', (
    tester,
  ) async {
    Widget child() => const AppAmountBlur(
      child: AppText(
        'Очень длинная сумма 123 456 789,00 ₽ с переносом',
        style: TextStyle(fontSize: 13, height: 1.35),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
    await tester.pumpWidget(
      _scaledHost(hidden: false, child: child(), width: 180),
    );
    await tester.pump();
    final visible = tester.getSize(find.byType(AppAmountBlur));

    await tester.pumpWidget(
      _scaledHost(hidden: true, child: child(), width: 180),
    );
    await tester.pump();
    final hidden = tester.getSize(find.byType(AppAmountBlur));
    expect(hidden.width, closeTo(visible.width, 0.5));
    expect(hidden.height, closeTo(visible.height, 0.5));
    expect(find.textContaining('123 456 789'), findsNothing);
  });

  testWidgets('23.8: AppGoalCard не меняет высоту при скрытии сумм', (
    tester,
  ) async {
    Widget child() => AppGoalCard(
      name: 'Цель',
      progressText: '12 345,67 ₽',
      targetText: '100 000,00 ₽',
      ratio: 0.12,
      statusLabel: 'В процессе',
      deadlineText: 'до 01.01.2027',
    );
    await tester.pumpWidget(
      _scaledHost(hidden: false, child: child(), width: 320),
    );
    await tester.pump();
    final visible = tester.getSize(find.byType(AppGoalCard));

    await tester.pumpWidget(
      _scaledHost(hidden: true, child: child(), width: 320),
    );
    await tester.pump();
    final hidden = tester.getSize(find.byType(AppGoalCard));
    expect(hidden.height, closeTo(visible.height, 0.5));
    expect(hidden.width, closeTo(visible.width, 0.5));
    expect(find.text('12 345,67 ₽'), findsNothing);
    expect(find.text(AppAmountBlur.hiddenDots), findsNWidgets(2));
  });

  group('26.6: маска повторяет выравнивание исходной суммы', () {
    bool isLeft(TextAlign align, TextDirection dir) =>
        align == TextAlign.left ||
        (align == TextAlign.start && dir == TextDirection.ltr) ||
        (align == TextAlign.end && dir == TextDirection.rtl);
    bool isRight(TextAlign align, TextDirection dir) =>
        align == TextAlign.right ||
        (align == TextAlign.start && dir == TextDirection.rtl) ||
        (align == TextAlign.end && dir == TextDirection.ltr);

    for (final align in [
      TextAlign.left,
      TextAlign.center,
      TextAlign.right,
      TextAlign.start,
      TextAlign.end,
    ]) {
      for (final dir in [TextDirection.ltr, TextDirection.rtl]) {
        testWidgets('AppMoneyText ${align.name}/${dir.name}', (tester) async {
          await tester.pumpWidget(
            _alignHost(
              hidden: true,
              direction: dir,
              child: AppMoneyText('1 000,00 ₽', textAlign: align),
            ),
          );
          final box = tester.getRect(find.byKey(const ValueKey('alignBox')));
          final dots = tester.getRect(find.text(AppAmountBlur.hiddenDots));
          if (align == TextAlign.center) {
            expect(dots.center.dx, closeTo(box.center.dx, 0.5));
          } else if (isLeft(align, dir)) {
            expect(dots.left, closeTo(box.left, 0.5));
          } else if (isRight(align, dir)) {
            expect(dots.right, closeTo(box.right, 0.5));
          }
        });
      }
    }

    testWidgets('fallback-маска без текстового child следует textAlign', (
      tester,
    ) async {
      for (final (align, check) in <(TextAlign, bool Function(Rect, Rect))>[
        (TextAlign.left, (dots, box) => dots.left == box.left),
        (TextAlign.center, (dots, box) => dots.center.dx == box.center.dx),
        (TextAlign.right, (dots, box) => dots.right == box.right),
      ]) {
        await tester.pumpWidget(
          _alignHost(
            hidden: true,
            child: AppAmountBlur(
              textAlign: align,
              child: const SizedBox(key: ValueKey('fallbackChild'), height: 20),
            ),
          ),
        );
        final box = tester.getRect(find.byKey(const ValueKey('alignBox')));
        final dots = tester.getRect(find.text(AppAmountBlur.hiddenDots));
        expect(check(dots, box), isTrue, reason: align.name);
      }

      await tester.pumpWidget(
        _alignHost(
          hidden: true,
          direction: TextDirection.rtl,
          child: AppAmountBlur(
            textAlign: TextAlign.right,
            child: const SizedBox(key: ValueKey('fallbackChild'), height: 20),
          ),
        ),
      );
      final box = tester.getRect(find.byKey(const ValueKey('alignBox')));
      final dots = tester.getRect(find.text(AppAmountBlur.hiddenDots));
      // Physical right в RTL остаётся правым краем.
      expect(dots.right, closeTo(box.right, 0.5));
    });

    testWidgets('переключение скрытия не меняет область и выравнивание', (
      tester,
    ) async {
      const align = TextAlign.right;
      await tester.pumpWidget(
        _alignHost(
          hidden: false,
          child: const AppMoneyText('1 000,00 ₽', textAlign: align),
        ),
      );
      final visibleRect = tester.getRect(find.byType(AppMoneyText));
      await tester.pumpWidget(
        _alignHost(
          hidden: true,
          child: const AppMoneyText('1 000,00 ₽', textAlign: align),
        ),
      );
      final hiddenRect = tester.getRect(find.byType(AppMoneyText));
      final box = tester.getRect(find.byKey(const ValueKey('alignBox')));
      final dots = tester.getRect(find.text(AppAmountBlur.hiddenDots));
      expect(hiddenRect, visibleRect);
      expect(dots.right, closeTo(box.right, 0.5));
    });
  });
}
