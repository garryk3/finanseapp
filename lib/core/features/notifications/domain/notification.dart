import 'package:finanseapp/core/domain/common/local_date.dart';

/// Тип события ленты уведомлений (23.11).
enum AppNotificationType {
  accountOverdue,
  accountEndingSoon,
  autoOperation,
  autoOperationPending,
  goalReached,
}

/// Уведомление приложения; тексты формируются в UI по [type] и [payload].
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.occurredOn,
    required this.createdAt,
    required this.dedupeKey,
    required this.payload,
    this.readAt,
  });

  final int id;
  final AppNotificationType type;
  final LocalDate occurredOn;
  final DateTime createdAt;
  final DateTime? readAt;
  final String dedupeKey;
  final Map<String, Object?> payload;

  bool get isUnread => readAt == null;

  int? intPayload(String key) => switch (payload[key]) {
    final int value => value,
    final num value => value.toInt(),
    _ => null,
  };

  String? stringPayload(String key) => payload[key] as String?;

  AppNotification copyWith({DateTime? readAt}) => AppNotification(
    id: id,
    type: type,
    occurredOn: occurredOn,
    createdAt: createdAt,
    readAt: readAt ?? this.readAt,
    dedupeKey: dedupeKey,
    payload: payload,
  );
}
