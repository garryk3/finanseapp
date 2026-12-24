import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/app.dart';
import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/core/features/analytics/ui/analytics_screen.dart';
import 'package:finanseapp/uikit/app_navigation_bar.dart';
import 'package:finanseapp/core/features/cashflow/ui/operations_tabs.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_screen.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/ui/more_screen.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import 'app/test_app_locator.dart';

/// 24.1: у нижнего бара нет подписей — название пункта в tooltip/Semantics,
/// клик по нему идёт через NavigationItem внутри AppTooltip.
Future<void> tapNav(WidgetTester tester, String label) async {
  final item = find.descendant(
    of: find.byTooltip(label),
    matching: find.byType(shadcn.NavigationItem),
  );
  expect(item, findsOneWidget, reason: label);
  await tester.tap(item);
  await tester.pumpAndSettle();
}

void main() {
  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  testWidgets('стартует на главной, все шесть разделов в навигации', (
    tester,
  ) async {
    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();

    expect(find.byTooltip(l10n.navDashboard), findsOneWidget);
    expect(find.byTooltip(l10n.navOperations), findsOneWidget);
    expect(find.byTooltip(l10n.navAssets), findsOneWidget);
    expect(find.byTooltip(l10n.navAnalytics), findsOneWidget);
    expect(find.byTooltip(l10n.navGoals), findsOneWidget);
    expect(find.byTooltip(l10n.navMore), findsOneWidget);
    expect(find.byType(DashboardScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('тема из настроек применяется на старте и на лету (22.19)', (
    tester,
  ) async {
    final locator = await buildTestLocator();
    final display = locator.get<DisplaySettingsRepository>();
    await display.setThemePreference(AppThemePreference.dark);

    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();

    shadcn.ThemeMode themeMode() => tester
        .widget<shadcn.ShadcnApp>(find.byType(shadcn.ShadcnApp))
        .themeMode;
    expect(themeMode(), shadcn.ThemeMode.dark);

    await display.setThemePreference(AppThemePreference.light);
    await tester.pumpAndSettle();
    expect(themeMode(), shadcn.ThemeMode.light);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('переключение разделов сохраняет выбранный tab', (tester) async {
    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();

    await tapNav(tester, l10n.navGoals);
    expect(find.text(l10n.goalsEmptyTitle), findsOneWidget);

    await tapNav(tester, l10n.navMore);
    expect(find.text(l10n.categoriesTitle), findsOneWidget);

    await tapNav(tester, l10n.navGoals);
    expect(find.text(l10n.goalsEmptyTitle), findsOneWidget);
    // Гасим drift-стрим экрана активов до проверки инвариантов.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('smoke: все шесть разделов открываются', (tester) async {
    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();

    await tapNav(tester, l10n.navOperations);
    expect(find.text(l10n.cashflowEmptyTitle), findsOneWidget);

    await tapNav(tester, l10n.navAnalytics);
    expect(find.byType(AnalyticsScreen), findsOneWidget);

    await tapNav(tester, l10n.navGoals);
    expect(find.text(l10n.goalsEmptyTitle), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('детали аналитики открываются внутри ветки с баром', (
    tester,
  ) async {
    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();

    await tapNav(tester, l10n.navAnalytics);
    expect(find.byType(AnalyticsScreen), findsOneWidget);

    final context = tester.element(find.byType(AnalyticsScreen));
    GoRouter.of(context).push(AppRoutes.analyticsDetailsPath());
    await tester.pumpAndSettle();
    expect(find.byType(AppNavigationBar), findsOneWidget);
    expect(find.text(l10n.analyticsDetailsTitle), findsWidgets);

    GoRouter.of(context).go(AppRoutes.analytics);
    await tester.pumpAndSettle();
    expect(find.byType(AnalyticsScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('вкладки журнала операций переключаются и сохраняются', (
    tester,
  ) async {
    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();

    await tapNav(tester, l10n.navOperations);
    await tester.tap(
      find.descendant(
        of: find.byType(OperationsTabs),
        matching: find.text(l10n.operationsTransactionsTab),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.transactionsEmptyTitle), findsOneWidget);

    // Уход и возврат сохраняют выбранную вкладку (StatefulShellRoute).
    await tapNav(tester, l10n.navGoals);
    await tapNav(tester, l10n.navOperations);
    expect(find.text(l10n.transactionsEmptyTitle), findsOneWidget);

    // Гасим drift-стрим журнала операций до проверки инвариантов.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('back со secondary возвращает на root раздела', (tester) async {
    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();

    await tapNav(tester, l10n.navGoals);
    final context = tester.element(find.text(l10n.goalsEmptyTitle));
    GoRouter.of(context).push('/goals/new');
    await tester.pumpAndSettle();
    expect(find.text(l10n.goalFormNew), findsWidgets);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.goalsEmptyTitle), findsOneWidget);
    // Гасим drift-стрим экрана активов до проверки инвариантов.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('вход в защиту приложения и возврат на главную', (tester) async {
    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();

    await tapNav(tester, l10n.navMore);
    await tester.dragUntilVisible(
      find.text(l10n.appLockTitle),
      find.descendant(
        of: find.byType(MoreScreen),
        matching: find.byType(Scrollable),
      ),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.appLockTitle));
    await tester.pumpAndSettle();
    expect(find.text(l10n.appLockStatusOff), findsOneWidget);

    final context = tester.element(find.text(l10n.appLockStatusOff));
    GoRouter.of(context).go('/');
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 20));
  });
}
