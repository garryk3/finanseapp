import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/features/goals/domain/financial_goal.dart';
import 'package:finanseapp/core/features/notifications/data/notification_repository_impl.dart';
import 'package:finanseapp/core/features/notifications/domain/notification.dart';
import 'package:finanseapp/core/features/notifications/domain/notification_repository.dart';
import 'package:finanseapp/core/features/notifications/logic/notification_sync_service.dart';
import 'package:finanseapp/core/features/notifications/ui/notification_bell.dart';
import 'package:finanseapp/core/features/notifications/ui/notifications_screen.dart';
import 'package:finanseapp/core/features/notifications/ui/notifications_view_model.dart';
import 'package:finanseapp/core/features/recurring/domain/recurring_rule.dart';
import 'package:finanseapp/core/features/recurring/logic/recurring_generator.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_list_tile.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import '../../database/database_fixtures.dart';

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
        find.text(l10n.notificationsAccountOverdue('Вклад', '2026-11-16')),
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
      expect(rows!.every((row) => row.readAt != null), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 20));
      final cleared = await tester.runAsync(
        () => db.select(db.notifications).get(),
      );
      expect(cleared, isEmpty);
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
}
