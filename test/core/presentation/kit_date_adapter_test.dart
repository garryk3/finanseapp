import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/presentation/kit_date_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DateRange ↔ AppDateRange и formatPeriodDate', () {
    final range = DateRange(
      start: LocalDate(2026, 12, 1),
      end: LocalDate(2026, 12, 31),
    );
    final kitRange = range.toAppDateRange();
    expect(kitRange.start, DateTime(2026, 12, 1));
    expect(kitRange.end, DateTime(2026, 12, 31));
    expect(kitRange.toDateRange(), range);
    expect(LocalDate(2026, 12, 1).toDateTime(), DateTime(2026, 12, 1));
    expect(formatPeriodDate(DateTime(2026, 12, 1)), '01.12.2026');
    expect(LocalDate.fromDateTime(kitRange.start), range.start);
  });
}
