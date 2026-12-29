import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' show ThemeMode;

/// Маппинг пользовательской настройки темы FinanseApp в [ThemeMode] shadcn.
ThemeMode appThemeModeOf(AppThemePreference preference) => switch (preference) {
  AppThemePreference.system => ThemeMode.system,
  AppThemePreference.light => ThemeMode.light,
  AppThemePreference.dark => ThemeMode.dark,
};
