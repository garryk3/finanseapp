import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/database/daos/cbr_key_rates_dao.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_client.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';

/// Реализация репозитория ключевых ставок ЦБ поверх `CbrKeyRatesDao`.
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
  Future<List<CbrKeyRate>> refreshFromCbr({
    required LocalDate from,
    required LocalDate to,
  }) async {
    final quotes = await _client.fetch(from, to);
    final saved = <CbrKeyRate>[];
    for (final quote in quotes) {
      if (quote.date.compareTo(from) < 0 || quote.date.compareTo(to) > 0) {
        continue;
      }
      final row = await _dao.saveRate(
        date: quote.date,
        ratePercent: quote.ratePercent,
        source: ExchangeRateSource.cbr,
      );
      saved.add(_map(row));
    }
    if (saved.isEmpty) {
      throw const DomainException(
        DomainErrorCode.rateUnavailable,
        fieldErrors: {'rate': 'validationRateUnavailable'},
      );
    }
    return saved;
  }

  @override
  Future<CbrKeyRate> saveManual(LocalDate date, Decimal ratePercent) async {
    final row = await _dao.saveRate(
      date: date,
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
