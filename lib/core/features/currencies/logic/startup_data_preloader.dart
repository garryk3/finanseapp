import 'dart:async';

import 'package:finanseapp/core/features/currencies/logic/key_rate_refresh_service.dart';
import 'package:finanseapp/core/features/currencies/logic/rate_refresh_service.dart';

/// Ранняя предзагрузка курсов валют и ключевой ставки ЦБ (этап 29).
///
/// Запускается при сборке DI — до splash/PIN-экрана и первого кадра
/// приложения — и переиспользуется жизненным циклом (resumed/полночь).
/// Одновременные вызовы [start] разделяют один in-flight Future, чтобы не
/// дублировать сетевые запросы; повторный вызов после завершения снова
/// обращается к сервисам, но их дневные guard'ы делают его no-op/skip в тот же
/// день (и дают повтор после сетевой ошибки).
///
/// Ошибки сети/источников здесь глушатся: их состояние показывают блоки
/// Главной (курсы/налог), а ручное обновление доступно пользователю.
final class StartupDataPreloader {
  StartupDataPreloader({
    required this.rateRefreshService,
    required this.keyRateRefreshService,
  });

  final RateRefreshService rateRefreshService;
  final KeyRateRefreshService keyRateRefreshService;

  Future<void>? _inFlight;

  /// Параллельно запускает обновление курсов и ключевой ставки.
  Future<void> start() {
    final existing = _inFlight;
    if (existing != null) return existing;
    late final Future<void> tracked;
    tracked = _run().whenComplete(() {
      if (identical(_inFlight, tracked)) _inFlight = null;
    });
    _inFlight = tracked;
    return tracked;
  }

  Future<void> _run() =>
      Future.wait<void>([_refreshRates(), _refreshKeyRate()]);

  Future<void> _refreshRates() async {
    try {
      await rateRefreshService.refreshToday();
    } on Exception {
      // Следующая попытка — на resumed, смене даты или вручную.
    }
  }

  Future<void> _refreshKeyRate() async {
    try {
      await keyRateRefreshService.refreshIfNeeded();
    } on Exception {
      // Ошибка отражается состоянием блока налога; повторим позже.
    }
  }
}
