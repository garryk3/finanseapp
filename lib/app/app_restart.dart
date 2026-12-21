import 'dart:async';

import 'package:finanseapp/app/app.dart';
import 'package:finanseapp/app/startup_splash.dart';
import 'package:finanseapp/core/di/service_locator.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Тик полного пересоздания приложения после импорта БД (BR-BU-6).
final ValueNotifier<int> appRestartTick = ValueNotifier<int>(0);

final List<Completer<void>> _restartWaiters = <Completer<void>>[];

/// Запрашивает полный restart; future завершается после сборки нового DI.
Future<void> restartApp() {
  final completer = Completer<void>();
  _restartWaiters.add(completer);
  appRestartTick.value++;
  return completer.future;
}

void completeAppRestart() {
  final waiters = [..._restartWaiters];
  _restartWaiters.clear();
  for (final waiter in waiters) {
    if (!waiter.isCompleted) waiter.complete();
  }
}

/// Владелец ServiceLocator: пересоздаёт его по [appRestartTick].
class AppRestartHost extends StatefulWidget {
  const AppRestartHost({
    super.key,
    required this.build,
    this.showSplash,
    this.splashDuration = const Duration(milliseconds: 2500),
    this.splashBuilder,
  });

  final Future<ServiceLocator> Function() build;

  /// null — только Android (S3); тесты/e2e на Linux не ждут splash.
  final bool? showSplash;
  final Duration splashDuration;
  final WidgetBuilder? splashBuilder;

  @override
  State<AppRestartHost> createState() => _AppRestartHostState();
}

class _AppRestartHostState extends State<AppRestartHost> {
  ServiceLocator? _locator;
  int _generation = 0;
  bool _restarting = false;

  @override
  void initState() {
    super.initState();
    appRestartTick.addListener(_restart);
    _load();
  }

  Future<void> _load() async {
    final locator = await widget.build();
    if (!mounted) return;
    setState(() {
      _locator = locator;
      _generation++;
    });
    completeAppRestart();
  }

  Future<void> _restart() async {
    if (_restarting) return;
    _restarting = true;
    final old = _locator;
    setState(() => _locator = null);
    await old?.reset();
    await _load();
    _restarting = false;
  }

  @override
  void dispose() {
    appRestartTick.removeListener(_restart);
    _locator?.reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locator = _locator;
    return StartupSplash(
      enabled:
          widget.showSplash ?? defaultTargetPlatform == TargetPlatform.android,
      duration: widget.splashDuration,
      splashBuilder: widget.splashBuilder,
      // Заставка следует выбору темы из настроек (22.19); до сборки DI — null.
      themePreferences: locator
          ?.get<DisplaySettingsRepository>()
          .watchThemePreference(),
      child: locator == null
          ? null
          : FinanseApp(key: ValueKey(_generation), locator: locator),
    );
  }
}
