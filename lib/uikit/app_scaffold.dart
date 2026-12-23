// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые виджеты каркаса
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_navigation_bar.dart';
import 'package:finanseapp/uikit/app_breadcrumbs.dart';
import 'package:finanseapp/uikit/app_top_app_bar.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Базовый каркас экрана: shadcn `Scaffold` + `SafeArea`.
///
/// Передаётся либо [title] (соберётся [AppTopAppBar]), либо готовый [appBar].
/// [bottomNavigationBar] идёт в `footers` с `floatingFooter: true`
/// (24.1): для [AppNavigationBar] контент уходит под полупрозрачный бар,
/// FAB поднимается над ним, а `AppListView` автоматически добавляет
/// `bottomNavigationBarInsetOf` к нижнему padding — последние поля/кнопки
/// форм и списков не перекрываются баром (24.1.1). `SingleChildScrollView`
/// добавляет inset явно (Главная). [floatingActionButton] — композиция
/// поверх тела справа внизу (у shadcn FAB нет; отступ 16, при баре — выше
/// его высоты).
/// `drawer` сохранён в сигнатуре для совместимости call-site'ов, но shadcn
/// `Scaffold` слота drawer не имеет — usages в приложении отсутствуют.
///
/// Экраны: все экраны приложения — корневой каркас каждого route.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.title,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.drawer,
    this.resizeToAvoidBottomInset,
    this.breadcrumbs,
  }) : assert(
         drawer == null,
         'AppScaffold: drawer не поддержан shadcn-каркасом (usages нет)',
       );

  final Widget body;
  final String? title;
  final Widget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final bool? resizeToAvoidBottomInset;

  /// Хлебные крошки в дефолтной шапке (22.14); при готовом [appBar]
  /// передаются напрямую в [AppTopAppBar].
  final List<AppBreadcrumbItem>? breadcrumbs;

  /// Высота плавающего нижнего бара в координатах контента (без учёта
  /// SafeArea/FAB): список/скролл добавляет её к своему нижнему padding,
  /// чтобы последняя строка оставалась над баром (24.1). 0 — бара нет.
  static double bottomNavigationBarInsetOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_AppBottomBarInset>()
          ?.height ??
      0;

  @override
  Widget build(BuildContext context) {
    final header =
        appBar ??
        (title == null
            ? null
            : AppTopAppBar(title: title!, breadcrumbs: breadcrumbs));
    final hasBottomNav = bottomNavigationBar != null;
    // Плавающий прозрачный бар навигации: контент идёт под ним.
    final floatingNav = bottomNavigationBar is AppNavigationBar;
    final media = MediaQuery.of(context);
    final safeBottom = media.padding.bottom;
    final navBarHeight = floatingNav
        ? AppNavigationBar.height +
              (safeBottom > AppNavigationBar.bottomMargin
                  ? safeBottom
                  : AppNavigationBar.bottomMargin)
        : 0.0;
    Widget bodyContent = body;
    if (floatingNav) {
      bodyContent = _AppBottomBarInset(
        height: navBarHeight,
        child: _BodyMediaQuery(child: body),
      );
    }
    // При плавающем баре контент не резервирует место под ним: сквозь
    // бар виден прокручиваемый контент, а списки компенсируют низ сами
    // (bottomNavigationBarInsetOf). Остальные футеры (onboarding) не
    // меняют поведение — SafeArea сам сдвигает тело над ними.
    Widget content = SafeArea(bottom: !floatingNav, child: bodyContent);
    final fab = floatingActionButton;
    final barInset = bottomNavigationBarInsetOf(context);
    if (fab != null) {
      content = Stack(
        children: <Widget>[
          content,
          Positioned(
            right: AppSpacing.md,
            bottom: AppSpacing.md + barInset,
            child: fab,
          ),
        ],
      );
    }
    // shadcn-`Scaffold` не ставит `DefaultTextStyle` (его ставит только
    // `ShadcnLayer` в `ShadcnApp`): без него тексты без явного стиля в
    // точечных тестах под `MaterialApp` падают во framework-fallback.
    // Явный merge роли bodyMedium даёт тот же ambient, что был под
    // material-каркасом, и не зависит от точки монтирования экрана.
    return AppShadcnLocalTheme(
      child: DefaultTextStyle.merge(
        style: AppTheme.of(context).textTheme.bodyMedium,
        child: Scaffold(
          headers: <Widget>[?header],
          footers: <Widget>[?bottomNavigationBar],
          floatingFooter: hasBottomNav,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
          child: content,
        ),
      ),
    );
  }
}

/// Передаёт контент экранов под плавающим баром: убирает добавленный
/// `Scaffold(floatingFooter)` нижний отступ, чтобы SafeArea внутренних
/// экранов не поднимала тело над баром; реальный SafeArea учтён внешним
/// `SafeArea` страницы (24.1).
class _BodyMediaQuery extends StatelessWidget {
  const _BodyMediaQuery({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.removePadding(
    context: context,
    removeBottom: true,
    child: child,
  );
}

/// Высота плавающего нижнего бара для FAB и нижних отступов списков (24.1).
class _AppBottomBarInset extends InheritedWidget {
  const _AppBottomBarInset({required this.height, required super.child});

  final double height;

  @override
  bool updateShouldNotify(_AppBottomBarInset oldWidget) =>
      height != oldWidget.height;
}
