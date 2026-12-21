// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:finanseapp/uikit/app_amount_blur.dart';
import 'package:finanseapp/uikit/app_money_text.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Скоуп видимости сумм и блюр (D21.4).
Widget _host({required bool hidden, required Widget child}) => shadcn.ShadcnApp(
  home: AppMoneyVisibility(
    hidden: hidden,
    child: shadcn.Scaffold(child: Center(child: child)),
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
}
