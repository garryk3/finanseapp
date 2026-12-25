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
    final start = LocalDate(year, month, 1).toIsoString();
    final next = month == 12
        ? LocalDate(year + 1, 1, 1).toIsoString()
        : LocalDate(year, month + 1, 1).toIsoString();
    final row =
        await (select(cbrKeyRates)
              ..where(
                (r) =>
                    r.date.isBiggerOrEqualValue(start) &
                    r.date.isSmallerThanValue(next),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  /// Страница ключевых ставок: дата и id по убыванию, курсор
  /// `(beforeDate, beforeId)` эксклюзивно — вставки новых строк страницу не
  /// сдвигают.
  Future<List<CbrKeyRateRow>> page({
    required int limit,
    LocalDate? beforeDate,
    int? beforeId,
  }) {
    final query = select(cbrKeyRates);
    if (beforeDate != null && beforeId != null) {
      query.where(
        (r) =>
            r.date.isSmallerThanValue(beforeDate.toIsoString()) |
            (r.date.equalsValue(beforeDate) &
                r.id.isSmallerThanValue(beforeId)),
      );
    }
    query
      ..orderBy([
        (r) => OrderingTerm.desc(r.date),
        (r) => OrderingTerm.desc(r.id),
      ])
      ..limit(limit);
    return query.get();
  }

  /// Сохраняет ставку; ручная не перезаписывается ответом ЦБ.
  Future<CbrKeyRateRow> saveRate({
    required LocalDate date,
    required Decimal ratePercent,
    required ExchangeRateSource source,
  }) => transaction(
    () => _saveRate(
      date: date,
      ratePercent: ratePercent,
      source: source,
      fetchedAt: attachedDatabase.clock(),
    ),
  );

  /// Пакетное сохранение месячных ставок одной транзакцией: ручные записи не
  /// перезаписываются ответом ЦБ, неизменившиеся CBR-строки не переписываются.
  Future<List<CbrKeyRateRow>> saveRates({
    required List<({LocalDate date, Decimal ratePercent})> rates,
    required ExchangeRateSource source,
  }) => transaction(() async {
    final fetchedAt = attachedDatabase.clock();
    return [
      for (final rate in rates)
        await _saveRate(
          date: rate.date,
          ratePercent: rate.ratePercent,
          source: source,
          fetchedAt: fetchedAt,
        ),
    ];
  });

  Future<CbrKeyRateRow> _saveRate({
    required LocalDate date,
    required Decimal ratePercent,
    required ExchangeRateSource source,
    required DateTime fetchedAt,
  }) async {
    if (ratePercent <= Decimal.zero) {
      throw const DomainException(
        DomainErrorCode.validation,
        fieldErrors: {'rate': 'validationRatePositive'},
      );
    }
    // Инвариант таблицы — одна строка на месяц (YYYY-MM-01), даже при
    // прямом вызове DAO (29.9).
    final monthStart = LocalDate(date.year, date.month, 1);
    final existing = await findOnDate(monthStart);
    if (existing != null) {
      if (existing.source == ExchangeRateSource.manual &&
          source == ExchangeRateSource.cbr) {
        return existing;
      }
      if (existing.source == source && existing.ratePercent == ratePercent) {
        return existing;
      }
      await (update(cbrKeyRates)..where((r) => r.id.equals(existing.id))).write(
        CbrKeyRatesCompanion(
          ratePercent: Value(ratePercent),
          source: Value(source),
          fetchedAt: Value(fetchedAt),
        ),
      );
      return (select(
        cbrKeyRates,
      )..where((r) => r.id.equals(existing.id))).getSingle();
    }
    final id = await into(cbrKeyRates).insert(
      CbrKeyRatesCompanion.insert(
        date: monthStart,
        ratePercent: ratePercent,
        source: source,
        fetchedAt: fetchedAt,
      ),
    );
    return (select(cbrKeyRates)..where((r) => r.id.equals(id))).getSingle();
  }
}
