import 'package:drift/drift.dart';
import 'package:finanseapp/core/database/converters/local_date_converter.dart';
import 'package:finanseapp/core/database/converters/utc_timestamp_converter.dart';

/// Лента уведомлений приложения (23.11).
///
/// Тексты не хранятся: тип + payload (id/суммы/даты) локализуются в UI.
/// `dedupeKey` уникален — повторный sync не создаёт дублей.
@DataClassName('NotificationRow')
@TableIndex(name: 'notifications_read_at', columns: {#readAt})
class Notifications extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get type => text()();

  TextColumn get occurredOn => text().map(const LocalDateConverter())();

  TextColumn get createdAt => text().map(const UtcTimestampConverter())();

  TextColumn get readAt =>
      text().map(const UtcTimestampConverter()).nullable()();

  /// Мягкая очистка после просмотра (23.11): строка остаётся для dedupe,
  /// но не показывается в ленте и не возвращается следующим sync.
  TextColumn get clearedAt =>
      text().map(const UtcTimestampConverter()).nullable()();

  TextColumn get dedupeKey => text().unique()();

  TextColumn get payloadJson => text()();
}
