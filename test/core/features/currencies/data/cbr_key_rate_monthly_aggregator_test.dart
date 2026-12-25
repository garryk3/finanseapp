import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_client.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_monthly_aggregator.dart';
import 'package:flutter_test/flutter_test.dart';

CbrKeyRateQuote _quote(int year, int month, int day, String rate) =>
    CbrKeyRateQuote(
      date: LocalDate(year, month, day),
      ratePercent: Decimal.parse(rate),
    );

void main() {
  test('дневные котировки сворачиваются в месячные на 1-е число', () {
    final result = aggregateMonthlyKeyRates(
      quotes: [
        _quote(2026, 1, 3, '16'),
        _quote(2026, 1, 10, '16'),
        _quote(2026, 2, 2, '16'),
        _quote(2026, 2, 16, '15'),
        _quote(2026, 2, 28, '15'),
        _quote(2026, 3, 2, '15'),
      ],
      from: LocalDate(2026, 1, 1),
      to: LocalDate(2026, 3, 31),
    );

    expect(result.map((q) => q.date), [
      LocalDate(2026, 1, 1),
      LocalDate(2026, 2, 1),
      LocalDate(2026, 3, 1),
    ]);
    // В январе нет котировки на 1-е — берётся первая котировка месяца.
    // В феврале на 1-е действует ещё 16%, смена 16 февраля вступает в марте.
    expect(result.map((q) => q.ratePercent), [
      Decimal.fromInt(16),
      Decimal.fromInt(16),
      Decimal.fromInt(15),
    ]);
  });

  test('котировка ровно на 1-е число имеет приоритет над прошлым месяцем', () {
    final result = aggregateMonthlyKeyRates(
      quotes: [
        _quote(2026, 1, 30, '16'),
        _quote(2026, 2, 1, '14'),
        _quote(2026, 2, 10, '15'),
      ],
      from: LocalDate(2026, 1, 1),
      to: LocalDate(2026, 2, 28),
    );

    expect(result, hasLength(2));
    expect(result[1].date, LocalDate(2026, 2, 1));
    expect(result[1].ratePercent, Decimal.fromInt(14));
  });

  test('котировки вне диапазона и пустой список игнорируются', () {
    final result = aggregateMonthlyKeyRates(
      quotes: [_quote(2026, 1, 3, '16'), _quote(2026, 3, 2, '15')],
      from: LocalDate(2026, 2, 1),
      to: LocalDate(2026, 2, 28),
    );
    expect(result, isEmpty);

    expect(
      aggregateMonthlyKeyRates(
        quotes: const [],
        from: LocalDate(2026, 1, 1),
        to: LocalDate(2026, 12, 31),
      ),
      isEmpty,
    );
    expect(
      aggregateMonthlyKeyRates(
        quotes: [_quote(2026, 1, 3, '16')],
        from: LocalDate(2026, 2, 1),
        to: LocalDate(2026, 1, 1),
      ),
      isEmpty,
    );
  });
}
