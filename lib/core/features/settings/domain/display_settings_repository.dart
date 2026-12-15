/// Выбор темы оформления (22.19): системная, светлая или тёмная.
enum AppThemePreference { system, light, dark }

/// Настройки отображения (D21.4): начальное состояние блюра сумм на Главной;
/// выбор темы (22.19).
///
/// Отдельный узкий контракт: потребителям базовой валюты не нужно знать о
/// настройках отображения. Реализуется `SettingsRepositoryImpl`.
abstract interface class DisplaySettingsRepository {
  /// Поток настройки «скрывать суммы при входе»; отсутствие ключа — `false`.
  Stream<bool> watchAmountsHidden();

  Future<bool> getAmountsHidden();

  Future<void> setAmountsHidden(bool hidden);

  /// Поток выбора темы; отсутствие ключа и мусор — системная тема.
  Stream<AppThemePreference> watchThemePreference();

  Future<AppThemePreference> getThemePreference();

  Future<void> setThemePreference(AppThemePreference preference);
}
