import 'dart:io';

import 'package:drift/native.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../generated_migrations/schema_v6.dart' as v6;

/// Миграция v6→v7: таблица уведомлений и сохранность данных (23.11);
/// прогон до актуальной версии схемы.
void main() {
  test('v6→v7: таблица notifications создана, данные целы', () async {
    final directory = await Directory.systemTemp.createTemp(
      'finanseapp_migration_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final path = p.join(directory.path, 'v6.sqlite');

    final old = v6.DatabaseAtV6(NativeDatabase(File(path)));
    await old.customStatement(
      'INSERT INTO currencies (code, name, normalized_name, fraction_digits) '
      "VALUES ('RUB', 'Российский рубль', 'российский рубль', 2)",
    );
    await old.customStatement(
      'INSERT INTO assets '
      '(id, name, kind, currency_code, opening_value_minor, created_at) '
      "VALUES (1, 'Вклад', 'account', 'RUB', 100000, "
      "'2026-01-01T00:00:00.000000Z')",
    );
    await old.close();

    final db = AppDatabase(executor: NativeDatabase(File(path)));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), appDatabaseSchemaVersion);
    expect(appDatabaseSchemaVersion, greaterThanOrEqualTo(7));

    final tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    expect(
      tables.map((row) => row.read<String>('name')),
      contains('notifications'),
    );
    final indexes = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
        .get();
    expect(
      indexes.map((row) => row.read<String>('name')),
      contains('notifications_read_at'),
    );

    expect((await db.select(db.assets).get()).single.name, 'Вклад');
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });
}
