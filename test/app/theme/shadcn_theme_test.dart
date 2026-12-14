// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/app/theme/app_theme_tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as sc;

/// Монтирует приложение на `ShadcnApp` в системном режиме темы и
/// возвращает контекст внутри дерева приложения.
Future<BuildContext> _pumpApp(
  WidgetTester tester, {
  required Brightness platformBrightness,
}) async {
  tester.platformDispatcher.platformBrightnessTestValue = platformBrightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

  late BuildContext captured;
  await tester.pumpWidget(
    sc.ShadcnApp(
      theme: AppShadcnTheme.light(),
      darkTheme: AppShadcnTheme.dark(),
      themeMode: sc.ThemeMode.system,
      home: Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return captured;
}

void main() {
  testWidgets('светлая система: shadcn-тема несёт сид-цвет primary', (
    tester,
  ) async {
    final ctx = await _pumpApp(tester, platformBrightness: Brightness.light);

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
    final ctx = await _pumpApp(tester, platformBrightness: Brightness.dark);

    final sc.ThemeData shadcn = sc.Theme.of(ctx);
    expect(shadcn.colorScheme.brightness, Brightness.dark);
    expect(shadcn.colorScheme.primary, AppTheme.seedColor);
  });

  testWidgets('семантика строится из токенов темы без scope', (tester) async {
    final ctx = await _pumpApp(tester, platformBrightness: Brightness.light);

    expect(AppSemanticColorsScope.maybeOf(ctx), isNull);
    final tokens = AppThemeTokens.of(ctx);
    expect(tokens.colorScheme.brightness, Brightness.light);
    expect(AppSemanticColors.of(ctx).income, tokens.colorScheme.primary);
    expect(AppSemanticColors.of(ctx).expense, tokens.colorScheme.tertiary);
  });

  testWidgets('shadcn-компонент рендерится в корне ShadcnApp', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(
      sc.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: sc.ThemeMode.system,
        home: sc.PrimaryButton(
          onPressed: () {},
          child: const sc.Text('shadcn'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('shadcn'), findsOneWidget);
  });
}
