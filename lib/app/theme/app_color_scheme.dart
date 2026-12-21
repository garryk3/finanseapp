// ignore_for_file: type=lint
// Зона дизайн-токенов: роли M3-имён поверх shadcn-темы (см. DESIGN.md §2).
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Цветовые роли приложения в именах M3-эпохи.
///
/// Нейтрали (фон, карточки, границы, текст) берутся из shadcn-схемы
/// ([shadcn.ColorScheme]): Zinc, primary = бренд-зелёный. Акцентные роли
/// (primary/secondary/tertiary/error и их контейнеры) сохраняют утверждённую
/// палитру приложения: доход — зелёный, расход — бирюзовый (не error),
/// перевод — оливковый; error — семантическая красная, отличная от
/// декоративной `destructive` в кнопках.
///
/// Зачем отдельный тип: feature/uikit-код обращается к `.colorScheme.*` на
/// [AppThemeTokens]; наличие этих имён не даёт переписать 100+ call-site'ов
/// и сохраняет контракт DESIGN.md §2 при переходе ядра на `ShadcnApp`.
class AppColorScheme {
  const AppColorScheme({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.outline,
    required this.outlineVariant,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.surfaceTint,
    required this.scrim,
    required this.shadow,
  });

  /// Собирает роли из shadcn-схемы: нейтрали — из неё, акценты — палитра
  /// приложения по яркости.
  factory AppColorScheme.fromShadcn(shadcn.ColorScheme scheme) {
    final bool light = scheme.brightness == Brightness.light;
    return AppColorScheme(
      brightness: scheme.brightness,
      primary: light ? const Color(0xFF3C6939) : const Color(0xFFA1D39A),
      onPrimary: light ? const Color(0xFFFFFFFF) : const Color(0xFF0A390F),
      primaryContainer: light
          ? const Color(0xFFBCF0B4)
          : const Color(0xFF245024),
      onPrimaryContainer: light
          ? const Color(0xFF245024)
          : const Color(0xFFBCF0B4),
      secondary: light ? const Color(0xFF52634F) : const Color(0xFFBACCB3),
      onSecondary: light ? const Color(0xFFFFFFFF) : const Color(0xFF253423),
      secondaryContainer: light
          ? const Color(0xFFD6E8CE)
          : const Color(0xFF3B4B38),
      onSecondaryContainer: light
          ? const Color(0xFF3B4B38)
          : const Color(0xFFD6E8CE),
      // Расход ≠ error: бирюзовая пара утверждена DESIGN.md §2.
      tertiary: light ? const Color(0xFF38656A) : const Color(0xFFA0CFD4),
      onTertiary: light ? const Color(0xFFFFFFFF) : const Color(0xFF00363B),
      tertiaryContainer: light
          ? const Color(0xFFBCEBF0)
          : const Color(0xFF1F4D52),
      onTertiaryContainer: light
          ? const Color(0xFF1F4D52)
          : const Color(0xFFBCEBF0),
      // Семантическая ошибка: читаемый красный, не декоративный destructive.
      error: light ? const Color(0xFFBA1A1A) : const Color(0xFFFFB4AB),
      onError: light ? const Color(0xFFFFFFFF) : const Color(0xFF690005),
      errorContainer: light ? const Color(0xFFFFDAD6) : const Color(0xFF93000A),
      onErrorContainer: light
          ? const Color(0xFF93000A)
          : const Color(0xFFFFDAD6),
      surface: scheme.background,
      onSurface: scheme.foreground,
      // Светлое значение затемнено в AppShadcnTheme._base (22.32):
      // сырой Zinc-500 не проходил 4.5:1 на surfaceContainerHighest.
      onSurfaceVariant: scheme.mutedForeground,
      surfaceContainerLowest: scheme.background,
      surfaceContainerLow: scheme.card,
      surfaceContainer: scheme.card,
      surfaceContainerHigh: scheme.popover,
      surfaceContainerHighest: scheme.muted,
      outline: scheme.input,
      outlineVariant: scheme.border,
      inverseSurface: scheme.foreground,
      onInverseSurface: scheme.background,
      surfaceTint: scheme.primary,
      scrim: const Color(0xFF000000),
      shadow: const Color(0xFF000000),
    );
  }

  final Brightness brightness;
  final Color primary, onPrimary, primaryContainer, onPrimaryContainer;
  final Color secondary, onSecondary, secondaryContainer, onSecondaryContainer;
  final Color tertiary, onTertiary, tertiaryContainer, onTertiaryContainer;
  final Color error, onError, errorContainer, onErrorContainer;
  final Color surface, onSurface, onSurfaceVariant;
  final Color surfaceContainerLowest, surfaceContainerLow, surfaceContainer;
  final Color surfaceContainerHigh, surfaceContainerHighest;
  final Color outline, outlineVariant;
  final Color inverseSurface, onInverseSurface;
  final Color surfaceTint, scrim, shadow;
}
