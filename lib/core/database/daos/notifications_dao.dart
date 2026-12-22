import 'package:drift/drift.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/database/tables/notifications.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';

part 'notifications_dao.g.dart';

/// DAO ленты уведомлений (23.11).
@DriftAccessor(tables: [Notifications])
class NotificationsDao extends DatabaseAccessor<AppDatabase>
    with _$NotificationsDaoMixin {
  NotificationsDao(super.db);

  Stream<List<NotificationRow>> watchAll() =>
      (select(notifications)..orderBy([
            (n) => OrderingTerm.desc(n.occurredOn),
            (n) => OrderingTerm.desc(n.id),
          ]))
          .watch();

  Stream<int> watchUnreadCount() {
    final count = notifications.id.count();
    final query = selectOnly(notifications)
      ..addColumns([count])
      ..where(notifications.readAt.isNull());
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }

  Future<void> addIfAbsent({
    required String type,
    required LocalDate occurredOn,
    required String dedupeKey,
    required String payloadJson,
  }) async {
    await into(notifications).insert(
      NotificationsCompanion.insert(
        type: type,
        occurredOn: occurredOn,
        createdAt: attachedDatabase.clock(),
        dedupeKey: dedupeKey,
        payloadJson: payloadJson,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> markRead(int id) async {
    await (update(notifications)
          ..where((n) => n.id.equals(id) & n.readAt.isNull()))
        .write(NotificationsCompanion(readAt: Value(attachedDatabase.clock())));
  }

  Future<void> markAllRead() async {
    await (update(notifications)..where((n) => n.readAt.isNull())).write(
      NotificationsCompanion(readAt: Value(attachedDatabase.clock())),
    );
  }

  /// Очистка ленты после просмотра пользователем.
  Future<void> clearAll() => delete(notifications).go();
}
