// ignore_for_file: type=lint
// Зона дизайн-токенов: seed-цвет и прямые Color(...) разрешены только здесь
// (см. DESIGN.md, AGENTS.md «Сырые Material-виджеты»).
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_theme_tokens.dart';

/// Токены приложения: бренд-сид, заставка и точка чтения темы.
abstract final class AppTheme {
  /// Сид-цвет схемы. Черновик из DESIGN.md — заменить решением владельца.
  static const Color seedColor = Color(0xFF2E7D32);

  /// Фон видео-заставки: тёмно-зелёный, совпадает с фоном `finsplash.mp4`.
  static const Color splashBackground = Color(0xFF06110E);

  /// Прозрачный вариант фона заставки для градиентных «шторок» по краям.
  static const Color splashBackgroundTransparent = Color(0x0006110E);

  /// Текст/индикатор на тёмном фоне заставки (не зависит от темы).
  static const Color splashForeground = Color(0xFFFFFFFF);

  /// Системные бары на время заставки: тёмно-зелёные со светлыми иконками.
  static const SystemUiOverlayStyle splashOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: splashBackground,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: splashBackground,
    systemNavigationBarDividerColor: splashBackground,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  /// Единая точка чтения темы для uikit/feature-кода (контракт K2).
  ///
  /// Источник — shadcn-тема из `ShadcnApp` ([AppThemeTokens]); имена
  /// ролей (`.colorScheme.*`, `.textTheme.*`) сохранены, поэтому call-site'ы
  /// не менялись.
  static AppThemeTokens of(BuildContext context) => AppThemeTokens.of(context);
}
