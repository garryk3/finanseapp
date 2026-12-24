import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';

/// Предполагаемый налог с процентов по вкладам за год (D21.6/X1–X2, 26.7).
///
/// Налог = round(max(0, процентный доход − 1 000 000 ₽ × maxKeyRatePercent / 100)
/// × ratePercent / 100). Расчёт для налоговых резидентов РФ; ставка налога
/// задаётся вручную (13 % по умолчанию). Исключения (вклады со ставкой ≤1 %,
/// эскроу, иностранные банки) не моделируются — в модели активов нет признаков.
final class TaxEstimate {
  const TaxEstimate({
    required this.base,
    required this.ratePercent,
    required this.tax,
    required this.nonTaxableLimit,
    required this.maxKeyRatePercent,
  });

  final Money base;
  final int ratePercent;
  final Money tax;
  final Money nonTaxableLimit;
  final Decimal maxKeyRatePercent;

  /// Максимальная ключевая ставка ЦБ, действовавшая на 1-е число месяцев
  /// года `year` с января по `upToMonth` включительно; null — данных нет
  /// (хотя бы для одного месяца нет ставки на эту дату).
  static Decimal? maxKeyRatePercentForYear({
    required List<CbrKeyRate> rates,
    required int year,
    required int upToMonth,
  }) {
    if (!rates.any((rate) => rate.date.year == year)) return null;
    Decimal? max;
    for (var month = 1; month <= upToMonth; month++) {
      final first = LocalDate(year, month, 1);
      CbrKeyRate? applicable;
      for (final rate in rates) {
        if (rate.date.compareTo(first) > 0) continue;
        if (applicable == null || rate.date.compareTo(applicable.date) > 0) {
          applicable = rate;
        }
      }
      if (applicable == null) return null;
      if (max == null || applicable.ratePercent > max) {
        max = applicable.ratePercent;
      }
    }
    return max;
  }

  static TaxEstimate calculate({
    required Money base,
    required int ratePercent,
    required Decimal maxKeyRatePercent,
  }) {
    // 1 000 000 ₽ = 100 000 000 копеек; лимит = 100 000 000 × rate / 100.
    final rate = maxKeyRatePercent.toRational();
    final limitMinor = _roundDivide(
      BigInt.from(100000000) * rate.numerator,
      rate.denominator * BigInt.from(100),
    );
    final baseMinor = BigInt.from(base.minorUnits);
    final taxable = baseMinor > limitMinor
        ? baseMinor - limitMinor
        : BigInt.zero;
    final taxMinor = _roundDivide(
      taxable * BigInt.from(ratePercent),
      BigInt.from(100),
    );
    return TaxEstimate(
      base: base,
      ratePercent: ratePercent,
      tax: Money(minorUnits: taxMinor.toInt(), currencyCode: base.currencyCode),
      nonTaxableLimit: Money(
        minorUnits: limitMinor.toInt(),
        currencyCode: base.currencyCode,
      ),
      maxKeyRatePercent: maxKeyRatePercent,
    );
  }

  /// Округление half away from zero для неотрицательных величин.
  static BigInt _roundDivide(BigInt numerator, BigInt denominator) {
    final units = numerator ~/ denominator;
    return (numerator % denominator) * BigInt.two >= denominator
        ? units + BigInt.one
        : units;
  }

  /// Входит ли [percent] в допустимый диапазон ставки (D21.6/X2).
  static bool isValidRatePercent(int percent) =>
      percent >= minTaxRatePercent && percent <= maxTaxRatePercent;
}

/// Текст ключевой ставки без лишних нулей: 16.0 → «16», 7.5 → «7,5».
String formatKeyRatePercent(Decimal rate) {
  final text = rate.toString();
  if (!text.contains('.')) return text;
  final trimmed = text
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
  return trimmed.replaceAll('.', ',');
}
