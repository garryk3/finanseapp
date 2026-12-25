import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_client.dart';

/// Сводит дневные котировки ключевой ставки ЦБ в месячные значения.
///
/// Для каждого календарного месяца, в котором есть хотя бы одна котировка в
/// диапазоне [from]..[to], возвращается котировка с датой 1-го числа месяца и
/// ставкой, действовавшей на эту дату: последняя котировка на/до 1-го числа.
/// Если в первом загруженном месяце котировок до 1-го числа нет, берётся
/// самая ранняя котировка этого месяца. Это сохраняет правило расчёта налога:
/// ставка берётся на 1-е число каждого месяца.
List<CbrKeyRateQuote> aggregateMonthlyKeyRates({
  required List<CbrKeyRateQuote> quotes,
  required LocalDate from,
  required LocalDate to,
}) {
  if (from.compareTo(to) > 0) return const [];
  final sorted = [
    for (final quote in quotes)
      if (quote.date.compareTo(from) >= 0 && quote.date.compareTo(to) <= 0)
        quote,
  ]..sort((a, b) => a.date.compareTo(b.date));
  if (sorted.isEmpty) return const [];

  final months = <String, List<CbrKeyRateQuote>>{};
  for (final quote in sorted) {
    final key =
        '${quote.date.year}-${quote.date.month.toString().padLeft(2, '0')}';
    (months[key] ??= []).add(quote);
  }

  final result = <CbrKeyRateQuote>[];
  CbrKeyRateQuote? previousLast;
  for (final entry in months.entries) {
    final group = entry.value;
    final first = LocalDate(group.first.date.year, group.first.date.month, 1);
    final atFirst = group.where((quote) => quote.date == first).lastOrNull;
    final effective = atFirst ?? previousLast ?? group.first;
    result.add(
      CbrKeyRateQuote(date: first, ratePercent: effective.ratePercent),
    );
    previousLast = group.last;
  }
  return result;
}
