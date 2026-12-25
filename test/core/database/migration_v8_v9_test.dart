import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../generated_migrations/schema_v8.dart' as v8;

/// Миграция v8→v9: таблица ключевых ставок ЦБ и сохранность данных (26.7).
void main() {
  test('v8→v9: cbr_key_rates создана, данные целы', () async {
    final directory = await Directory.systemTemp.createTemp(
      'finanseapp_migration_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final path = p.join(directory.path, 'v8.sqlite');

    final old = v8.DatabaseAtV8(NativeDatabase(File(path)));
    await old.customStatement(
      'INSERT INTO currencies (code, name, normalized_name, fraction_digits) '
      "VALUES ('RUB', 'Российский рубль', 'российский рубль', 2)",
    );
    await old.customStatement(
      'INSERT INTO subgroups '
      '(id, kind, name, normalized_name, color_key, created_at) VALUES '
      "(1, 'bank', 'Банк', 'банк', '#12AB34', "
      "'2026-01-01T00:00:00.000000Z')",
    );
    await old.close();

    final db = AppDatabase(executor: NativeDatabase(File(path)));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), appDatabaseSchemaVersion);
    expect(appDatabaseSchemaVersion, greaterThanOrEqualTo(9));

    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name = 'cbr_key_rates'",
        )
        .get();
    expect(tables, hasLength(1));

    final subgroups = await db.select(db.subgroups).get();
    expect(subgroups.single.colorKey, '#12AB34');

    final dao = db.cbrKeyRatesDao;
    final saved = await dao.saveRate(
      date: LocalDate(2026, 1, 1),
      ratePercent: Decimal.fromInt(16),
      source: ExchangeRateSource.cbr,
    );
    expect(saved.ratePercent, Decimal.fromInt(16));
    expect(await dao.hasInMonth(2026, 1), isTrue);
    expect(await dao.hasInMonth(2026, 2), isFalse);

    // Ручная ставка не перезаписывается ответом ЦБ.
    await dao.saveRate(
      date: LocalDate(2026, 1, 1),
      ratePercent: Decimal.fromInt(15),
      source: ExchangeRateSource.manual,
    );
    final kept = await dao.saveRate(
      date: LocalDate(2026, 1, 1),
      ratePercent: Decimal.fromInt(16),
      source: ExchangeRateSource.cbr,
    );
    expect(kept.ratePercent, Decimal.fromInt(15));
    expect(kept.source, ExchangeRateSource.manual);
    expect(CbrKeyRateRepository, isNotNull);
    expect(CbrKeyRateRepositoryImpl, isNotNull);
  });
}
