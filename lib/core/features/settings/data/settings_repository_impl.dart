import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/database/daos/settings_dao.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';

/// Реализация настроек: базовая валюта (BR-C-5), отображение (D21.4),
/// ставка налога (D21.6).
final class SettingsRepositoryImpl
    implements SettingsRepository, DisplaySettingsRepository {
  const SettingsRepositoryImpl(this._dao);

  final SettingsDao _dao;

  @override
  Stream<Currency> watchBaseCurrency() => _dao.watchBaseCurrency().map(_map);

  @override
  Future<Currency> getBaseCurrency() async =>
      _map(await _dao.getBaseCurrency());

  @override
  Future<void> setBaseCurrency(String code) => _dao.setBaseCurrency(code);

  @override
  Stream<bool> watchAmountsHidden() => _dao.watchAmountsHidden();

  @override
  Future<bool> getAmountsHidden() => _dao.getAmountsHidden();

  @override
  Future<void> setAmountsHidden(bool hidden) => _dao.setAmountsHidden(hidden);

  @override
  Stream<AppThemePreference> watchThemePreference() =>
      _dao.watchThemePreference();

  @override
  Future<AppThemePreference> getThemePreference() => _dao.getThemePreference();

  @override
  Future<void> setThemePreference(AppThemePreference preference) =>
      _dao.setThemePreference(preference);

  @override
  Future<int> getTaxRatePercent() => _dao.getTaxRatePercent();

  @override
  Stream<int> watchTaxRatePercent() => _dao.watchTaxRatePercent();

  @override
  Future<void> setTaxRatePercent(int percent) =>
      _dao.setTaxRatePercent(percent);

  static Currency _map(CurrencyRow row) => Currency(
    code: row.code,
    name: row.name,
    fractionDigits: row.fractionDigits,
    isPreset: row.isPreset,
    isEnabled: row.isEnabled,
  );
}
