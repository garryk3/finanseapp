import 'dart:async';

import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:signals/signals.dart';

/// Настройки: базовая валюта, отображение сумм, тема, ставка налога и
/// переходы (10.3, D21.4, 22.19).
class SettingsViewModel {
  SettingsViewModel({required this.repository, required this.display});

  final SettingsRepository repository;
  final DisplaySettingsRepository display;

  final Signal<Currency?> baseCurrency = signal(null);

  /// Скрывать суммы при входе на Главную (D21.4); персистится в `app_settings`.
  final Signal<bool> amountsHidden = signal(false);

  /// Выбор темы оформления (22.19); применяется приложением через подписку
  /// на тот же поток настроек.
  final Signal<AppThemePreference> themePreference = signal(
    AppThemePreference.system,
  );

  /// Ставка налога с процентов по вкладам, % (22.19).
  final Signal<int> taxRatePercent = signal(defaultTaxRatePercent);

  /// Введённое значение ставки нечисловое или вне 0..100.
  final Signal<bool> taxRateInvalid = signal(false);

  StreamSubscription<Currency>? _subscription;
  StreamSubscription<bool>? _amountsHiddenSubscription;
  StreamSubscription<AppThemePreference>? _themeSubscription;
  bool _disposed = false;

  void init() {
    _subscription?.cancel();
    _subscription = repository.watchBaseCurrency().listen((currency) {
      if (_disposed) return;
      baseCurrency.value = currency;
    }, onError: (Object _) {});
    _amountsHiddenSubscription?.cancel();
    _amountsHiddenSubscription = display.watchAmountsHidden().listen((hidden) {
      if (_disposed) return;
      amountsHidden.value = hidden;
    }, onError: (Object _) {});
    _themeSubscription = display.watchThemePreference().listen((preference) {
      if (_disposed) return;
      themePreference.value = preference;
    }, onError: (Object _) {});
    unawaited(_loadTaxRate());
  }

  Future<void> _loadTaxRate() async {
    try {
      final percent = await repository.getTaxRatePercent();
      if (_disposed) return;
      taxRatePercent.value = percent;
    } on Object {
      // Остаётся дефолт; поле покажет 13.
    }
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    if (_disposed) return;
    themePreference.value = preference;
    try {
      await display.setThemePreference(preference);
    } on Object {
      // Значение уже показано; подписка вернёт фактическое состояние.
    }
  }

  /// Ввод черновика ставки (22.80): валидация и показ без записи в БД на
  /// каждый символ; сохранение — только по завершении ввода/потере фокуса.
  void setTaxRateDraftRaw(String raw) {
    if (_disposed) return;
    final percent = int.tryParse(raw.trim());
    if (percent == null ||
        percent < minTaxRatePercent ||
        percent > maxTaxRatePercent) {
      taxRateInvalid.value = true;
      return;
    }
    taxRateInvalid.value = false;
    taxRatePercent.value = percent;
  }

  /// Сохраняет последнее валидное значение ставки (onSubmitted/потеря фокуса).
  Future<void> commitTaxRate() async {
    if (_disposed || taxRateInvalid.value) return;
    try {
      await repository.setTaxRatePercent(taxRatePercent.value);
    } on Object {
      if (!_disposed) taxRateInvalid.value = true;
    }
  }

  /// Совместимость: валидное значение сразу сохраняется.
  Future<void> setTaxRatePercentRaw(String raw) async {
    setTaxRateDraftRaw(raw);
    await commitTaxRate();
  }

  Future<void> setAmountsHidden(bool hidden) async {
    if (_disposed) return;
    amountsHidden.value = hidden;
    try {
      await display.setAmountsHidden(hidden);
    } on Object {
      // Значение уже показано; подписка вернёт фактическое состояние.
    }
  }

  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _amountsHiddenSubscription?.cancel();
    _themeSubscription?.cancel();
  }
}
