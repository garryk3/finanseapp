import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/database/seed/seed_data.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/settings/data/settings_repository_impl.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../database/database_fixtures.dart';

void main() {
  late AppDatabase db;
  late SettingsRepositoryImpl repository;

  setUp(() {
    db = openTestDatabase();
    repository = SettingsRepositoryImpl(db.settingsDao);
  });

  tearDown(() async {
    await db.close();
  });

  test('базовая валюта по умолчанию RUB и меняется', () async {
    expect((await repository.getBaseCurrency()).code, 'RUB');

    await repository.setBaseCurrency('USD');

    expect((await repository.getBaseCurrency()).code, 'USD');
    expect((await repository.watchBaseCurrency().first).code, 'USD');
  });

  test('выключенную валюту нельзя выбрать базовой', () async {
    await db.currenciesDao.setEnabled('EUR', false);

    await expectLater(
      repository.setBaseCurrency('EUR'),
      throwsA(isA<DomainException>()),
    );
    expect((await repository.getBaseCurrency()).code, 'RUB');
  });

  test(
    'настройка «скрывать суммы при входе» по умолчанию false и меняется',
    () async {
      expect(await repository.getAmountsHidden(), isFalse);
      expect(await repository.watchAmountsHidden().first, isFalse);

      await repository.setAmountsHidden(true);

      expect(await repository.getAmountsHidden(), isTrue);
      expect(await repository.watchAmountsHidden().first, isTrue);

      await repository.setAmountsHidden(false);

      expect(await repository.getAmountsHidden(), isFalse);
    },
  );

  test('тема по умолчанию системная, меняется и переживает мусор', () async {
    expect(await repository.getThemePreference(), AppThemePreference.system);
    expect(
      await repository.watchThemePreference().first,
      AppThemePreference.system,
    );

    await repository.setThemePreference(AppThemePreference.dark);
    expect(await repository.getThemePreference(), AppThemePreference.dark);
    expect(
      await repository.watchThemePreference().first,
      AppThemePreference.dark,
    );

    await repository.setThemePreference(AppThemePreference.light);
    expect(await repository.getThemePreference(), AppThemePreference.light);

    await db.settingsDao.setValue(themePreferenceSettingKey, 'neon');
    expect(await repository.getThemePreference(), AppThemePreference.system);
  });

  test('ставка налога по умолчанию 13 и меняется', () async {
    expect(await repository.getTaxRatePercent(), defaultTaxRatePercent);

    await repository.setTaxRatePercent(20);
    expect(await repository.getTaxRatePercent(), 20);

    await repository.setTaxRatePercent(0);
    expect(await repository.getTaxRatePercent(), 0);
  });

  test('ставка налога вне 0..100 отклоняется', () async {
    await expectLater(
      repository.setTaxRatePercent(101),
      throwsA(isA<DomainException>()),
    );
    await expectLater(
      repository.setTaxRatePercent(-1),
      throwsA(isA<DomainException>()),
    );

    expect(await repository.getTaxRatePercent(), defaultTaxRatePercent);
  });

  test('мусорное значение ставки трактуется как дефолт', () async {
    await db.settingsDao.setValue(taxRatePercentSettingKey, 'abc');

    expect(await repository.getTaxRatePercent(), defaultTaxRatePercent);
  });

  test('поток ставки налога: дефолт, изменения и мусор (23.4)', () async {
    expect(await repository.watchTaxRatePercent().first, defaultTaxRatePercent);

    await repository.setTaxRatePercent(20);
    expect(await repository.watchTaxRatePercent().first, 20);

    await db.settingsDao.setValue(taxRatePercentSettingKey, 'abc');
    expect(await repository.watchTaxRatePercent().first, defaultTaxRatePercent);
  });
}
