import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/database/daos/cashflow_dao.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/presentation/app_period_field.dart';
import 'package:flutter_uikit/flutter_uikit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/core/database/database_fixtures.dart';
import 'helpers/test_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('аналитика открывается из «Ещё» и переключает период', (
    tester,
  ) async {
    final l10n = await loadL10n();
    final locator = await pumpApp(tester);
    await openAnalytics(tester, l10n);

    expect(find.text(l10n.analyticsTitle), findsWidgets);
    expect(find.text(l10n.analyticsNoAssetsTitle), findsOneWidget);

    // Поле периода (22.37): тап открывает диалог, пресет «Год» применяет.
    await tester.tap(find.byType(AppPeriodField));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.analyticsPeriodYear));
    await tester.pumpAndSettle();

    expect(find.text(l10n.analyticsNoAssetsTitle), findsOneWidget);
    await shutdownApp(tester, locator);
  });

  testWidgets('аналитика показывает денежный поток и категории', (
    tester,
  ) async {
    final l10n = await loadL10n();
    final db = openE2eDatabase();
    await createAccount(db, name: 'Вклад', openingValueMinor: 100000);
    final incomeCategoryId = await categoryId(db, CashflowKind.income);
    final incomeCategoryName = (await (db.select(
      db.categories,
    )..where((row) => row.id.equals(incomeCategoryId))).getSingle()).name;
    await db.cashflowDao.create(
      CashflowEntryInput(
        kind: CashflowKind.income,
        categoryId: incomeCategoryId,
        amountMinor: 100000,
        currencyCode: 'RUB',
        occurredOn: db.today(),
        rateToRub: Decimal.one,
        amountRubMinor: 100000,
        affectsBalance: false,
      ),
    );
    final locator = await pumpApp(tester, database: db);
    await openAnalytics(tester, l10n);

    expect(find.text(l10n.analyticsCashflowTitle), findsOneWidget);
    final vertical = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.text(l10n.analyticsCategoriesTitle),
      400,
      scrollable: vertical,
    );
    expect(find.text(l10n.analyticsCategoriesTitle), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining(incomeCategoryName),
      200,
      scrollable: vertical,
    );
    expect(find.textContaining(incomeCategoryName), findsOneWidget);
    // Поднимаемся к фильтру вида денежного потока.
    tester.state<ScrollableState>(vertical.first).position.jumpTo(0);
    await tester.pumpAndSettle();
    final incomeTab = find.descendant(
      of: find.byType(AppSegmentedControl<CashflowKind?>),
      matching: find.text(l10n.analyticsCashflowIncome),
    );
    expect(incomeTab, findsOneWidget);
    await tester.tap(incomeTab);
    await tester.pumpAndSettle();
    expect(find.textContaining(incomeCategoryName), findsOneWidget);
    expect(find.text(l10n.analyticsNoAssetsTitle), findsNothing);

    await shutdownApp(tester, locator);
  });
}
