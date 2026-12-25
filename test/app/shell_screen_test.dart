import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/app.dart';
import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/core/features/assets/ui/account_form_screen.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_screen.dart';
import 'package:finanseapp/core/features/settings/ui/more_screen.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_floating_action_button.dart';
import 'package:finanseapp/uikit/app_navigation_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import 'test_app_locator.dart';

void main() {
  testWidgets('compact <600dp показывает плавающий NavigationBar', (
    tester,
  ) async {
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
    expect(
      tester
          .widget<shadcn.NavigationBar>(find.byType(shadcn.NavigationBar))
          .labelType,
      shadcn.NavigationLabelType.none,
    );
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

    final bar = find.byType(AppNavigationBar);
    expect(bar, findsOneWidget);
    final barRect = tester.getRect(bar);
    final items = find.descendant(
      of: bar,
      matching: find.byType(shadcn.NavigationItem),
    );
    expect(items, findsNWidgets(6));
    // Шесть иконок без подписей помещаются в 320dp/1.3 без overflow.
    for (var i = 0; i < 6; i++) {
      final itemRect = tester.getRect(items.at(i));
      expect(itemRect.left, greaterThanOrEqualTo(barRect.left - 0.5));
      expect(itemRect.right, lessThanOrEqualTo(barRect.right + 0.5));
      expect(itemRect.top, greaterThanOrEqualTo(barRect.top - 0.5));
      expect(itemRect.bottom, lessThanOrEqualTo(barRect.bottom + 0.5));
      // Шесть пунктов на 320dp сохраняют хит-зону ≥48dp.
      expect(itemRect.width, greaterThanOrEqualTo(48 - 0.5));
    }
    expect(find.byTooltip(l10n.navOperations), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('360dp: шесть пунктов с tooltip, без текстовых подписей (24.1)', (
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

    final bar = find.byType(AppNavigationBar);
    for (final label in [
      l10n.navDashboard,
      l10n.navOperations,
      l10n.navAssets,
      l10n.navAnalytics,
      l10n.navGoals,
      l10n.navMore,
    ]) {
      expect(find.byTooltip(label), findsOneWidget, reason: label);
      expect(
        find.descendant(of: bar, matching: find.text(label)),
        findsNothing,
        reason: label,
      );
    }
    // Пилюля плавающая: уже экрана, с отступами от краёв (24.1).
    final clip = find
        .descendant(of: bar, matching: find.byType(ClipRRect))
        .first;
    final pillRect = tester.getRect(clip);
    final screenRect = tester.getRect(bar);
    expect(pillRect.width, lessThan(screenRect.width));
    expect(pillRect.left, closeTo(screenRect.left + AppSpacing.md, 0.5));
    expect(pillRect.right, closeTo(screenRect.right - AppSpacing.md, 0.5));
  });

  testWidgets('320dp/1.3: выбор любого пункта не смещает иконки (23.6/24.1)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
    final labels = [
      l10n.navDashboard,
      l10n.navOperations,
      l10n.navAssets,
      l10n.navAnalytics,
      l10n.navGoals,
      l10n.navMore,
    ];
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
    expect(items, findsNWidgets(6));
    final scheme = AppTheme.of(tester.element(bar)).colorScheme;
    final before = [for (var i = 0; i < 6; i++) tester.getRect(items.at(i))];

    for (var i = 0; i < 6; i++) {
      expect(find.byTooltip(labels[i]), findsOneWidget, reason: labels[i]);
      await tester.tap(items.at(i));
      await tester.pumpAndSettle();
      // Активный пункт выделяется primary-иконкой (без заливки контейнера).
      final activeIcons = tester
          .widgetList<AppIcon>(
            find.descendant(of: items.at(i), matching: find.byType(AppIcon)),
          )
          .toList();
      expect(activeIcons.single.color, scheme.primary, reason: labels[i]);
      for (var j = 0; j < 6; j++) {
        final rect = tester.getRect(items.at(j));
        expect(rect.left, closeTo(before[j].left, 0.5), reason: labels[j]);
        expect(rect.top, closeTo(before[j].top, 0.5), reason: labels[j]);
        expect(rect.width, closeTo(before[j].width, 0.5), reason: labels[j]);
        expect(rect.height, closeTo(before[j].height, 0.5), reason: labels[j]);
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    '27.1: явный тап по «Главной» с другой вкладки открывает Главную',
    (tester) async {
      tester.view.physicalSize = const Size(400, 860);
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

      final bar = find.byType(AppNavigationBar);
      final items = find.descendant(
        of: bar,
        matching: find.byType(shadcn.NavigationItem),
      );
      // Главная → Аналитика → Операции → явный тап по Главной.
      await tester.tap(items.at(3));
      await tester.pumpAndSettle();
      await tester.tap(items.at(1));
      await tester.pumpAndSettle();
      await tester.tap(items.at(0));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byTooltip(l10n.navDashboard), findsOneWidget);
      expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '27.1: тап по «Главной» с вложенного экрана другой ветки открывает Главную',
    (tester) async {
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

      final router = GoRouter.of(tester.element(find.byType(AppNavigationBar)));
      router.go(AppRoutes.keyRates);
      await tester.pumpAndSettle();
      expect(find.byType(MoreScreen), findsNothing);

      final bar = find.byType(AppNavigationBar);
      final items = find.descendant(
        of: bar,
        matching: find.byType(shadcn.NavigationItem),
      );
      await tester.tap(items.at(0));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byIcon(shadcn.LucideIcons.arrowLeft), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '24.1.1: форма нового счёта — кнопка сохранения над баром и доступна',
    (tester) async {
      tester.view.physicalSize = const Size(400, 860);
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

      final router = GoRouter.of(tester.element(find.byType(AppNavigationBar)));
      router.go(AppRoutes.accountNew);
      await tester.pumpAndSettle();
      expect(find.byType(AccountFormScreen), findsOneWidget);

      final scrollable = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(AccountFormScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pumpAndSettle();

      final save = find.text(l10n.commonSave);
      expect(save, findsOneWidget);
      final buttonRect = tester.getRect(
        find.ancestor(of: save, matching: find.byType(AppButton)),
      );
      final barRect = tester.getRect(find.byType(AppNavigationBar));
      // Кнопка не скрыта за баром: остаётся зазор AppSpacing.md над ним.
      expect(
        buttonRect.bottom,
        lessThanOrEqualTo(barRect.top - AppSpacing.md + 0.5),
      );
    },
  );

  testWidgets('24.1: FAB на Операциях поднят над плавающим баром', (
    tester,
  ) async {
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

    final router = GoRouter.of(tester.element(find.byType(AppNavigationBar)));
    router.go('/operations');
    await tester.pumpAndSettle();

    final fabRect = tester.getRect(find.byType(AppFloatingActionButton));
    final barRect = tester.getRect(find.byType(AppNavigationBar));
    expect(barRect.bottom, closeTo(860, 0.5));
    // FAB над баром с зазором AppSpacing.md (24.1).
    expect(fabRect.bottom, closeTo(barRect.top - AppSpacing.md, 0.5));
    expect(fabRect.overlaps(barRect), isFalse);
  });

  testWidgets(
    'medium >=600dp: бар всё ещё снизу, без бокового rail, ширина ограничена (24.1)',
    (tester) async {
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

      final bar = find.byType(AppNavigationBar);
      expect(bar, findsOneWidget);
      // Никакого бокового rail — только нижний бар.
      expect(find.byType(shadcn.NavigationRail), findsNothing);
      final barRect = tester.getRect(bar);
      expect(barRect.bottom, closeTo(860, 0.5));
      // На широком экране «пилюля» не растягивается на всю ширину.
      final clip = find
          .descendant(of: bar, matching: find.byType(ClipRRect))
          .first;
      final pillRect = tester.getRect(clip);
      expect(pillRect.width, closeTo(AppNavigationBar.maxWidth, 0.5));
      expect(pillRect.center.dx, closeTo(450, 0.5));
    },
  );
}
