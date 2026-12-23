import 'package:finanseapp/app/app.dart';
import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/presentation/money_formatter.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/features/goals/domain/financial_goal.dart';
import 'package:finanseapp/core/features/notifications/data/notification_repository_impl.dart';
import 'package:finanseapp/core/features/notifications/domain/notification.dart';
import 'package:finanseapp/core/features/notifications/domain/notification_repository.dart';
import 'package:finanseapp/core/features/notifications/logic/notification_sync_service.dart';
import 'package:finanseapp/core/features/notifications/ui/notification_bell.dart';
import 'package:finanseapp/core/features/notifications/ui/notifications_screen.dart';
import 'package:finanseapp/core/features/notifications/ui/notifications_view_model.dart';
import 'package:finanseapp/core/features/assets/ui/account_details_screen.dart';
import 'package:finanseapp/core/features/recurring/domain/recurring_rule.dart';
import 'package:finanseapp/core/features/recurring/logic/recurring_generator.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_list_tile.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_navigation_bar.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import '../../../app/test_app_locator.dart';
import '../../database/database_fixtures.dart';

final class _Currencies implements CurrencyRepository {
  static const jpy = Currency(
    code: 'JPY',
    name: 'Иена',
    fractionDigits: 0,
    isPreset: false,
    isEnabled: true,
  );

  @override
  Stream<List<Currency>> watchAll() => Stream.value(const [jpy]);

  @override
  Future<List<Currency>> getEnabled() async => const [jpy];

  @override
  Future<int> countReferences(String code) async => 0;

  @override
  Future<void> createCustom(
    String code,
    String name,
    int fractionDigits,
  ) async {}

  @override
  Future<void> rename(String code, String name) async {}

  @override
  Future<void> setEnabled(String code, bool value) async {}

  @override
  Future<void> deleteIfUnused(String code) async {}
}

