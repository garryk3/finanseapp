import 'dart:async';

import 'package:finanseapp/app/splash_screen.dart';
import 'package:finanseapp/app/theme/app_theme_mode.dart';
import 'package:finanseapp/app/theme/brand_theme.dart';
import 'package:finanseapp/app/theme/splash_theme.dart';
import 'package:finanseapp/app/uikit_strings.dart';
import 'package:flutter_uikit/flutter_uikit.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Гейт холодного старта: видео-заставка до [duration], затем приложение.
///
/// Показывается с первого кадра, даже если DI/БД ещё собираются. Если приложение
/// не готово к концу заставки, показывается статичный loading-экран; как только
/// [child] появляется, он заменяет loading. За последние [fadeDuration] до
/// [duration] приложение монтируется поверх заставки и проявляется (видимая
/// заставка не дольше [duration]); при reduce-motion смена мгновенная.
/// Повторный child не перезапускает заставку (важно для restart после импорта
/// backup).
///
/// На не-Android (`enabled == false`) гейт прозрачен: child или пустой виджет,
/// поэтому Linux e2e не ждёт видео.
class StartupSplash extends StatefulWidget {
  const StartupSplash({
    super.key,
    required this.child,
    this.enabled = true,
    this.duration = const Duration(milliseconds: 2500),
    this.fadeDuration = const Duration(milliseconds: 200),
    this.splashBuilder,
    this.themePreferences,
  });

  /// Приложение; null — DI ещё не готов.
  final Widget? child;
  final bool enabled;
  final Duration duration;

  /// Проявление приложения поверх заставки в конце [duration].
  final Duration fadeDuration;

  /// Тестовый/альтернативный splash; по умолчанию [SplashScreen].
  final WidgetBuilder? splashBuilder;

  /// Выбор темы из настроек (22.19): пока DI не собран стрима нет —
  /// системная тема; как только приходит, заставка перекрашивается.
  final Stream<AppThemePreference>? themePreferences;

  @override
  State<StartupSplash> createState() => _StartupSplashState();
}

class _StartupSplashState extends State<StartupSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;
  Timer? _revealTimer;
  Timer? _finishTimer;
  late bool _done = !widget.enabled;
  bool _revealed = false;
  bool _fadeEnabled = false;
  StreamSubscription<AppThemePreference>? _themeSubscription;
  final ValueNotifier<AppThemePreference> _themePreference = ValueNotifier(
    AppThemePreference.system,
  );

  void _subscribeTheme() {
    _themeSubscription?.cancel();
    _themeSubscription = widget.themePreferences?.listen(
      (preference) => _themePreference.value = preference,
      onError: (Object _) {},
    );
  }

  @override
  void initState() {
    super.initState();
    _subscribeTheme();
    // Создаём сразу: на Linux/в e2e (_done) dispose не должен трогать Ticker
    // деактивированного элемента.
    _fade = AnimationController(vsync: this, duration: widget.fadeDuration);
    // Отсчёт 2.5 с — от первого отрисованного кадра: прогрев движка/видео не
    // должен «съедать» заставку (QA TC-149).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _done) return;
      // _reset мог уже запустить таймеры до первого кадра.
      if (_revealTimer != null || _finishTimer != null) return;
      _start();
    });
  }

  @override
  void didUpdateWidget(covariant StartupSplash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.themePreferences, widget.themePreferences)) {
      _subscribeTheme();
    }
    if (oldWidget.child == null && widget.child != null) {
      if (!_done && _revealed) {
        // DI успел в окне 2.3–2.5 с: не появляемся на середине чужого фейда.
        if (_fadeEnabled && _fade.value < 1) {
          _fade
            ..value = 0
            ..forward();
        }
        return;
      }
      if (_done) {
        // DI дольше заставки: проявляем приложение вместо резкой подмены loading.
        if (_fadeEnabled) {
          _fade
            ..value = 0
            ..forward();
        }
        return;
      }
    }
    final restarted =
        oldWidget.enabled != widget.enabled ||
        oldWidget.duration != widget.duration ||
        oldWidget.fadeDuration != widget.fadeDuration;
    if (!restarted) return;
    _reset();
  }

  void _reset() {
    _revealTimer?.cancel();
    _finishTimer?.cancel();
    _fade
      ..stop()
      ..reset()
      ..duration = widget.fadeDuration;
    _done = !widget.enabled;
    _revealed = false;
    _fadeEnabled = false;
    _start();
  }

  void _start() {
    if (!widget.enabled || _done) return;
    final reduce = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    final fade = reduce ? Duration.zero : widget.fadeDuration;
    final revealAt = widget.duration - fade;
    if (fade > Duration.zero && revealAt > Duration.zero) {
      _fadeEnabled = true;
      _revealTimer = Timer(revealAt, () {
        if (!mounted) return;
        setState(() => _revealed = true);
        unawaited(_fade.forward());
      });
    }
    _finishTimer = Timer(widget.duration, () {
      if (!mounted) return;
      _fade.value = 1;
      setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    _finishTimer?.cancel();
    _themeSubscription?.cancel();
    _themePreference.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child ?? const SizedBox.shrink();
    final child = widget.child;
    final showSplash = !_done || child == null;
    final showApp = child != null && (_revealed || _done);
    return Stack(
      fit: StackFit.expand,
      // StartupSplash стоит выше ShadcnApp приложения: alignment не-directional.
      alignment: Alignment.topLeft,
      children: [
        // Непрозрачная база: под фейдом не проступает фон окна (light).
        const ColoredBox(color: AppSplashTheme.background),
        if (showSplash)
          _splashApp(
            _done
                ? const StartupLoadingScreen()
                : widget.splashBuilder?.call(context) ?? const SplashScreen(),
          )
        else
          const SizedBox.shrink(),
        if (showApp) _appOverlay(child) else const SizedBox.shrink(),
      ],
    );
  }

  Widget _appOverlay(Widget child) => FadeTransition(
    opacity: _fade,
    child: AnimatedBuilder(
      animation: _fade,
      builder: (context, child) => IgnorePointer(
        ignoring: _fade.value < 1,
        child: ExcludeSemantics(excluding: _fade.value < 1, child: child),
      ),
      child: child,
    ),
  );

  Widget _splashApp(Widget home) => ValueListenableBuilder(
    valueListenable: _themePreference,
    builder: (context, preference, _) => shadcn.ShadcnApp(
      debugShowCheckedModeBanner: false,
      theme: AppShadcnTheme.light(seedColor: AppBrandTheme.seedColor),
      darkTheme: AppShadcnTheme.dark(seedColor: AppBrandTheme.seedColor),
      themeMode: appThemeModeOf(preference),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        AppUIKitStringsDelegate(),
      ],
      supportedLocales: const [Locale('ru')],
      home: home,
    ),
  );
}

/// Статичный экран между заставкой и готовым приложением (DI дольше 2.5 с).
class StartupLoadingScreen extends StatelessWidget {
  const StartupLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTheme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSplashTheme.overlayStyle,
      child: ColoredBox(
        color: AppSplashTheme.background,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSpinner(
                semanticLabel: l10n.commonLoading,
                color: AppSplashTheme.foreground,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                l10n.appTitle,
                style: tokens.textTheme.headlineMedium.copyWith(
                  color: AppSplashTheme.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
