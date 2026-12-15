// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые виджеты каркаса
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_breadcrumbs.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Top app bar экрана на shadcn `AppBar`. [large] — развёрнутый заголовок
/// (headline) для ключевых summary-экранов.
///
/// Если [leading] не задан и маршрут можно закрыть, автоматически ставится
/// кнопка «назад» (стрелка влево; подсказка — только семантическая:
/// визуальная hover-плашка закрывала саму стрелку, 22.11) — как раньше
/// добавлял material `AppBar`.
///
/// [breadcrumbs] (22.14) — хлебные крошки над заголовком (shadcn
/// `AppBar.header`) для внутренних экранов.
///
/// Экраны: все экраны с заголовком; `large` — Dashboard (net worth в шапке),
/// Аналитика.
class AppTopAppBar extends StatelessWidget {
  const AppTopAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const <Widget>[],
    this.large = false,
    this.breadcrumbs,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final bool large;

  /// Хлебные крошки над заголовком; null — не показываются.
  final List<AppBreadcrumbItem>? breadcrumbs;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTheme.of(context);
    // `maybeOf`, а не `of`: шапка может строиться выше Navigator — например,
    // лок-скрин в `builder` у `ShadcnApp` (ApplockScreen). Без Navigator
    // кнопки «назад» нет, но и падать нельзя.
    final navigator = Navigator.maybeOf(context);
    final Widget? resolvedLeading =
        leading ??
        (navigator != null && navigator.canPop()
            ? AppIconButton(
                icon: LucideIcons.arrowLeft,
                // Fallback — только для дерева без делегата локализации
                // (точечные тесты без AppLocalizations); в приложении
                // делегат всегда установлен в ShadcnApp.
                tooltip:
                    Localizations.of<AppLocalizations>(
                      context,
                      AppLocalizations,
                    )?.commonBack ??
                    'Назад',
                // Действие очевидно: плашка на hover не нужна (22.11),
                // семантика «Назад» для TalkBack сохраняется.
                showVisualTooltip: false,
                onPressed: () => navigator.maybePop(),
              )
            : null);
    final bar = large
        ? AppBar(
            leading: resolvedLeading == null
                ? const <Widget>[]
                : <Widget>[resolvedLeading],
            trailing: actions,
            height: 128,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.only(right: 16, bottom: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (breadcrumbs != null &&
                        breadcrumbs!.isNotEmpty) ...<Widget>[
                      AppBreadcrumbs(items: breadcrumbs!),
                      const SizedBox(height: 4),
                    ],
                    AppText(
                      title,
                      style: tokens.textTheme.headlineSmall.copyWith(
                        color: tokens.colorScheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                    ),
                  ],
                ),
              ),
            ),
          )
        : AppBar(
            leading: resolvedLeading == null
                ? const <Widget>[]
                : <Widget>[resolvedLeading],
            trailing: actions,
            alignment: Alignment.centerLeft,
            header: breadcrumbs == null || breadcrumbs!.isEmpty
                ? null
                : AppBreadcrumbs(items: breadcrumbs!),
            title: AppText(
              title,
              style: tokens.textTheme.titleLarge,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          );
    // Под material-`MaterialApp` в тестах shadcn-темы может не быть —
    // локальная обёртка ставит её точечно; под `ShadcnApp` проходит насквозь.
    return AppShadcnLocalTheme(child: bar);
  }
}
