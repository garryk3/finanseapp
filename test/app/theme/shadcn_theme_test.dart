// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as sc;

/// Собирает dual-режимный корень (material-тема приложения + shadcn-scope)
/// и возвращает контекст внутри скоупа.
Future<BuildContext> _pumpScopedApp(
  WidgetTester tester, {
  required Brightness platformBrightness,
  bool withScope = true,
}) async {
  tester.platformDispatcher.platformBrightnessTestValue = platformBrightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

  late BuildContext scoped;
  final Widget inner = Builder(
    builder: (context) {
      scoped = context;
      return const SizedBox.shrink();
    },
  );

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: withScope ? AppShadcnThemeScope(child: inner) : inner,
    ),
  );
  await tester.pumpAndSettle();
  return scoped;
}

void main() {
  testWidgets('светлая система: shadcn-тема несёт сид-цвет primary', (
    tester,
  ) async {
    final ctx = await _pumpScopedApp(
      tester,
      platformBrightness: Brightness.light,
    );

    final sc.ThemeData shadcn = sc.Theme.of(ctx);
    expect(shadcn.colorScheme.brightness, Brightness.light);
    expect(shadcn.colorScheme.primary, AppTheme.seedColor);
    expect(shadcn.colorScheme.primaryForeground, const Color(0xFFFFFFFF));
    // Вид shadcn как есть: пресет Zinc сохранён (светлый фон белый).
    expect(shadcn.colorScheme.background, const Color(0xFFFFFFFF));
  });

  testWidgets('тёмная система: тёмная shadcn-схема, primary тот же токен', (
    tester,
  ) async {
    final ctx = await _pumpScopedApp(
      tester,
      platformBrightness: Brightness.dark,
    );

    final sc.ThemeData shadcn = sc.Theme.of(ctx);
    expect(shadcn.colorScheme.brightness, Brightness.dark);
    expect(shadcn.colorScheme.primary, AppTheme.seedColor);
  });

  testWidgets('dual-режим: material-тема и её расширение работают рядом', (
    tester,
  ) async {
    final ctx = await _pumpScopedApp(
      tester,
      platformBrightness: Brightness.light,
    );

    final ThemeData material = Theme.of(ctx);
    expect(material.brightness, Brightness.light);
    expect(material.extension<AppSemanticColors>(), isNotNull);
    expect(
      AppSemanticColors.of(ctx).income,
      material.extension<AppSemanticColors>()!.income,
    );
  });

  testWidgets('AppSemanticColors.of отдаёт instance из scope', (tester) async {
    final ctx = await _pumpScopedApp(
      tester,
      platformBrightness: Brightness.light,
    );

    final AppSemanticColors? scope = AppSemanticColorsScope.maybeOf(ctx);
    expect(scope, isNotNull);
    // Scope наполняется из material-расширения — instance совпадает,
    // лишних перестроений из-за нового объекта нет.
    expect(identical(AppSemanticColors.of(ctx), scope), isTrue);
    expect(
      identical(scope, Theme.of(ctx).extension<AppSemanticColors>()),
      isTrue,
    );
  });

  testWidgets('без scope: fallback на material-расширение', (tester) async {
    final ctx = await _pumpScopedApp(
      tester,
      platformBrightness: Brightness.light,
      withScope: false,
    );

    expect(AppSemanticColorsScope.maybeOf(ctx), isNull);
    expect(
      identical(
        AppSemanticColors.of(ctx),
        Theme.of(ctx).extension<AppSemanticColors>(),
      ),
      isTrue,
    );
  });

  testWidgets('shadcn-компонент рендерится внутри скоупа', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: AppShadcnThemeScope(
          child: sc.PrimaryButton(
            onPressed: () {},
            child: const sc.Text('shadcn'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('shadcn'), findsOneWidget);
  });
}
