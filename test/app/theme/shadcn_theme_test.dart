// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_text_theme.dart';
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

  group('компактная типографическая шкала (23.2)', () {
    test('shadcn-тема отдаёт уменьшенные размеры сырым контролам', () {
      for (final theme in [AppShadcnTheme.light(), AppShadcnTheme.dark()]) {
        final t = theme.typography;
        expect(t.xSmall.fontSize, 11);
        expect(t.small.fontSize, 13);
        expect(t.base.fontSize, 14);
        expect(t.xLarge.fontSize, 17);
        expect(t.x2Large.fontSize, 20);
        expect(t.x3Large.fontSize, 24);
        expect(t.x5Large.fontSize, 36);
        // Высоты строк заданы явно, чтобы строки не разъезжались.
        for (final style in [t.xSmall, t.small, t.base, t.xLarge, t.x2Large]) {
          expect(style.height, isNotNull);
        }
      }
    });

    test('роли AppTextTheme: размеры и высоты строк', () {
      for (final theme in [AppShadcnTheme.light(), AppShadcnTheme.dark()]) {
        final tokens = AppThemeTokens.fromShadcn(theme);
        final t = tokens.textTheme;
        expect(t.displayLarge.fontSize, 36);
        expect(t.displayMedium.fontSize, 30);
        expect(t.displaySmall.fontSize, 24);
        expect(t.headlineLarge.fontSize, 24);
        expect(t.headlineMedium.fontSize, 20);
        expect(t.headlineSmall.fontSize, 20);
        expect(t.titleLarge.fontSize, 17);
        expect(t.titleMedium.fontSize, 14);
        expect(t.titleSmall.fontSize, 13);
        expect(t.bodyLarge.fontSize, 14);
        expect(t.bodyMedium.fontSize, 13);
        expect(t.bodySmall.fontSize, 11);
        expect(t.labelLarge.fontSize, 13);
        expect(t.labelMedium.fontSize, 11);
        expect(t.labelSmall.fontSize, 11);
        expect(t.headlineSmall.height, AppTextTheme.headlineHeight);
        expect(t.titleLarge.height, AppTextTheme.titleHeight);
        expect(t.bodyMedium.height, AppTextTheme.bodyHeight);
        expect(t.labelSmall.height, AppTextTheme.labelHeight);
        // Минимальный размер текста — 11sp.
        for (final style in [
          t.displayLarge,
          t.displayMedium,
          t.displaySmall,
          t.headlineLarge,
          t.headlineMedium,
          t.headlineSmall,
          t.titleLarge,
          t.titleMedium,
          t.titleSmall,
          t.bodyLarge,
          t.bodyMedium,
          t.bodySmall,
          t.labelLarge,
          t.labelMedium,
          t.labelSmall,
        ]) {
          expect(style.fontSize, greaterThanOrEqualTo(11));
        }
      }
    });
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
