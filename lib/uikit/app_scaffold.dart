// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые виджеты каркаса
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_breadcrumbs.dart';
import 'package:finanseapp/uikit/app_top_app_bar.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Базовый каркас экрана: shadcn `Scaffold` + `SafeArea`.
///
/// Передаётся либо [title] (соберётся [AppTopAppBar]), либо готовый [appBar].
/// [bottomNavigationBar] идёт в `footers`, [floatingActionButton] —
/// композицией поверх тела справа внизу (у shadcn FAB нет; отступ 16).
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

  @override
  Widget build(BuildContext context) {
    final header =
        appBar ??
        (title == null
            ? null
            : AppTopAppBar(title: title!, breadcrumbs: breadcrumbs));
    Widget content = SafeArea(child: body);
    final fab = floatingActionButton;
    if (fab != null) {
      content = Stack(
        children: <Widget>[
          content,
          Positioned(right: AppSpacing.md, bottom: AppSpacing.md, child: fab),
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
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
          child: content,
        ),
      ),
    );
  }
}
