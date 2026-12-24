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
