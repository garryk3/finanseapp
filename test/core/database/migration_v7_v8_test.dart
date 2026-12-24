import 'dart:io';

import 'package:drift/native.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../generated_migrations/schema_v7.dart' as v7;

/// Миграция v7→v8: nullable `subgroups.color_key` и сохранность данных (26.1).
void main() {
  test('v7→v8: color_key добавлен, данные целы', () async {
    final directory = await Directory.systemTemp.createTemp(
      'finanseapp_migration_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final path = p.join(directory.path, 'v7.sqlite');

    final old = v7.DatabaseAtV7(NativeDatabase(File(path)));
    await old.customStatement(
      'INSERT INTO currencies (code, name, normalized_name, fraction_digits) '
      "VALUES ('RUB', 'Российский рубль', 'российский рубль', 2)",
    );
    await old.customStatement(
      'INSERT INTO subgroups '
      '(id, kind, name, normalized_name, created_at) VALUES '
      "(1, 'bank', 'Банк', 'банк', '2026-01-01T00:00:00.000000Z'), "
      "(2, 'broker', 'Брокер', 'брокер', '2026-01-01T00:00:00.000000Z')",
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
    expect(appDatabaseSchemaVersion, greaterThanOrEqualTo(8));

    final columns = await db.customSelect('PRAGMA table_info(subgroups)').get();
    final colorColumn = columns
        .map((row) => row.data)
        .where((row) => row['name'] == 'color_key')
        .single;
    expect(colorColumn['notnull'], 0);

    final subgroups = await db.select(db.subgroups).get();
    expect(subgroups.map((s) => s.id), [1, 2]);
    expect(subgroups.map((s) => s.colorKey), everyElement(isNull));
    expect((await db.select(db.assets).get()).single.name, 'Вклад');

    await db.referencesDao.renameSubgroup(1, 'Банк', colorKey: '#A1B2C3');
    final updated = await db.select(db.subgroups).get();
    expect(updated.firstWhere((s) => s.id == 1).colorKey, '#A1B2C3');
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });
}
