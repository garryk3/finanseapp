import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/app.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_navigation_bar.dart';
import 'package:finanseapp/uikit/app_navigation_rail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import 'test_app_locator.dart';

void main() {
  testWidgets('compact <600dp показывает NavigationBar', (tester) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 20));
    });

    expect(find.byType(AppNavigationBar), findsOneWidget);
    expect(find.byType(AppNavigationRail), findsNothing);
  });

  testWidgets('320dp + font scale 1.3 не даёт переполнения навигации', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 20));
    });

    expect(find.byType(AppNavigationBar), findsOneWidget);

    // Переходим на раздел с самой длинной подписью и проверяем геометрию:
    // подпись выбранного раздела должна целиком помещаться в бар.
    final router = GoRouter.of(tester.element(find.byType(AppNavigationBar)));
    router.go('/operations');
    await tester.pumpAndSettle();

    final label = find.descendant(
      of: find.byType(AppNavigationBar),
      matching: find.text(l10n.navOperations),
    );
    final bar = find.byType(AppNavigationBar);
    expect(
      tester.getRect(label).bottom,
      lessThanOrEqualTo(tester.getRect(bar).bottom),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('360dp при обычном шрифте показывает все подписи', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 20));
    });

    expect(
      tester
          .widget<shadcn.NavigationBar>(find.byType(shadcn.NavigationBar))
          .labelType,
      shadcn.NavigationLabelType.all,
    );
    for (final label in [
      l10n.navOperations,
      l10n.navAssets,
      l10n.navGoals,
      l10n.navMore,
    ]) {
      expect(
        find.descendant(
          of: find.byType(AppNavigationBar),
          matching: find.text(label),
        ),
        findsOneWidget,
        reason: label,
      );
    }
  });

  testWidgets('320dp/1.3: пункты меню не смещаются при выборе (23.6)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 20));
    });

    final bar = find.byType(AppNavigationBar);
    final items = find.descendant(
      of: bar,
      matching: find.byType(shadcn.NavigationItem),
    );
    expect(items, findsNWidgets(5));
    final before = [for (var i = 0; i < 5; i++) tester.getRect(items.at(i))];
    for (final label in [
      l10n.navOperations,
      l10n.navAssets,
      l10n.navGoals,
      l10n.navMore,
      l10n.navDashboard,
    ]) {
      final labelFinder = find.descendant(of: bar, matching: find.text(label));
      expect(labelFinder, findsOneWidget, reason: label);
      await tester.tap(labelFinder);
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        final rect = tester.getRect(items.at(i));
        expect(rect.left, closeTo(before[i].left, 0.5), reason: label);
        expect(rect.top, closeTo(before[i].top, 0.5), reason: label);
        expect(rect.width, closeTo(before[i].width, 0.5), reason: label);
        expect(rect.height, closeTo(before[i].height, 0.5), reason: label);
      }
      expect(tester.takeException(), isNull, reason: label);
    }
  });

  testWidgets('medium >=600dp показывает NavigationRail', (tester) async {
    tester.view.physicalSize = const Size(900, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final locator = await buildTestLocator();
    await tester.pumpWidget(FinanseApp(locator: locator));
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 20));
    });

    expect(find.byType(AppNavigationRail), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsNothing);
  });
}
