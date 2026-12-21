// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:finanseapp/app/theme/app_color_scheme.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_theme_tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Контраст WCAG: (L1 + 0.05) / (L2 + 0.05) по относительной яркости.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void _expectPairs(String label, AppColorScheme s) {
  // Пары «текст на фоне», реально встречающиеся в UI (DESIGN.md §2/§8):
  // основной и вторичный текст на поверхности/карточке/треке сегментов,
  // текст на акцентных ролях и их контейнерах, инверсная пара тоста,
  // акцентные суммы/ссылки на поверхности.
  final pairs = <(String, Color, Color)>[
    ('onSurface/surface', s.onSurface, s.surface),
    ('onSurface/surfaceContainer', s.onSurface, s.surfaceContainer),
    ('onSurfaceVariant/surface', s.onSurfaceVariant, s.surface),
    (
      'onSurfaceVariant/surfaceContainer',
      s.onSurfaceVariant,
      s.surfaceContainer,
    ),
    // Невыбранный сегмент AppSegmentedControl — трек группы (22.32).
    (
      'onSurfaceVariant/surfaceContainerHighest',
      s.onSurfaceVariant,
      s.surfaceContainerHighest,
    ),
    (
      'onSurface/surfaceContainerHighest',
      s.onSurface,
      s.surfaceContainerHighest,
    ),
    ('onPrimary/primary', s.onPrimary, s.primary),
    ('onSecondary/secondary', s.onSecondary, s.secondary),
    ('onTertiary/tertiary', s.onTertiary, s.tertiary),
    ('onError/error', s.onError, s.error),
    (
      'onPrimaryContainer/primaryContainer',
      s.onPrimaryContainer,
      s.primaryContainer,
    ),
    (
      'onSecondaryContainer/secondaryContainer',
      s.onSecondaryContainer,
      s.secondaryContainer,
    ),
    (
      'onTertiaryContainer/tertiaryContainer',
      s.onTertiaryContainer,
      s.tertiaryContainer,
    ),
    ('onErrorContainer/errorContainer', s.onErrorContainer, s.errorContainer),
    ('onInverseSurface/inverseSurface', s.onInverseSurface, s.inverseSurface),
    ('primary/surface', s.primary, s.surface),
    ('secondary/surface', s.secondary, s.surface),
    ('tertiary/surface', s.tertiary, s.surface),
    ('error/surface', s.error, s.surface),
  ];
  for (final (name, fg, bg) in pairs) {
    final ratio = _contrast(fg, bg);
    expect(
      ratio,
      greaterThanOrEqualTo(4.5),
      reason: '$label: пара $name — ${ratio.toStringAsFixed(2)}:1 < 4.5:1',
    );
  }
}

void main() {
  group('контраст ролей темы ≥4.5:1 (WCAG AA, 22.32)', () {
    test('светлая тема: все пары текст/фон проходят', () {
      final tokens = AppThemeTokens.fromShadcn(AppShadcnTheme.light());
      _expectPairs('light', tokens.colorScheme);
    });

    test('тёмная тема: все пары текст/фон проходят', () {
      final tokens = AppThemeTokens.fromShadcn(AppShadcnTheme.dark());
      _expectPairs('dark', tokens.colorScheme);
    });

    test('shadcn-слой: mutedForeground на muted проходит в обеих темах', () {
      // Регрессия 22.32: откат затемнения в _base снова даст 4.40:1.
      final light = AppShadcnTheme.light().colorScheme;
      expect(
        _contrast(light.mutedForeground, light.muted),
        greaterThanOrEqualTo(4.5),
      );
      final dark = AppShadcnTheme.dark().colorScheme;
      expect(
        _contrast(dark.mutedForeground, dark.muted),
        greaterThanOrEqualTo(4.5),
      );
    });
  });
}
