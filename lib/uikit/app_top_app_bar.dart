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
    // Заголовок центрируется относительно полной ширины шапки при любом
    // составе: root/pushed, со стрелкой «назад», с 0/1/2 actions и large
    // (23.10). Боковой резерв симметричен и равен максимальной из ширин
    // leading/actions + gap, поэтому заголовок не заезжает под них и не
    // смещается при появлении стрелки или действий.
    final titleRow = _CenteredTitleBar(
      leading: resolvedLeading,
      actions: actions,
      title: titleText,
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
                // Только нижний отступ: горизонтальные поля AppBar уже
                // симметричны, поэтому центр заголовка совпадает с центром
                // экрана и в large-варианте (23.10).
                padding: const EdgeInsets.only(bottom: 20),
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

/// Строка шапки: заголовок по центру полной ширины, leading слева,
/// actions справа (23.10).
class _CenteredTitleBar extends StatelessWidget {
  const _CenteredTitleBar({
    required this.leading,
    required this.actions,
    required this.title,
  });

  final Widget? leading;
  final List<Widget> actions;
  final Widget title;

  @override
  Widget build(BuildContext context) {
    final leadingSlot = leading == null ? 0.0 : AppSpacing.minTouchTarget;
    final actionsSlot = actions.length * AppSpacing.minTouchTarget;
    final side = leadingSlot > actionsSlot ? leadingSlot : actionsSlot;
    final reserve = side > 0 ? side + AppSpacing.sm : 0.0;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: reserve),
            child: Center(child: title),
          ),
          if (leading != null)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                child: leading!,
              ),
            ),
          if (actions.isNotEmpty)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: Align(
                alignment: Alignment.centerRight,
                widthFactor: 1,
                child: Row(mainAxisSize: MainAxisSize.min, children: actions),
              ),
            ),
        ],
      ),
    );
  }
}
