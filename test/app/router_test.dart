import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/app.dart';
import 'package:finanseapp/core/di/service_locator.dart';
import 'package:finanseapp/core/features/analytics/logic/analytics_periods.dart';
import 'package:finanseapp/core/features/analytics/ui/analytics_view_model.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/features/assets/ui/assets_screen.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_screen.dart';
import 'package:finanseapp/core/features/transactions/ui/transactions_screen.dart';
import 'package:finanseapp/app/shell_screen.dart';
import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/presentation/app_period_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import 'test_app_locator.dart';

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  Future<GoRouter> pumpApp(
    WidgetTester tester, {
    void Function(ServiceLocator locator)? onLocator,
  }) async {
    final locator = await buildTestLocator();
    onLocator?.call(locator);
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();
    addTearDown(() async {
      // Закрываем drift-стримы до проверки pending timers.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 10));
    });
    return GoRouter.of(tester.element(find.byType(ShellScreen)));
  }

  testWidgets('невалидный id и unknown route ведут в NotFound', (tester) async {
    final router = await pumpApp(tester);

    router.go('/assets/abc');
    await tester.pumpAndSettle();
    expect(find.text(l10n.notFoundTitle), findsWidgets);

    router.go('/assets/0');
    await tester.pumpAndSettle();
    expect(find.text(l10n.notFoundTitle), findsWidgets);

    router.go('/no-such-page');
    await tester.pumpAndSettle();
    expect(find.text(l10n.notFoundTitle), findsWidgets);

    router.go('/transactions/transfer/abc/edit');
    await tester.pumpAndSettle();
    expect(find.text(l10n.notFoundTitle), findsWidgets);
  });

  testWidgets('malformed query не роняет экран', (tester) async {
    final router = await pumpApp(tester);

    router.go('/operations?tab=unknown&id=abc');
    await tester.pumpAndSettle();

    expect(find.text(l10n.cashflowEmptyTitle), findsOneWidget);
  });

  testWidgets('детализация: malformed query не роняет экран', (tester) async {
    final router = await pumpApp(tester);

    router.go('/more/analytics/details?period=nope&kind=other&categoryId=abc');
    await tester.pumpAndSettle();

    // Заголовок + текущий пункт крошек «Детализация» (22.46).
    expect(find.text(l10n.analyticsDetailsTitle), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('детализация: period из query выбирает период (22.37)', (
    tester,
  ) async {
    final router = await pumpApp(tester);

    router.go('/more/analytics/details?period=year&kind=income&categoryId=1');
    await tester.pumpAndSettle();

    // Поле периода показывает точный интервал токена year из query;
    // конец всех пресетов — сегодня (22.37/22.80).
    final today = LocalDate.fromDateTime(DateTime.now());
    final day = today.day.toString().padLeft(2, '0');
    final month = today.month.toString().padLeft(2, '0');
    expect(
      find.text('01.01.${today.year}–$day.$month.${today.year}'),
      findsOneWidget,
    );
    expect(find.text(l10n.analyticsPeriodMonth), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('24.17: системный Back возвращает по истории веток shell', (
    tester,
  ) async {
    final router = await pumpApp(tester);
    router.go(AppRoutes.assets);
    await tester.pumpAndSettle();
    expect(find.byType(AssetsScreen), findsOneWidget);
    expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsNothing);
  });

  testWidgets(
    '24.16: первый переход Главная → Активы показывает стрелку назад',
    (tester) async {
      final router = await pumpApp(tester);
      expect(find.byType(DashboardScreen), findsOneWidget);

      router.go(AppRoutes.assets);
      await tester.pumpAndSettle();
      expect(find.byType(AssetsScreen), findsOneWidget);
      expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsOneWidget);

      await tester.tap(find.byIcon(shadcn.LucideIcons.arrowLeft));
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsNothing);
    },
  );

  testWidgets(
    '24.15: со страницы активов можно вернуться на предыдущий экран',
    (tester) async {
      final router = await pumpApp(tester);

      router.go(AppRoutes.operationsTab(tab: 'transactions'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionsScreen), findsOneWidget);
      // Первый переход Главная → Операции уже в истории shell.
      expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsOneWidget);

      router.go(AppRoutes.assets);
      await tester.pumpAndSettle();
      expect(find.byType(AssetsScreen), findsOneWidget);
      expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsOneWidget);

      await tester.tap(find.byIcon(shadcn.LucideIcons.arrowLeft));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionsScreen), findsOneWidget);
      // История shell хранит и предыдущий переход: Операции → назад на Главную.
      expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsOneWidget);
      await tester.tap(find.byIcon(shadcn.LucideIcons.arrowLeft));
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsNothing);
    },
  );

  testWidgets('аналитика сохраняет фильтры после возврата с детализации', (
    tester,
  ) async {
    late ServiceLocator locator;
    late AnalyticsViewModel analytics;
    final router = await pumpApp(
      tester,
      onLocator: (value) {
        locator = value;
        analytics = value.get<AnalyticsViewModel>();
      },
    );

    router.go(AppRoutes.analytics);
    await tester.pumpAndSettle();

    // Период «Год» — пресетом диалога поля периода (22.37).
    await tester.tap(find.byType(AppPeriodField));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.analyticsPeriodYear));
    await tester.pumpAndSettle();
    analytics.cashflowKind.value = CashflowKind.income;
    analytics.categoryId.value = 42;
    await tester.pumpAndSettle();
    // Пресет диалога — period.year (не customRange), конец — сегодня.
    final today = LocalDate.fromDateTime(DateTime.now());
    final yearRange = DateRange(start: LocalDate(today.year, 1, 1), end: today);
    expect(analytics.customRange.value, isNull);
    expect(analytics.period.value, AnalyticsPeriod.year);
    expect(analytics.effectiveRange, yearRange);

    router.push(AppRoutes.analyticsDetails);
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();

    expect(analytics.customRange.value, isNull);
    expect(analytics.period.value, AnalyticsPeriod.year);
    expect(analytics.effectiveRange, yearRange);
    expect(analytics.cashflowKind.value, CashflowKind.income);
    expect(analytics.categoryId.value, 42);
    expect(identical(locator.get<AnalyticsViewModel>(), analytics), isTrue);
  });

  test('AnalyticsViewModel зарегистрирован как singleton', () async {
    final locator = await buildTestLocator();
    final first = locator.get<AnalyticsViewModel>();
    final second = locator.get<AnalyticsViewModel>();
    expect(identical(first, second), isTrue);
    await locator.reset();
  });

  testWidgets('кнопка «На главную» возвращает на dashboard', (tester) async {
    final router = await pumpApp(tester);

    router.go('/no-such-page');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.notFoundHome));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  test('parseId принимает только положительные decimal id', () {
    expect(AppRoutes.parseId('42'), 42);
    expect(AppRoutes.parseId('0'), isNull);
    expect(AppRoutes.parseId('-1'), isNull);
    expect(AppRoutes.parseId('abc'), isNull);
    expect(AppRoutes.parseId(null), isNull);
    expect(AppRoutes.parseId('1.5'), isNull);
  });
}
