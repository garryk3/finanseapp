import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/notifications/domain/notification.dart';

/// Repository ленты уведомлений (23.11).
abstract interface class NotificationRepository {
  Stream<List<AppNotification>> watchAll();

  Stream<int> watchUnreadCount();

  /// Идемпотентно добавляет событие по [dedupeKey].
  Future<void> addIfAbsent({
    required AppNotificationType type,
    required LocalDate occurredOn,
    required String dedupeKey,
    required Map<String, Object?> payload,
  });

  Future<void> markRead(int id);

  Future<void> markAllRead();

  /// Очистка ленты после просмотра пользователем.
  Future<void> clearAll();
}
