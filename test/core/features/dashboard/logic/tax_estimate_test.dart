import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/dashboard/logic/tax_estimate.dart';
import 'package:flutter_test/flutter_test.dart';

Money _rubles(int major) => Money(minorUnits: major * 100, currencyCode: 'RUB');

CbrKeyRate _rate(LocalDate date, int percent) => CbrKeyRate(
  id: 1,
  date: date,
  ratePercent: Decimal.fromInt(percent),
  source: ExchangeRateSource.cbr,
  fetchedAt: DateTime.utc(2026, 1, 1),
);

void main() {
  test('2025: лимит 210 000 ₽, доход 200 000 ₽ — налога нет', () {
    final estimate = TaxEstimate.calculate(
      base: _rubles(200000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(21),
    );

    expect(estimate.nonTaxableLimit, _rubles(210000));
    expect(estimate.tax, const Money(minorUnits: 0, currencyCode: 'RUB'));
    expect(estimate.maxKeyRatePercent, Decimal.fromInt(21));
  });

  test('2025: доход 350 000 ₽ → taxable 140 000 ₽ × 13%', () {
    final estimate = TaxEstimate.calculate(
      base: _rubles(350000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(21),
    );

    expect(estimate.nonTaxableLimit, _rubles(210000));
    expect(estimate.tax, _rubles(18200));
  });

  test('использование необлагаемого лимита: процент и превышение', () {
    final below = TaxEstimate.calculate(
      base: _rubles(100000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(16),
    );
    expect(below.limitUsagePercent, 63);
    expect(below.exceedsNonTaxableLimit, isFalse);

    final exact = TaxEstimate.calculate(
      base: _rubles(160000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(16),
    );
    expect(exact.limitUsagePercent, 100);
    expect(exact.exceedsNonTaxableLimit, isFalse);

    final exceeded = TaxEstimate.calculate(
      base: _rubles(350000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(16),
    );
    expect(exceeded.limitUsagePercent, 219);
    expect(exceeded.exceedsNonTaxableLimit, isTrue);
  });

  test('2026: лимит 160 000 ₽, доход 390 000 ₽ → 29 900 ₽', () {
    final estimate = TaxEstimate.calculate(
      base: _rubles(390000),
      ratePercent: 13,
      maxKeyRatePercent: Decimal.fromInt(16),
    );

    expect(estimate.nonTaxableLimit, _rubles(160000));
    expect(estimate.tax, _rubles(29900));
  });

  test('ставка 0 → налог 0, база сохраняется', () {
    final estimate = TaxEstimate.calculate(
      base: _rubles(1234),
      ratePercent: 0,
      maxKeyRatePercent: Decimal.fromInt(16),
    );

    expect(estimate.tax, const Money(minorUnits: 0, currencyCode: 'RUB'));
    expect(estimate.base, _rubles(1234));
  });

  test('округление до копейки half away from zero', () {
    // Налогооблагаемая база 333 коп × 13% = 43.29 → 43.
    expect(
      TaxEstimate.calculate(
        base: const Money(minorUnits: 16000000 + 333, currencyCode: 'RUB'),
        ratePercent: 13,
        maxKeyRatePercent: Decimal.fromInt(16),
      ).tax.minorUnits,
      43,
    );
    // 335 × 13% = 43.55 → 44.
    expect(
      TaxEstimate.calculate(
        base: const Money(minorUnits: 16000000 + 335, currencyCode: 'RUB'),
        ratePercent: 13,
        maxKeyRatePercent: Decimal.fromInt(16),
      ).tax.minorUnits,
      44,
    );
  });

  test('дробная ключевая ставка и валюта базы сохраняются', () {
    // 7.5% → лимит 75 000 ₽; при курсе 90 ₽/USD = 833,33 USD (83333 цента).
    final estimate = TaxEstimate.calculate(
      base: const Money(minorUnits: 100000000, currencyCode: 'USD'),
      ratePercent: 15,
      maxKeyRatePercent: Decimal.parse('7.5'),
      baseCurrencyRateToRub: Decimal.fromInt(90),
    );
    expect(estimate.nonTaxableLimit.currencyCode, 'USD');
    expect(estimate.nonTaxableLimit.minorUnits, 83333);
    expect(estimate.tax.currencyCode, 'USD');
    // taxable 99 916 667 центов × 15% = 14 987 500.05 → 14 987 500.
    expect(estimate.tax.minorUnits, 14987500);
  });

  test('максимальная ключевая ставка на 1-е число месяцев года', () {
    final rates = [
      _rate(LocalDate(2025, 1, 1), 21),
      _rate(LocalDate(2025, 6, 15), 20),
      _rate(LocalDate(2026, 1, 1), 16),
      _rate(LocalDate(2026, 2, 15), 18),
      _rate(LocalDate(2026, 3, 1), 17),
    ];

    expect(
      TaxEstimate.maxKeyRatePercentForYear(
        rates: rates,
        year: 2025,
        upToMonth: 12,
      ),
      Decimal.fromInt(21),
    );
    // Февральская ставка 15-го не действует на 1-е число; мартовская 17
    // применяется с марта.
    expect(
      TaxEstimate.maxKeyRatePercentForYear(
        rates: rates,
        year: 2026,
        upToMonth: 2,
      ),
      Decimal.fromInt(16),
    );
    expect(
      TaxEstimate.maxKeyRatePercentForYear(
        rates: rates,
        year: 2026,
        upToMonth: 3,
      ),
      Decimal.fromInt(17),
    );
  });

  test('ставка прошлого года действует на 1 января следующего', () {
    expect(
      TaxEstimate.maxKeyRatePercentForYear(
        rates: [_rate(LocalDate(2025, 10, 1), 21)],
        year: 2026,
        upToMonth: 1,
      ),
      Decimal.fromInt(21),
    );
  });

  test('ручная ставка текущего года перекрывает месяцы до её даты', () {
    // Единственная ручная ставка на 24 декабря должна дать расчёт за год,
    // а не «нет ставки ЦБ» (27.3): для месяцев без истории берётся самая
    // ранняя ставка года не позже конца upToMonth.
    expect(
      TaxEstimate.maxKeyRatePercentForYear(
        rates: [_rate(LocalDate(2026, 12, 24), 14)],
        year: 2026,
        upToMonth: 12,
      ),
      Decimal.fromInt(14),
    );
    expect(
      TaxEstimate.maxKeyRatePercentForYear(
        rates: [_rate(LocalDate(2026, 12, 24), 14)],
        year: 2026,
        upToMonth: 11,
      ),
      isNull,
    );
  });

  test('нет ставки на 1-е число → null (состояние «нет ставки ЦБ»)', () {
    expect(
      TaxEstimate.maxKeyRatePercentForYear(
        rates: [_rate(LocalDate(2026, 3, 1), 16)],
        year: 2026,
        upToMonth: 2,
      ),
      isNull,
    );
    expect(
      TaxEstimate.maxKeyRatePercentForYear(
        rates: const [],
        year: 2026,
        upToMonth: 1,
      ),
      isNull,
    );
  });

  test('диапазон ставки налога 0..100', () {
    expect(TaxEstimate.isValidRatePercent(0), isTrue);
    expect(TaxEstimate.isValidRatePercent(13), isTrue);
    expect(TaxEstimate.isValidRatePercent(100), isTrue);
    expect(TaxEstimate.isValidRatePercent(-1), isFalse);
    expect(TaxEstimate.isValidRatePercent(101), isFalse);
  });

  test('formatKeyRatePercent убирает лишние нули и ставит запятую', () {
    expect(formatKeyRatePercent(Decimal.fromInt(16)), '16');
    expect(formatKeyRatePercent(Decimal.parse('7.5')), '7,5');
  });
}