Future<void> _settleReal(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late AppDatabase db;
  late NotificationRepository repository;

  setUp(() {
    db = openTestDatabase();
    repository = NotificationRepositoryImpl(db.notificationsDao);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'репозиторий: dedupe, unread count, markRead, markAllRead, clearAll',
    () async {
      await repository.addIfAbsent(
        type: AppNotificationType.accountOverdue,
        occurredOn: LocalDate(2026, 11, 17),
        dedupeKey: 'overdue_1',
        payload: const {'accountId': 1, 'name': 'Вклад'},
      );
      await repository.addIfAbsent(
        type: AppNotificationType.accountOverdue,
        occurredOn: LocalDate(2026, 11, 17),
        dedupeKey: 'overdue_1',
        payload: const {'accountId': 1, 'name': 'Вклад'},
      );
      final list = await repository.watchAll().first;
      expect(list, hasLength(1));
      expect(await repository.watchUnreadCount().first, 1);

      await repository.markRead(list.single.id);
      expect(await repository.watchUnreadCount().first, 0);
      expect((await repository.watchAll().first).single.isUnread, isFalse);

      await repository.addIfAbsent(
        type: AppNotificationType.goalReached,
        occurredOn: LocalDate(2026, 11, 17),
        dedupeKey: 'goal_1',
        payload: const {'goalId': 1, 'name': 'Цель'},
      );
      expect(await repository.watchUnreadCount().first, 1);
      await repository.markAllRead();
      expect(await repository.watchUnreadCount().first, 0);

      await repository.clearAll();
      expect(await repository.watchAll().first, isEmpty);
    },
  );

  test(
    'sync: просрочка, скорый срок, цель, автооперации и pending без дублей',
    () async {
      final overdue = await createAccount(
        db,
        name: 'Просроченный',
        endDate: LocalDate(2026, 11, 16),
      );
      final soon = await createAccount(
        db,
        name: 'Скоро',
        endDate: LocalDate(2026, 11, 20),
      );
      final goalId = await db.goalsDao.create(
        name: 'Цель',
        targetAmountMinor: 100000,
        currencyCode: 'RUB',
        assetIds: {soon},
        status: GoalStatus.achieved,
      );
      final sync = NotificationSyncService(db: db, repository: repository);
      await sync.sync();

      final first = await repository.watchAll().first;
      expect(
        first.map((n) => n.type),
        containsAll([
          AppNotificationType.accountOverdue,
          AppNotificationType.accountEndingSoon,
          AppNotificationType.goalReached,
        ]),
      );
      final overdueNotification = first.firstWhere(
        (n) => n.type == AppNotificationType.accountOverdue,
      );
      expect(overdueNotification.intPayload('accountId'), overdue);
      expect(overdueNotification.stringPayload('name'), 'Просроченный');
      expect(
        first
            .firstWhere((n) => n.type == AppNotificationType.goalReached)
            .intPayload('goalId'),
        goalId,
      );

      final report = RecurringGenerationReport(
        generated: 1,
        pending: [
          RecurringPending(
            ruleId: 7,
            date: LocalDate(2026, 11, 15),
            reason: RecurringPendingReason.rateUnavailable,
          ),
        ],
        generatedOperations: [
          RecurringGeneratedOperation(
            ruleId: 7,
            cashflowEntryId: 42,
            transactionId: 41,
            occurredOn: LocalDate(2026, 11, 15),
            strategy: RecurringStrategy.depositInterest,
            amountMinor: 5000,
            currencyCode: 'RUB',
            kind: CashflowKind.income,
          ),
        ],
      );
      await sync.sync(report: report);
      final afterReport = await repository.watchAll().first;
      expect(
        afterReport.map((n) => n.type),
        containsAll([
          AppNotificationType.autoOperation,
          AppNotificationType.autoOperationPending,
        ]),
      );
      final auto = afterReport.firstWhere(
        (n) => n.type == AppNotificationType.autoOperation,
      );
      expect(auto.intPayload('cashflowEntryId'), 42);
      expect(auto.intPayload('transactionId'), 41);
      expect(auto.intPayload('amountMinor'), 5000);

      await sync.sync(report: report);
      expect(await repository.watchAll().first, hasLength(afterReport.length));

      // Очистка после просмотра не теряет dedupe: повторный sync не
      // воскрешает просмотренные уведомления.
      await repository.markAllRead();
      await repository.clearAll();
      expect(await repository.watchAll().first, isEmpty);
      expect(await repository.watchUnreadCount().first, 0);
      await sync.sync(report: report);
      expect(await repository.watchAll().first, isEmpty);
      expect(await repository.watchUnreadCount().first, 0);
    },
  );

  test(
    'сумма автооперации форматируется с fractionDigits валюты (23.11)',
    () async {
      final vm = NotificationsViewModel(
        repository: repository,
        currencyRepository: _Currencies(),
      );
      addTearDown(vm.dispose);
      vm.init();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final notification = AppNotification(
        id: 1,
        type: AppNotificationType.autoOperation,
        occurredOn: LocalDate(2026, 11, 17),
        createdAt: DateTime.utc(2026, 11, 17),
        dedupeKey: 'auto_1',
        payload: const {'amountMinor': 1000, 'currencyCode': 'JPY'},
      );
      expect(
        vm.amountText(notification),
        const MoneyFormatter().format(
          const Money(minorUnits: 1000, currencyCode: 'JPY'),
          _Currencies.jpy,
        ),
      );
      expect(vm.amountText(notification), isNot(contains(',00')));
    },
  );

  testWidgets(
    'экран уведомлений: просмотр сбрасывает unread, уход очищает ленту',
    (tester) async {
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      await repository.addIfAbsent(
        type: AppNotificationType.accountOverdue,
        occurredOn: LocalDate(2026, 11, 17),
        dedupeKey: 'overdue_1',
        payload: const {
          'accountId': 1,
          'name': 'Вклад',
          'endDate': '2026-11-16',
        },
      );
      await repository.addIfAbsent(
        type: AppNotificationType.goalReached,
        occurredOn: LocalDate(2026, 11, 17),
        dedupeKey: 'goal_1',
        payload: const {'goalId': 2, 'name': 'Отпуск'},
      );
      final vm = NotificationsViewModel(repository: repository);
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: NotificationsScreen(viewModel: vm),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.notificationsTitle), findsOneWidget);
      expect(find.byType(AppListTile), findsNWidgets(2));
      expect(
        find.text(l10n.notificationsAccountOverdue('Вклад', '16.11.2026')),
        findsOneWidget,
      );
      expect(
        find.text(l10n.notificationsGoalReached('Отпуск')),
        findsOneWidget,
      );
      final rows = await tester.runAsync(
        () => db.select(db.notifications).get(),
      );
      expect(rows, hasLength(2));
      // Пока экран открыт, непрочитанные видны и выделены.
      expect(rows!.every((row) => row.readAt == null), isTrue);
      expect(rows.every((row) => row.clearedAt == null), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 20));
      final cleared = await tester.runAsync(
        () => db.select(db.notifications).get(),
      );
      expect(cleared, hasLength(2));
      expect(cleared!.every((row) => row.clearedAt != null), isTrue);
      final visible = await tester.runAsync(() => repository.watchAll().first);
      expect(visible, isEmpty);
      final unread = await tester.runAsync(
        () => repository.watchUnreadCount().first,
      );
      expect(unread, 0);
    },
  );

  testWidgets('колокольчик: бейдж непрочитанных и переход на экран', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
    await repository.addIfAbsent(
      type: AppNotificationType.accountOverdue,
      occurredOn: LocalDate(2026, 11, 17),
      dedupeKey: 'overdue_1',
      payload: const {'accountId': 1, 'name': 'Вклад'},
    );
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => AppScaffold(
            body: Center(child: NotificationBell(repository: repository)),
          ),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (context, state) => const AppText('NOTIFICATIONS-SCREEN'),
        ),
      ],
    );
    await tester.pumpWidget(
      shadcn.ShadcnApp.router(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(NotificationBell),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(l10n.notificationsTooltipUnread(1)),
      findsOneWidget,
    );

    await tester.tap(find.byType(NotificationBell));
    await tester.pumpAndSettle();
    expect(find.text('NOTIFICATIONS-SCREEN'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets(
    'просроченный счёт из ленты открывает детали, а не пустой экран',
    (tester) async {
      tester.view.physicalSize = const Size(400, 860);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final accountId = await createAccount(
        db,
        name: 'Просроченный',
        openingValueMinor: 100000,
        endDate: LocalDate(2026, 2, 1),
      );
      await NotificationSyncService(db: db, repository: repository).sync();
      expect(accountId, greaterThan(0));

      final locator = await buildTestLocator(database: db);
      addTearDown(locator.reset);
      await tester.pumpWidget(FinanseApp(locator: locator));
      await _settleReal(tester);

      // Колокольчик открывает ленту push-ем поверх shell (точный сценарий).
      await tester.tap(find.byType(NotificationBell));
      await _settleReal(tester);
      expect(find.byType(NotificationsScreen), findsOneWidget);
      final tile = find.textContaining('Просроченный').first;
      await tester.tap(tile);
      await _settleReal(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(AccountDetailsScreen), findsOneWidget);
      expect(find.text('Просроченный'), findsWidgets);
      expect(find.byType(AppNavigationBar), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 20));
    },
  );
  testWidgets(
    '24.10: «Прочитать все» скрывается вниз и возвращается на скролле вверх',
    (tester) async {
      tester.view.physicalSize = const Size(420, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      for (var i = 0; i < 20; i++) {
        await repository.addIfAbsent(
          type: AppNotificationType.goalReached,
          occurredOn: LocalDate(2026, 12, 20),
          dedupeKey: 'goal_scroll_$i',
          payload: {'goalId': i + 1, 'name': 'Цель $i'},
        );
      }
      final vm = NotificationsViewModel(repository: repository);
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          themeMode: shadcn.ThemeMode.light,
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: const [Locale('ru')],
          home: NotificationsScreen(viewModel: vm),
        ),
      );
      await tester.pumpAndSettle();
      final markAll = find.text(l10n.notificationsMarkAllRead);
      expect(markAll.hitTestable(), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(markAll.hitTestable(), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, 150));
      await tester.pumpAndSettle();
      expect(markAll.hitTestable(), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 20));
    },
  );
}
