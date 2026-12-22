import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/goals/domain/financial_goal.dart';
import 'package:finanseapp/core/features/notifications/domain/notification.dart';
import 'package:finanseapp/core/features/notifications/domain/notification_repository.dart';
import 'package:finanseapp/core/features/recurring/logic/recurring_generator.dart';

/// Идемпотентная синхронизация событий ленты уведомлений (23.11).
///
/// Создаёт события по просроченным/скоро истекающим счетам, автооперациям
/// и pending-ошибкам генератора, достигнутым целям. Повторный запуск не
/// создаёт дублей (dedupeKey); архивные/удалённые сущности не уведомляют.
final class NotificationSyncService {
  const NotificationSyncService({required this.db, required this.repository});

  final AppDatabase db;
  final NotificationRepository repository;

  static const endingSoonDays = 7;

  Future<void> sync({RecurringGenerationReport? report}) async {
    final today = db.today();
    await _syncAccounts(today);
    await _syncGoals(today);
    if (report != null) {
      await _syncPending(report.pending);
      await _syncAutoOperations(report.generatedOperations);
    }
  }

  Future<void> _syncAccounts(LocalDate today) async {
    final assets = await db.assetsDao.allRows();
    final details = {
      for (final detail in await db.assetsDao.allAccountDetails())
        detail.assetId: detail,
    };
    final soonLimit = LocalDate.fromDateTime(
      today.toUtcDateTime().add(const Duration(days: endingSoonDays)),
    );
    for (final asset in assets) {
      if (asset.kind != AssetKind.account || asset.archivedAt != null) continue;
      final endDate = details[asset.id]?.endDate;
      if (endDate == null) continue;
      final dateKey = _dateKey(endDate);
      if (endDate.compareTo(today) < 0) {
        await repository.addIfAbsent(
          type: AppNotificationType.accountOverdue,
          occurredOn: today,
          dedupeKey: 'account_overdue_${asset.id}',
          payload: {
            'accountId': asset.id,
            'name': asset.name,
            'endDate': dateKey,
          },
        );
      } else if (endDate.compareTo(soonLimit) <= 0) {
        await repository.addIfAbsent(
          type: AppNotificationType.accountEndingSoon,
          occurredOn: today,
          dedupeKey: 'account_ending_${asset.id}_$dateKey',
          payload: {
            'accountId': asset.id,
            'name': asset.name,
            'endDate': dateKey,
          },
        );
      }
    }
  }

  Future<void> _syncGoals(LocalDate today) async {
    final rows = await (db.select(
      db.goals,
    )..where((g) => g.deletedAt.isNull())).get();
    for (final goal in rows) {
      if (goal.status != GoalStatus.achieved) continue;
      await repository.addIfAbsent(
        type: AppNotificationType.goalReached,
        occurredOn: today,
        dedupeKey: 'goal_reached_${goal.id}',
        payload: {'goalId': goal.id, 'name': goal.name},
      );
    }
  }

  Future<void> _syncPending(List<RecurringPending> pending) async {
    for (final item in pending) {
      final date = _dateKey(item.date);
      await repository.addIfAbsent(
        type: AppNotificationType.autoOperationPending,
        occurredOn: item.date,
        dedupeKey: 'auto_pending_${item.ruleId}_${date}_${item.reason.name}',
        payload: {
          'ruleId': item.ruleId,
          'date': date,
          'reason': item.reason.name,
        },
      );
    }
  }

  Future<void> _syncAutoOperations(
    List<RecurringGeneratedOperation> operations,
  ) async {
    for (final op in operations) {
      await repository.addIfAbsent(
        type: AppNotificationType.autoOperation,
        occurredOn: op.occurredOn,
        dedupeKey: 'auto_operation_${op.cashflowEntryId}',
        payload: {
          'ruleId': op.ruleId,
          'cashflowEntryId': op.cashflowEntryId,
          'transactionId': op.transactionId,
          'amountMinor': op.amountMinor,
          'currencyCode': op.currencyCode,
          'strategy': op.strategy.name,
          'kind': op.kind.name,
        },
      );
    }
  }

  static String _dateKey(LocalDate date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
