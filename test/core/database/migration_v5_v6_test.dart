import 'dart:io';

import 'package:drift/native.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../generated_migrations/schema_v5.dart' as v5;

/// Миграция v5→v6 на файловой БД с реальными данными (22.10).
///
/// v5 создаётся сгенерированной моделью `DatabaseAtV5`; затем файл открывается
/// как [AppDatabase], и drift выполняет onUpgrade. Проверяются
/// `user_version = 6`, бэкфилл `is_deposit_interest` по нормализованному
/// имени seed-категории и по `category_id` существующего автоправила
/// `deposit_interest` (категория переименована до миграции), сохранность
/// строк и поиск системной категории по флагу через DAO после апгрейда.
void main() {
  test('v5→v6: флаг процентов забэкфиллен, user_version=6, данные целы', () async {
    final directory = await Directory.systemTemp.createTemp(
      'finanseapp_migration_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final path = p.join(directory.path, 'v5.sqlite');

    final old = v5.DatabaseAtV5(NativeDatabase(File(path)));
    await _insertV5Fixtures(old);
    await old.close();

    final db = AppDatabase(executor: NativeDatabase(File(path)));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), appDatabaseSchemaVersion);

    final categories = await db.select(db.categories).get();
    final byId = {for (final category in categories) category.id: category};
    // Seed-имя без переименования — бэкфилл по нормализованному имени.
    expect(byId[1]?.isDepositInterest, isTrue);
    // Переименованная до миграции, но referenced автоправилом — по category_id.
    expect(byId[2]?.isDepositInterest, isTrue);
    expect(byId[2]?.name, 'Проценты');
    expect(byId[3]?.isDepositInterest, isFalse);
    expect(byId[3]?.name, 'Зарплата');

    // Поиск по флагу: после архивации первой помеченной категории
    // находится вторая (переименованная).
    await db.referencesDao.archiveCategory(1);
    expect(await db.referencesDao.findActiveDepositInterestCategoryId(), 2);

    final integrity = await db
        .customSelect('PRAGMA integrity_check')
        .getSingle();
    expect(integrity.read<String>('integrity_check'), 'ok');
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });
}

Future<void> _insertV5Fixtures(v5.DatabaseAtV5 db) async {
  const timestamp = '2026-01-01T00:00:00.000000Z';
  await db.customStatement(
    'INSERT INTO currencies (code, name, normalized_name, fraction_digits) '
    "VALUES ('RUB', 'Российский рубль', 'российский рубль', 2)",
  );
  await db.customStatement(
    'INSERT INTO categories '
    '(id, kind, name, normalized_name, is_preset) VALUES '
    "(1, 'income', 'Проценты по вкладу', 'проценты по вкладу', 1), "
    "(2, 'income', 'Проценты', 'проценты', 1), "
    "(3, 'income', 'Зарплата', 'зарплата', 1)",
  );
  await db.customStatement(
    'INSERT INTO assets '
    '(id, name, kind, currency_code, opening_value_minor, created_at) '
    "VALUES (1, 'Вклад', 'account', 'RUB', 100000, '$timestamp')",
  );
  await db.customStatement(
    'INSERT INTO recurring_cashflow_rules '
    '(id, strategy, kind, category_id, currency_code, account_id, '
    'affects_balance, start_date, created_at, updated_at) VALUES '
    "(1, 'deposit_interest', 'income', 2, 'RUB', 1, 1, "
    "'2026-01-15', '$timestamp', '$timestamp')",
  );
}
