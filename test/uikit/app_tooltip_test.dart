// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_color_scheme.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_tooltip.dart';
import 'package:finanseapp/uikit/app_top_app_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Наведение мыши на [target] и показ тултипа (hoverDelay = 0).
Future<TestGesture> _hover(WidgetTester tester, Finder target) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  await gesture.moveTo(tester.getCenter(target));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return gesture;
}

Widget _host({
  required Widget child,
  bool dark = false,
  void Function(AppColorScheme scheme)? onScheme,
}) {
  return shadcn.ShadcnApp(
    theme: AppShadcnTheme.light(),
    darkTheme: AppShadcnTheme.dark(),
    themeMode: dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
    localizationsDelegates: const [AppLocalizations.delegate],
    supportedLocales: const [Locale('ru')],
    home: shadcn.Scaffold(
      child: Builder(
        builder: (context) {
          onScheme?.call(AppTheme.of(context).colorScheme);
          return child;
        },
      ),
    ),
  );
}

void main() {
  group('AppTooltip (22.11)', () {
    testWidgets(
      'плашка нейтральная (inverseSurface, не primary) и компактная в тёмной теме',
      (tester) async {
        late AppColorScheme scheme;
        final target = find.byKey(const ValueKey<String>('target'));
        await tester.pumpWidget(
          _host(
            dark: true,
            onScheme: (value) => scheme = value,
            child: const Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.all(24),
                child: AppTooltip(
                  message: 'Подсказка',
                  child: SizedBox(
                    key: ValueKey<String>('target'),
                    width: 48,
                    height: 48,
                  ),
                ),
              ),
            ),
          ),
        );

        final gesture = await _hover(tester, target);

        final surface = find.ancestor(
          of: find.text('Подсказка'),
          matching: find.byType(DecoratedBox),
        );
        expect(surface, findsOneWidget);
        final decoration =
            tester.widget<DecoratedBox>(surface).decoration as BoxDecoration;
        expect(decoration.color, scheme.inverseSurface);
        expect(decoration.color, isNot(scheme.primary));
        // Компактно: текст + отступы 8/4, без раздувания дефолтом контейнера.
        expect(tester.getSize(surface).height, lessThan(40));
        await gesture.removePointer();
      },
    );

    testWidgets('по умолчанию плашка под целью и в границах экрана', (
      tester,
    ) async {
      final target = find.byKey(const ValueKey<String>('target'));
      await tester.pumpWidget(
        _host(
          child: const Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: EdgeInsets.all(24),
              child: AppTooltip(
                message: 'Подсказка',
                child: SizedBox(
                  key: ValueKey<String>('target'),
                  width: 48,
                  height: 48,
                ),
              ),
            ),
          ),
        ),
      );

      final gesture = await _hover(tester, target);

      final tooltipTop = tester.getTopLeft(find.text('Подсказка')).dy;
      final targetBottom = tester.getBottomLeft(target).dy;
      expect(tooltipTop, greaterThanOrEqualTo(targetBottom - 1));
      await gesture.removePointer();
    });

    testWidgets(
      'preferBelow=false: плашка над целью у нижнего края, в границах экрана',
      (tester) async {
        final target = find.byKey(const ValueKey<String>('target'));
        await tester.pumpWidget(
          _host(
            child: const Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: EdgeInsets.all(24),
                child: AppTooltip(
                  message: 'Добавить',
                  preferBelow: false,
                  child: SizedBox(
                    key: ValueKey<String>('target'),
                    width: 48,
                    height: 48,
                  ),
                ),
              ),
            ),
          ),
        );

        final gesture = await _hover(tester, target);

        final tooltipBottom = tester.getBottomLeft(find.text('Добавить')).dy;
        final targetTop = tester.getTopLeft(target).dy;
        expect(tooltipBottom, lessThanOrEqualTo(targetTop + 1));
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        expect(
          tester.getTopRight(find.text('Добавить')).dx,
          lessThanOrEqualTo(screen.width + 1),
        );
        await gesture.removePointer();
      },
    );

    testWidgets('visual=false: семантика есть, визуальной плашки нет', (
      tester,
    ) async {
      final target = find.byKey(const ValueKey<String>('target'));
      await tester.pumpWidget(
        _host(
          child: const Center(
            child: AppTooltip(
              message: 'Назад',
              visual: false,
              child: SizedBox(
                key: ValueKey<String>('target'),
                width: 48,
                height: 48,
              ),
            ),
          ),
        ),
      );
      expect(find.byTooltip('Назад'), findsOneWidget);

      final gesture = await _hover(tester, target);
      expect(find.text('Назад'), findsNothing);
      await gesture.removePointer();
    });
  });

  group('AppTopAppBar кнопка «назад» (22.11)', () {
    testWidgets('hover не показывает плашку, семантика «Назад» сохранена', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          child: Builder(
            builder: (context) => Center(
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  PageRouteBuilder<void>(
                    pageBuilder: (context, _, _) => const shadcn.Scaffold(
                      child: AppTopAppBar(title: 'Экран'),
                    ),
                  ),
                ),
                child: const AppText('Открыть'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();

      final back = find.byIcon(shadcn.LucideIcons.arrowLeft);
      expect(back, findsOneWidget);
      expect(find.byTooltip('Назад'), findsOneWidget);

      final handle = tester.ensureSemantics();
      final gesture = await _hover(tester, back);
      expect(find.text('Назад'), findsNothing);
      await gesture.removePointer();
      handle.dispose();
    });
  });
}
