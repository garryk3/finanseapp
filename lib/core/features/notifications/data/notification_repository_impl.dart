import 'dart:convert';

import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/database/daos/notifications_dao.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/notifications/domain/notification.dart';
import 'package:finanseapp/core/features/notifications/domain/notification_repository.dart';

/// Реализация ленты уведомлений поверх [NotificationsDao].
final class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._dao);

  final NotificationsDao _dao;

  @override
  Stream<List<AppNotification>> watchAll() =>
      _dao.watchAll().map((rows) => [for (final row in rows) _map(row)]);

  @override
  Stream<int> watchUnreadCount() => _dao.watchUnreadCount();

  @override
  Future<void> addIfAbsent({
    required AppNotificationType type,
    required LocalDate occurredOn,
    required String dedupeKey,
    required Map<String, Object?> payload,
  }) => _dao.addIfAbsent(
    type: type.name,
    occurredOn: occurredOn,
    dedupeKey: dedupeKey,
    payloadJson: jsonEncode(payload),
  );

  @override
  Future<void> markRead(int id) => _dao.markRead(id);

  @override
  Future<void> markAllRead() => _dao.markAllRead();

  @override
  Future<void> clearAll() => _dao.clearAll();

  static AppNotification _map(NotificationRow row) => AppNotification(
    id: row.id,
    type: AppNotificationType.values.firstWhere(
      (value) => value.name == row.type,
      orElse: () => AppNotificationType.autoOperation,
    ),
    occurredOn: row.occurredOn,
    createdAt: row.createdAt,
    readAt: row.readAt,
    dedupeKey: row.dedupeKey,
    payload: _decodePayload(row.payloadJson),
  );

  static Map<String, Object?> _decodePayload(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded.cast<String, Object?>();
      }
    } on FormatException {
      // Повреждённый payload не должен ронять ленту.
    }
    return const <String, Object?>{};
  }
}
