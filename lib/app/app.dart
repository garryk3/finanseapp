import 'dart:async';

import 'package:finanseapp/app/router.dart';
import 'package:finanseapp/app/theme/app_theme_mode.dart';
import 'package:finanseapp/app/theme/brand_theme.dart';
import 'package:finanseapp/app/uikit_strings.dart';
import 'package:flutter_uikit/flutter_uikit.dart';
import 'package:finanseapp/core/di/service_locator.dart';
import 'package:finanseapp/core/features/applock/logic/applock_controller.dart';
import 'package:finanseapp/core/features/applock/logic/applock_view_model.dart';
import 'package:finanseapp/core/features/applock/ui/applock_back_dispatcher.dart';
import 'package:finanseapp/core/features/applock/ui/applock_gate.dart';
import 'package:finanseapp/core/features/onboarding/domain/onboarding_repository.dart';
import 'package:finanseapp/core/features/onboarding/ui/onboarding_gate.dart';
import 'package:finanseapp/core/features/recurring/logic/recurring_catchup_service.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/domain/settings_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/exchange_rate_events.dart';
import 'package:finanseapp/core/features/currencies/logic/startup_data_preloader.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Корневой виджет приложения: темы, локализация (ru), маршрутизация.
class FinanseApp extends StatefulWidget {
  const FinanseApp({super.key, required this.locator});

  final ServiceLocator locator;

  @override
  State<FinanseApp> createState() => _FinanseAppState();
}

class _FinanseAppState extends State<FinanseApp> with WidgetsBindingObserver {
  late final GoRouter _router = buildRouter(locator: widget.locator);
  late final RecurringCatchupService _catchup = widget.locator
      .get<RecurringCatchupService>();
  late final StartupDataPreloader _preloader = widget.locator
      .get<StartupDataPreloader>();
  EffectCleanup? _rateCleanup;
  Timer? _dateChangeTimer;

  /// Выбор темы из настроек (22.19): до первого значения стрима —
  /// системная тема (как до этой задачи).
  final Signal<AppThemePreference> _themePreference = signal(
    AppThemePreference.system,
  );
  StreamSubscription<AppThemePreference>? _themeSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _themeSubscription = widget.locator
        .get<DisplaySettingsRepository>()
        .watchThemePreference()
        .listen(
          (preference) => _themePreference.value = preference,
          onError: (Object _) {},
        );
    // После ручного курса/ответа ЦБ догоняем отложенные периоды (D5, D8).
    _rateCleanup = exchangeRateRevision.subscribe((_) {
      unawaited(_catchup.catchUp());
    });
    // Автообновление курсов/ставки на «сегодня» (D21.3/R2): после первого
    // кадра, чтобы не блокировать старт приложения. В production загрузка
    // уже стартовала из buildAppLocator (этап 29); вызов идемпотентен.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_preloader.start());
    });
    _scheduleDateChangeRefresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_catchup.catchUp());
      unawaited(_preloader.start());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _rateCleanup?.call();
    _dateChangeTimer?.cancel();
    unawaited(_themeSubscription?.cancel());
    super.dispose();
  }

  /// Смена локальной даты (R2): один таймер до ближайшей полуночи; после
  /// срабатывания обновляем курсы/ставку и переставляем таймер.
  void _scheduleDateChangeRefresh() {
    _dateChangeTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _dateChangeTimer = Timer(
      nextMidnight.difference(now) + const Duration(seconds: 1),
      () {
        unawaited(_preloader.start());
        _scheduleDateChangeRefresh();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ServiceLocator locator = widget.locator;
    // Ядро на shadcn (22.6): `ShadcnApp` ставит тему, локализации
    // (`ShadcnLocalizations` — автоматически) и корневой `ToastLayer`
    // поверх Navigator — поэтому тосты видны и из контента
    // диалогов/шторок. Material-делегаты сняты: feature-код мигрирован
    // на shadcn/uikit (шаг 3), а intl-данные дат ru инициализируются в main().
    return SignalBuilder(
      builder: (context) => shadcn.ShadcnApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: AppShadcnTheme.light(seedColor: AppBrandTheme.seedColor),
        darkTheme: AppShadcnTheme.dark(seedColor: AppBrandTheme.seedColor),
        themeMode: appThemeModeOf(_themePreference.value),
        routeInformationProvider: _router.routeInformationProvider,
        routeInformationParser: _router.routeInformationParser,
        routerDelegate: _router.routerDelegate,
        // BACK под локом поглощается до pop маршрута (BR-Sec-6).
        backButtonDispatcher: ApplockBackDispatcher(
          locator.get<ApplockController>(),
        ),
        // Гейт защиты поверх навигатора: лок-скрин перекрывает любой маршрут
        // и при этом имеет тему и локализацию (BR-Sec-6).
        builder: (context, child) => AppLockGate(
          controller: locator.get<ApplockController>(),
          lockViewModel: locator.get<ApplockViewModel>(),
          child: OnboardingGate(
            repository: locator.get<OnboardingRepository>(),
            settingsRepository: locator.get<SettingsRepository>(),
            currencyRepository: locator.get<CurrencyRepository>(),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          AppUIKitStringsDelegate(),
        ],
        locale: const Locale('ru'),
        supportedLocales: const [Locale('ru')],
      ),
    );
  }
}
