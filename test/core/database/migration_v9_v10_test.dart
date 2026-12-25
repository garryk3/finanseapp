import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../generated_migrations/schema_v9.dart' as v9;

/// Миграция v9→v10: дневные ключевые ставки ЦБ сжимаются в месячные
/// (дата — 1-е число месяца), ручная ставка месяца имеет приоритет.
void main() {
  test('v9→v10: дневные ставки сжаты в месячные, данные целы', () async {
    final directory = await Directory.systemTemp.createTemp(
      'finanseapp_migration_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final path = p.join(directory.path, 'v9.sqlite');

    final old = v9.DatabaseAtV9(NativeDatabase(File(path)));
    const fetchedAt = '2026-01-01T00:00:00.000000Z';
    Future<void> insert(String date, String rate, String source) =>
        old.customStatement(
          'INSERT INTO cbr_key_rates (date, rate_percent, source, fetched_at) '
          'VALUES (?, ?, ?, ?)',
          [date, rate, source, fetchedAt],
        );
    await insert('2026-01-05', '16', 'cbr');
    await insert('2026-01-10', '16', 'cbr');
    await insert('2026-02-03', '16', 'cbr');
    await insert('2026-02-16', '15', 'cbr');
    await insert('2026-02-28', '15', 'cbr');
    await insert('2026-03-03', '15', 'cbr');
    await insert('2026-04-02', '15', 'cbr');
    await insert('2026-04-15', '14', 'manual');
    await old.close();

    final db = AppDatabase(executor: NativeDatabase(File(path)));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), appDatabaseSchemaVersion);
    expect(appDatabaseSchemaVersion, greaterThanOrEqualTo(10));

    final rows = await db.cbrKeyRatesDao.getAll();
    expect(rows.map((r) => r.date), [
      LocalDate(2026, 4, 1),
      LocalDate(2026, 3, 1),
      LocalDate(2026, 2, 1),
      LocalDate(2026, 1, 1),
    ]);
    final byDate = {for (final row in rows) row.date: row};
    // Январь без котировки на 1-е — первая строка месяца.
    expect(byDate[LocalDate(2026, 1, 1)]!.ratePercent, Decimal.fromInt(16));
    expect(byDate[LocalDate(2026, 1, 1)]!.source, ExchangeRateSource.cbr);
    // Февраль: на 1-е действует ставка предыдущей строки (16%), смена 16-го
    // февраля вступает в марте.
    expect(byDate[LocalDate(2026, 2, 1)]!.ratePercent, Decimal.fromInt(16));
    expect(byDate[LocalDate(2026, 3, 1)]!.ratePercent, Decimal.fromInt(15));
    // Апрель: ручная строка месяца побеждает CBR.
    expect(byDate[LocalDate(2026, 4, 1)]!.ratePercent, Decimal.fromInt(14));
    expect(byDate[LocalDate(2026, 4, 1)]!.source, ExchangeRateSource.manual);

    expect(await db.cbrKeyRatesDao.hasInMonth(2026, 2), isTrue);
    expect(await db.cbrKeyRatesDao.hasInMonth(2026, 5), isFalse);
    final integrity = await db
        .customSelect('PRAGMA integrity_check')
        .getSingle();
    expect(integrity.read<String>('integrity_check'), 'ok');
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('v9→v10: ручная ставка прошлого месяца не залипает manual', () async {
    final directory = await Directory.systemTemp.createTemp(
      'finanseapp_migration_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final path = p.join(directory.path, 'v9.sqlite');
    final old = v9.DatabaseAtV9(NativeDatabase(File(path)));
    const fetchedAt = '2026-01-01T00:00:00.000000Z';
    await old.customStatement(
      'INSERT INTO cbr_key_rates (date, rate_percent, source, fetched_at) '
      'VALUES (?, ?, ?, ?)',
      ['2026-05-31', '13', 'manual', fetchedAt],
    );
    await old.customStatement(
      'INSERT INTO cbr_key_rates (date, rate_percent, source, fetched_at) '
      'VALUES (?, ?, ?, ?)',
      ['2026-06-02', '15', 'cbr', fetchedAt],
    );
    await old.close();

    final db = AppDatabase(executor: NativeDatabase(File(path)));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();

    final rows = await db.cbrKeyRatesDao.getAll();
    final byDate = {for (final row in rows) row.date: row};
    // Май — ручной месяц.
    expect(byDate[LocalDate(2026, 5, 1)]!.source, ExchangeRateSource.manual);
    // Июнь унаследовал значение мая, но как CBR-строка и обновляется ЦБ.
    expect(byDate[LocalDate(2026, 6, 1)]!.ratePercent, Decimal.fromInt(13));
    expect(byDate[LocalDate(2026, 6, 1)]!.source, ExchangeRateSource.cbr);

    final updated = await db.cbrKeyRatesDao.saveRate(
      date: LocalDate(2026, 6, 1),
      ratePercent: Decimal.fromInt(14),
      source: ExchangeRateSource.cbr,
    );
    expect(updated.ratePercent, Decimal.fromInt(14));
  });
}
