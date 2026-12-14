// ignore_for_file: type=lint
// Зона дизайн-токенов: единая точка чтения темы (см. AGENTS.md, K2).
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:finanseapp/app/theme/app_color_scheme.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_text_theme.dart';

/// Тема приложения для uikit/feature-кода: цветовые роли и текстовые роли.
///
/// До 22.6 код читал material `ThemeData`; теперь роли те же, но источник —
/// shadcn-тема (`ShadcnApp`). Точка входа одна — `AppTheme.of(context)`,
/// поэтому замена схемы не требует правок на 100+ call-site'ах.
class AppThemeTokens {
  const AppThemeTokens({required this.colorScheme, required this.textTheme});

  factory AppThemeTokens.fromShadcn(shadcn.ThemeData data) => AppThemeTokens(
    colorScheme: AppColorScheme.fromShadcn(data.colorScheme),
    textTheme: AppTextTheme.fromShadcn(data.typography),
  );

  final AppColorScheme colorScheme;
  final AppTextTheme textTheme;

  /// Резолвит shadcn-тему из дерева; вне `ShadcnApp`/скоупа (unit-тесты
  /// отдельных виджетов) — тема по яркости системы, без assert.
  static AppThemeTokens of(BuildContext context) {
    final shadcn.ThemeData? scoped = context
        .dependOnInheritedWidgetOfExactType<shadcn.Theme>()
        ?.data;
    return AppThemeTokens.fromShadcn(scoped ?? AppShadcnTheme.of(context));
  }
}
