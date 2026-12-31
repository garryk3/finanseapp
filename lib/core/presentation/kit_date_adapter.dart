import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:glfuikit/glfuikit.dart';

/// Преобразует доменный диапазон в диапазон контракта `glfuikit`.
extension DateRangeKitX on DateRange {
  AppDateRange toAppDateRange() => AppDateRange(
    start: DateTime(start.year, start.month, start.day),
    end: DateTime(end.year, end.month, end.day),
  );
}

/// Преобразует календарную дату домена в `DateTime` для `glfuikit`.
extension LocalDateKitX on LocalDate {
  DateTime toDateTime() => DateTime(year, month, day);
}

/// Преобразует диапазон `glfuikit` обратно в доменный [DateRange].
extension AppDateRangeDomainX on AppDateRange {
  DateRange toDateRange() => DateRange(
    start: LocalDate.fromDateTime(start),
    end: LocalDate.fromDateTime(end),
  );
}

/// Форматирует дату для `AppPeriodField` тем же форматом, что и в приложении.
String formatPeriodDate(DateTime date) =>
    const DateFormatter().format(LocalDate.fromDateTime(date));
