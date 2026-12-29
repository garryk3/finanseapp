// ignore_for_file: type=lint
// Зона дизайн-токенов FinanseApp: цвета видеозаставки приложения.
import 'package:flutter/services.dart';

/// Токены видео-заставки FinanseApp.
abstract final class AppSplashTheme {
  /// Фон видео-заставки: тёмно-зелёный, совпадает с фоном `finsplash.mp4`.
  static const Color background = Color(0xFF06110E);

  /// Прозрачный вариант фона заставки для градиентных «шторок» по краям.
  static const Color backgroundTransparent = Color(0x0006110E);

  /// Текст/индикатор на тёмном фоне заставки (не зависит от темы).
  static const Color foreground = Color(0xFFFFFFFF);

  /// Системные бары на время заставки: тёмно-зелёные со светлыми иконками.
  static const SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
    statusBarColor: background,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: background,
    systemNavigationBarDividerColor: background,
    systemNavigationBarIconBrightness: Brightness.light,
  );
}
