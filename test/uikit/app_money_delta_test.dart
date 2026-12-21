// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/uikit/app_money_delta.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Семантика дельты под `AppMoneyVisibility` (22.10): внешний узел
/// `Semantics(label:)` не должен отдавать скрытую сумму TalkBack'у.
Widget _host({required bool hidden}) => shadcn.ShadcnApp(
  home: AppMoneyVisibility(
    hidden: hidden,
    child: const shadcn.Scaffold(
      child: Center(
        child: AppMoneyDelta(
          formattedDelta: '+1 000,00 ₽',
          directionLabel: 'увеличение',
          tone: AppMoneyTone.income,
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('AppMoneyDelta: сумма в семантике при показанных суммах', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(hidden: false));

    expect(find.text('+1 000,00 ₽'), findsOneWidget);
    expect(find.byType(ImageFiltered), findsNothing);
    expect(
      tester.getSemantics(find.byType(AppMoneyDelta)).label,
      '+1 000,00 ₽, увеличение',
    );
    handle.dispose();
  });

  testWidgets('AppMoneyDelta: скрытая сумма не попадает в семантику', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(hidden: true));

    // 22.25: вместо суммы — точки; в дереве суммы нет.
    expect(find.text('+1 000,00 ₽'), findsNothing);
    expect(find.text('••••••'), findsOneWidget);
    expect(find.byType(ImageFiltered), findsNothing);
    // Остаётся только направление — без денежной суммы.
    expect(tester.getSemantics(find.byType(AppMoneyDelta)).label, 'увеличение');
    handle.dispose();
  });
}
