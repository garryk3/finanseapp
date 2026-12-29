import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/splash_screen.dart';
import 'package:finanseapp/app/theme/splash_theme.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_uikit/flutter_uikit.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

void main() {
  testWidgets('без доступного видео остаётся постер и семантика названия', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('ru')],
        home: const SplashScreen(assetPath: 'assets/video/missing.mp4'),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(l10n.appTitle), findsOneWidget);
    final background = tester.widget<ColoredBox>(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == AppSplashTheme.background,
      ),
    );
    expect(background.color, AppSplashTheme.background);
    final poster = tester.widget<DecoratedBox>(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).image?.image is AssetImage,
      ),
    );
    final image = (poster.decoration as BoxDecoration).image!;
    expect(
      (image.image as AssetImage).assetName,
      'assets/video/finsplash_poster.png',
    );
    semantics.dispose();
  });
}
