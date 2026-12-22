// ignore_for_file: type=lint
// Зона дизайн-токенов: shadcn-тема приложения (dual-режим этапа 22).
// См. DESIGN.md, AGENTS.md «Сырые Material-виджеты».
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_text_theme.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';

/// shadcn-тема FinanseApp: пресет Zinc пакета + бренд-токен на primary.
///
/// Вид компонентов shadcn принимается как есть (решение владельца
/// 2026-12-12): радиусы и размеры — дефолты пакета. Под токены приложения
/// настраиваются цвета (`primary` = [AppTheme.seedColor], `primaryForeground`
/// — белый для контраста) и компактная типографическая шкала [AppTextTheme]
/// (этап 23.2), чтобы сырые контролы shadcn были меньше вместе с ролями.
abstract final class AppShadcnTheme {
  /// Режим shadcn-темы по выбору пользователя в настройках (22.19).
  static ThemeMode themeModeOf(AppThemePreference preference) =>
      switch (preference) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  static ThemeData light() => _base(ColorSchemes.lightZinc);

  static ThemeData dark() => _base(ColorSchemes.darkZinc);

  /// Резолвит shadcn-тему по яркости системы (как в [AppShadcnThemeScope]).
  ///
  /// Нужен для точечной обёртки shadcn-компонентов в dual-режиме, когда
  /// выше по дереву стоит только material-тема (тесты, legacy-экраны).
  static ThemeData of(BuildContext context) =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark
      ? dark()
      : light();

  static ThemeData _base(ColorScheme scheme) => ThemeData(
    colorScheme: scheme.copyWith(
      primary: () => AppTheme.seedColor,
      primaryForeground: () => const Color(0xFFFFFFFF),
      // Светлый mutedForeground пакета (Zinc-500 #71717A) на треке
      // сегментов (muted #F4F4F5) даёт 4.40:1 — ниже нормы WCAG AA
      // 4.5:1 (DESIGN.md §2, задача 22.32). Zinc-600 на той же паре —
      // 7.0:1, иерархия вторичного текста при этом сохраняется; тёмная
      // тема проходит (5.8:1) и не меняется. `AppColorScheme` читает
      // это значение как onSurfaceVariant — единый источник.
      mutedForeground: scheme.brightness == Brightness.light
          ? () => const Color(0xFF52525B)
          : null,
    ),
    // Компактная шкала этапа 23.2: сырые табы/селекты/кнопки/поля тоже
    // берут уменьшенные размеры, а не дефолт пакета.
    typography: AppTextTheme.compactTypography(const Typography.geist()),
  );
}

/// dual-режим этапа 22: ставит shadcn-тему и семантические токены в дерево,
/// не трогая material-тему [MaterialApp].
///
/// Нужен, чтобы shadcn-компоненты (задачи 22.4–22.5) читали свою тему, пока
/// material-код продолжает читать M3. Снимается в 22.6 при переходе на
/// `ShadcnApp`.
class AppShadcnThemeScope extends StatelessWidget {
  const AppShadcnThemeScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Не используется на корневом пути приложения (тему задаёт выбор
    // пользователя в настройках, 22.19); для точечных обёрток в тестах и
    // legacy-экранах — ясность системы.
    final Brightness brightness = MediaQuery.platformBrightnessOf(context);
    return Theme(
      data: brightness == Brightness.dark
          ? AppShadcnTheme.dark()
          : AppShadcnTheme.light(),
      child: AppSemanticColorsScope(
        colors: AppSemanticColors.of(context),
        child: child,
      ),
    );
  }
}

/// Точечная обёртка для shadcn-компонентов в dual-режиме (этап 22).
///
/// shadcn-виджеты читают тему через `Theme.of` и локализации через
/// `ShadcnLocalizations.of` — оба бросают assert, если выше по дереву ничего
/// нет, а тесты и legacy-экраны пампят только `MaterialApp`. Обёртка ставит
/// недостающее точечно: если скоуп/локализации уже установлены
/// ([AppShadcnThemeScope] в корне приложения), виджет проходит насквозь.
/// Снимается в 22.6 при переходе ядра на `ShadcnApp`.
class AppShadcnLocalTheme extends StatelessWidget {
  const AppShadcnLocalTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget result = child;
    final bool hasTheme =
        context.dependOnInheritedWidgetOfExactType<Theme>() != null;
    if (!hasTheme) {
      result = Theme(data: AppShadcnTheme.of(context), child: result);
    }
    if (ShadcnLocalizations.maybeOf(context) == null) {
      result = Localizations.override(
        context: context,
        delegates: const <LocalizationsDelegate<dynamic>>[
          ShadcnLocalizations.delegate,
        ],
        child: result,
      );
    }
    return result;
  }
}
