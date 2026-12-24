import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';

/// Ключевая ставка ЦБ РФ на дату (процент годовых, напр. 16).
final class CbrKeyRate {
  const CbrKeyRate({
    required this.id,
    required this.date,
    required this.ratePercent,
    required this.source,
    required this.fetchedAt,
  });

  final int id;
  final LocalDate date;
  final Decimal ratePercent;
  final ExchangeRateSource source;
  final DateTime fetchedAt;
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
