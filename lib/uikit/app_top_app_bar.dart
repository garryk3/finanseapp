// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые виджеты каркаса
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_breadcrumbs.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Top app bar экрана на shadcn `AppBar`. [large] — развёрнутый заголовок
/// (headline) для ключевых summary-экранов.
///
/// Если [leading] не задан и страница запушена поверх другой (не корень
/// ветки), автоматически ставится кнопка «назад» (стрелка влево;
/// подсказка — только семантическая: визуальная hover-плашка закрывала
/// саму стрелку, 22.11) — как раньше добавлял material `AppBar`.
///
/// [breadcrumbs] (22.14) — хлебные крошки над заголовком для
/// внутренних экранов; стрелка «назад» — в строке заголовка (22.42).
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
    // Стрелку определяет собственный маршрут страницы, а не
    // `Navigator.canPop()` целиком: попап/диалог — маршрут на том же
    // Navigator, и canPop() под ним становился true — стрелка ошибочно
    // появлялась в шапке корневой страницы и сдвигала заголовок (22.44).
    // Корень ветки (`isFirst`, табы снизу) стрелки не имеет даже под
    // попапом; без маршрута (лок-скрин выше Navigator) — прежний fallback.
    final route = ModalRoute.of(context);
    final bool pageCanPop = route != null
        ? !route.isFirst
        : (navigator?.canPop() ?? false);
    final Widget? resolvedLeading =
        leading ??
        (pageCanPop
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
                onPressed: () => navigator?.maybePop(),
              )
            : null);
    // Раскладка (22.42): хлебные крошки — верхней строкой, ниже —
    // стрелка «назад» и заголовок на одном уровне (actions справа в
    // строке заголовка). Слоты leading/header shadcn центрировали
    // стрелку по всей высоте шапки — на уровне крошек.
    final hasBreadcrumbs = breadcrumbs != null && breadcrumbs!.isNotEmpty;
    final titleText = AppText(
      title,
      // Заголовок по центру доступной строки шапки (22.58).
      textAlign: TextAlign.center,
      style: large
          ? tokens.textTheme.headlineSmall.copyWith(
              color: tokens.colorScheme.onSurface,
            )
          : tokens.textTheme.titleLarge,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      softWrap: true,
    );
    // Корневой (таб) экран без стрелки: равные слоты слева и справа —
    // заголовок точно по центру экрана даже при действиях справа
    // (Главная с иконкой глаза, 22.66). Пуш-страницы со стрелкой —
    // прежняя раскладка 22.58 (центр между leading и actions).
    final titleRow = resolvedLeading == null && !large
        ? Row(
            children: <Widget>[
              const Expanded(child: SizedBox.shrink()),
              Expanded(child: titleText),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions,
                ),
              ),
            ],
          )
        : Row(
            children: <Widget>[
              if (resolvedLeading != null) ...<Widget>[
                resolvedLeading,
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(child: titleText),
              ...actions,
            ],
          );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (hasBreadcrumbs) ...<Widget>[
          AppBreadcrumbs(items: breadcrumbs!),
          const SizedBox(height: 4),
        ],
        titleRow,
      ],
    );
    final bar = large
        ? AppBar(
            height: 128,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.only(right: 16, bottom: 20),
                child: content,
              ),
            ),
          )
        : AppBar(alignment: Alignment.centerLeft, child: content);
    // Под material-`MaterialApp` в тестах shadcn-темы может не быть —
    // локальная обёртка ставит её точечно; под `ShadcnApp` проходит насквозь.
    return AppShadcnLocalTheme(child: bar);
  }
}
