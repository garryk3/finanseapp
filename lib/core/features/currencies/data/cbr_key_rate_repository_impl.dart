import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/database/daos/cbr_key_rates_dao.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_client.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_monthly_aggregator.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';

/// Реализация репозитория ключевых ставок ЦБ поверх `CbrKeyRatesDao`.
///
/// Хранит и отдаёт одну строку на месяц (`YYYY-MM-01`) со ставкой,
/// действовавшей на 1-е число месяца.
final class CbrKeyRateRepositoryImpl implements CbrKeyRateRepository {
  const CbrKeyRateRepositoryImpl(this._dao, this._client);

  final CbrKeyRatesDao _dao;
  final CbrKeyRateClient _client;

  @override
  Stream<List<CbrKeyRate>> watchAll() =>
      _dao.watchAll().map((rows) => [for (final row in rows) _map(row)]);

  @override
  Future<List<CbrKeyRate>> getAll() async {
    final rows = await _dao.getAll();
    return [for (final row in rows) _map(row)];
  }

  @override
  Future<CbrKeyRate?> findLatestOnOrBefore(LocalDate date) async {
    final row = await _dao.findLatestOnOrBefore(date);
    return row == null ? null : _map(row);
  }

  @override
  Future<bool> hasRateInMonth(LocalDate date) =>
      _dao.hasInMonth(date.year, date.month);

  @override
  Future<List<CbrKeyRate>> page({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) async {
    final rows = await _dao.page(
      limit: limit,
      beforeDate: beforeDate,
      beforeId: beforeId,
    );
    return [for (final row in rows) _map(row)];
  }

  @override
  Future<List<CbrKeyRate>> refreshFromCbr({
    required LocalDate from,
    required LocalDate to,
  }) async {
    final quotes = await _client.fetch(from, to);
    final monthly = aggregateMonthlyKeyRates(
      quotes: quotes,
      from: from,
      to: to,
    );
    if (monthly.isEmpty) {
      throw const DomainException(
        DomainErrorCode.rateUnavailable,
        fieldErrors: {'rate': 'validationRateUnavailable'},
      );
    }
    final rows = await _dao.saveRates(
      rates: [
        for (final quote in monthly)
          (date: quote.date, ratePercent: quote.ratePercent),
      ],
      source: ExchangeRateSource.cbr,
    );
    return [for (final row in rows) _map(row)];
  }

  @override
  Future<CbrKeyRate> saveManual(LocalDate date, Decimal ratePercent) async {
    final monthStart = LocalDate(date.year, date.month, 1);
    final row = await _dao.saveRate(
      date: monthStart,
      ratePercent: ratePercent,
      source: ExchangeRateSource.manual,
    );
    return _map(row);
  }

  static CbrKeyRate _map(CbrKeyRateRow row) => CbrKeyRate(
    id: row.id,
    date: row.date,
    ratePercent: row.ratePercent,
    source: row.source,
    fetchedAt: row.fetchedAt,
  );
}
