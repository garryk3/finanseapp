import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/database/tables/cbr_key_rates.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';

part 'cbr_key_rates_dao.g.dart';

/// Ключевые ставки ЦБ РФ: чтение истории, ручное редактирование и кэш ЦБ.
@DriftAccessor(tables: [CbrKeyRates])
class CbrKeyRatesDao extends DatabaseAccessor<AppDatabase>
    with _$CbrKeyRatesDaoMixin {
  CbrKeyRatesDao(super.db);

  Stream<List<CbrKeyRateRow>> watchAll() =>
      (select(cbrKeyRates)..orderBy([
            (r) => OrderingTerm.desc(r.date),
            (r) => OrderingTerm.desc(r.id),
          ]))
          .watch();

  Future<List<CbrKeyRateRow>> getAll() =>
      (select(cbrKeyRates)..orderBy([
            (r) => OrderingTerm.desc(r.date),
            (r) => OrderingTerm.desc(r.id),
          ]))
          .get();

  Future<CbrKeyRateRow?> findOnDate(LocalDate date) => (select(
    cbrKeyRates,
  )..where((r) => r.date.equalsValue(date))).getSingleOrNull();

  Future<CbrKeyRateRow?> findLatestOnOrBefore(LocalDate date) =>
      (select(cbrKeyRates)
            ..where((r) => r.date.isSmallerOrEqualValue(date.toIsoString()))
            ..orderBy([(r) => OrderingTerm.desc(r.date)])
            ..limit(1))
          .getSingleOrNull();

  Future<bool> hasInMonth(int year, int month) async {
    final all = await getAll();
    return all.any((r) => r.date.year == year && r.date.month == month);
  }

  /// Сохраняет ставку; ручная не перезаписывается ответом ЦБ.
  Future<CbrKeyRateRow> saveRate({
    required LocalDate date,
    required Decimal ratePercent,
    required ExchangeRateSource source,
  }) => transaction(() async {
    if (ratePercent <= Decimal.zero) {
      throw const DomainException(
        DomainErrorCode.validation,
        fieldErrors: {'rate': 'validationRatePositive'},
      );
    }
    final existing = await findOnDate(date);
    if (existing != null) {
      if (existing.source == ExchangeRateSource.manual &&
          source == ExchangeRateSource.cbr) {
        return existing;
      }
      await (update(cbrKeyRates)..where((r) => r.id.equals(existing.id))).write(
        CbrKeyRatesCompanion(
          ratePercent: Value(ratePercent),
          source: Value(source),
          fetchedAt: Value(attachedDatabase.clock()),
        ),
      );
      return (select(
        cbrKeyRates,
      )..where((r) => r.id.equals(existing.id))).getSingle();
    }
    final id = await into(cbrKeyRates).insert(
      CbrKeyRatesCompanion.insert(
        date: date,
        ratePercent: ratePercent,
        source: source,
        fetchedAt: attachedDatabase.clock(),
      ),
    );
    return (select(cbrKeyRates)..where((r) => r.id.equals(id))).getSingle();
  });
}
