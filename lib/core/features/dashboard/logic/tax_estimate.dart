import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';

/// Предполагаемый налог с процентов по вкладам за год (D21.6/X1–X2, 26.7).
///
/// Налог = round(max(0, процентный доход − 1 000 000 ₽ × maxKeyRatePercent / 100)
/// × ratePercent / 100). Лимит установлен в рублях: для не-RUB базовой
/// валюты переводится по курсу базовой валюты к RUB. Расчёт для налоговых
/// резидентов РФ; ставка налога задаётся вручную (13 % по умолчанию).
/// Исключения (вклады со ставкой ≤1 %, эскроу, иностранные банки) не
/// моделируются — в модели активов нет соответствующих признаков.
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

  /// Сколько процентов необлагаемого лимита уже занято полученным доходом
  /// (`base / nonTaxableLimit`), целое с математическим округлением.
  int get limitUsagePercent {
    final limit = nonTaxableLimit.minorUnits;
    final used = base.minorUnits;
    if (limit <= 0 || used <= 0) return 0;
    final numerator = BigInt.from(used) * BigInt.from(200) + BigInt.from(limit);
    final denominator = BigInt.from(limit) * BigInt.two;
    return (numerator ~/ denominator).toInt();
  }

  /// Превышает ли полученный доход необлагаемый лимит.
  bool get exceedsNonTaxableLimit =>
      base.minorUnits > nonTaxableLimit.minorUnits;

  /// Максимальная ключевая ставка ЦБ, действовавшая на 1-е число месяцев
  /// года `year` с января по `upToMonth` включительно; null — данных нет
  /// (хотя бы для одного месяца нет ставки на эту дату).
  ///
  /// Ставка на 1 января может быть установлена в предыдущем году — берётся
  /// последняя действующая на/до 1-го числа ставка (ЦБ хранит даты
  /// изменений).
  static Decimal? maxKeyRatePercentForYear({
    required List<CbrKeyRate> rates,
    required int year,
    required int upToMonth,
  }) {
    // Ручная ставка текущего года (27.3) может быть одна и датирована
    // сегодняшним днём — для месяцев до неё используем самую раннюю ставку
    // года не позже конца upToMonth. Будущие ставки не учитываются.
    final lastDay = DateTime.utc(year, upToMonth + 1, 0).day;
    final periodEnd = LocalDate(year, upToMonth, lastDay);
    CbrKeyRate? fallback;
    for (final rate in rates) {
      if (rate.date.year != year) continue;
      if (rate.date.compareTo(periodEnd) > 0) continue;
      if (fallback == null || rate.date.compareTo(fallback.date) < 0) {
        fallback = rate;
      }
    }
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
      final ratePercent = applicable?.ratePercent ?? fallback?.ratePercent;
      if (ratePercent == null) return null;
      if (max == null || ratePercent > max) {
        max = ratePercent;
      }
    }
    return max;
  }

  static TaxEstimate calculate({
    required Money base,
    required int ratePercent,
    required Decimal maxKeyRatePercent,
    Decimal? baseCurrencyRateToRub,
    int baseCurrencyFractionDigits = 2,
  }) {
    // 1 000 000 ₽ = 100 000 000 копеек; лимит = 100 000 000 × rate / 100.
    final rate = maxKeyRatePercent.toRational();
    final limitRubMinor = _roundDivide(
      BigInt.from(100000000) * rate.numerator,
      rate.denominator * BigInt.from(100),
    );
    // Лимит установлен в рублях: для не-RUB базовой валюты переводим его
    // по курсу базовой валюты к RUB (rateToRub) и её числу знаков после
    // запятой; для RUB курс не нужен.
    var limitMinor = limitRubMinor;
    if (base.currencyCode != 'RUB' &&
        baseCurrencyRateToRub != null &&
        baseCurrencyRateToRub > Decimal.zero) {
      final fx = baseCurrencyRateToRub.toRational();
      final scale = baseCurrencyFractionDigits - 2;
      final numerator = scale >= 0
          ? limitRubMinor * fx.denominator * BigInt.from(10).pow(scale)
          : limitRubMinor * fx.denominator;
      final denominator = scale >= 0
          ? fx.numerator
          : fx.numerator * BigInt.from(10).pow(-scale);
      limitMinor = _roundDivide(numerator, denominator);
    }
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
