import 'package:drift/drift.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/database/tables/app_settings.dart';
import 'package:finanseapp/core/database/tables/currencies.dart';
import 'package:finanseapp/core/database/seed/seed_data.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';

part 'settings_dao.g.dart';

/// Настройки приложения и выбранная базовая валюта.
@DriftAccessor(tables: [AppSettings, Currencies])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Stream<CurrencyRow> watchBaseCurrency() {
    final query = select(currencies).join([
      innerJoin(appSettings, appSettings.value.equalsExp(currencies.code)),
    ])..where(appSettings.key.equals(baseCurrencySettingKey));
    return query.watchSingle().map((row) => row.readTable(currencies));
  }

  Future<CurrencyRow> getBaseCurrency() async {
    final query = select(currencies).join([
      innerJoin(appSettings, appSettings.value.equalsExp(currencies.code)),
    ])..where(appSettings.key.equals(baseCurrencySettingKey));
    final row = await query.getSingleOrNull();
    if (row == null) {
      throw const DomainException(
        DomainErrorCode.notFound,
        fieldErrors: {'baseCurrencyCode': 'validationBaseCurrencyMissing'},
      );
    }
    return row.readTable(currencies);
  }

  Future<String?> getValue(String key) async {
    final row = await (select(
      appSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Поток значения настройки; `null` — ключа нет.
  Stream<String?> watchValue(String key) =>
      (select(appSettings)..where((s) => s.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.value);

  /// Настройка «скрывать суммы при входе» (D21.4); отсутствие ключа — `false`.
  Stream<bool> watchAmountsHidden() =>
      watchValue(amountsHiddenSettingKey).map(_parseBool);

  Future<bool> getAmountsHidden() async =>
      _parseBool(await getValue(amountsHiddenSettingKey));

  Future<void> setAmountsHidden(bool hidden) =>
      setValue(amountsHiddenSettingKey, hidden ? 'true' : 'false');

  /// Выбор темы оформления (22.19); отсутствие ключа и мусор — системная.
  Stream<AppThemePreference> watchThemePreference() =>
      watchValue(themePreferenceSettingKey).map(_parseThemePreference);

  Future<AppThemePreference> getThemePreference() async =>
      _parseThemePreference(await getValue(themePreferenceSettingKey));

  Future<void> setThemePreference(AppThemePreference preference) =>
      setValue(themePreferenceSettingKey, preference.name);

  static AppThemePreference _parseThemePreference(String? value) =>
      switch (value) {
        'light' => AppThemePreference.light,
        'dark' => AppThemePreference.dark,
        _ => AppThemePreference.system,
      };

  /// Поток ставки налога с процентов, % (23.4); отсутствие/мусор — дефолт.
  Stream<int> watchTaxRatePercent() =>
      watchValue(taxRatePercentSettingKey).map(_parseTaxRatePercent);

  /// Ставка налога с процентов, % (D21.6/X2); отсутствие/мусор — дефолт.
  Future<int> getTaxRatePercent() async =>
      _parseTaxRatePercent(await getValue(taxRatePercentSettingKey));

  static int _parseTaxRatePercent(String? raw) {
    final parsed = raw == null ? null : int.tryParse(raw);
    if (parsed == null ||
        parsed < minTaxRatePercent ||
        parsed > maxTaxRatePercent) {
      return defaultTaxRatePercent;
    }
    return parsed;
  }

  Future<void> setTaxRatePercent(int percent) async {
    if (percent < minTaxRatePercent || percent > maxTaxRatePercent) {
      throw const DomainException(
        DomainErrorCode.validation,
        fieldErrors: {'taxRatePercent': 'validationTaxRateOutOfRange'},
      );
    }
    await setValue(taxRatePercentSettingKey, '$percent');
  }

  static bool _parseBool(String? value) => value == 'true';

  Future<void> setValue(String key, String value) =>
      into(appSettings).insertOnConflictUpdate(
        AppSettingsCompanion.insert(
          key: key,
          value: value,
          updatedAt: attachedDatabase.clock(),
        ),
      );

  Future<void> setBaseCurrency(String code) => transaction(() async {
    final currency = await (select(
      currencies,
    )..where((c) => c.code.equals(code))).getSingleOrNull();
    if (currency == null) {
      throw const DomainException(
        DomainErrorCode.notFound,
        fieldErrors: {'baseCurrencyCode': 'validationCurrencyNotFound'},
      );
    }
    if (!currency.isEnabled) {
      throw const DomainException(
        DomainErrorCode.validation,
        fieldErrors: {'baseCurrencyCode': 'validationCurrencyDisabled'},
      );
    }
    await into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(
        key: baseCurrencySettingKey,
        value: code,
        updatedAt: attachedDatabase.clock(),
      ),
    );
  });
}
