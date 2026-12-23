// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые виджеты каркаса
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_breadcrumbs.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_navigation_back_scope.dart';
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
    final shellBack = AppNavigationBackScope.maybeOf(context)?.onBack;
    final VoidCallback? backAction = pageCanPop
        ? () => navigator?.maybePop()
        : (route == null || route.isFirst)
        ? shellBack
        : null;
    final Widget? resolvedLeading =
        leading ??
        (backAction != null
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
                onPressed: backAction,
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
      // Заголовок страницы — headlineSmall (DESIGN.md §3): выше заголовков
      // секций (titleMedium/titleLarge на Главной, 24.15/24.17).
      style: tokens.textTheme.headlineSmall.copyWith(
        color: tokens.colorScheme.onSurface,
      ),
      // Не рвём короткий/длинный заголовок посреди слова на узких экранах
      // при шрифте 1.3: одна строка с многоточием (23.10/design review).
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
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
///
/// Ширины leading/actions измеряются фактически (`CustomMultiChildLayout`),
/// поэтому заголовок не наезжает на широкие действия (design/task review).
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
    return SizedBox(
      height: AppSpacing.minTouchTarget,
      child: CustomMultiChildLayout(
        delegate: _CenteredTitleBarDelegate(),
        children: <Widget>[
          if (leading != null)
            LayoutId(id: _TitleBarSlot.leading, child: leading!),
          LayoutId(id: _TitleBarSlot.title, child: title),
          if (actions.isNotEmpty)
            LayoutId(
              id: _TitleBarSlot.actions,
              child: Row(mainAxisSize: MainAxisSize.min, children: actions),
            ),
        ],
      ),
    );
  }
}

enum _TitleBarSlot { leading, title, actions }

class _CenteredTitleBarDelegate extends MultiChildLayoutDelegate {
  _CenteredTitleBarDelegate();

  @override
  void performLayout(Size size) {
    final leadingSize = hasChild(_TitleBarSlot.leading)
        ? layoutChild(
            _TitleBarSlot.leading,
            BoxConstraints(maxHeight: size.height),
          )
        : Size.zero;
    final actionsSize = hasChild(_TitleBarSlot.actions)
        ? layoutChild(
            _TitleBarSlot.actions,
            BoxConstraints(maxHeight: size.height),
          )
        : Size.zero;
    final side = leadingSize.width > actionsSize.width
        ? leadingSize.width
        : actionsSize.width;
    final reserve = side > 0 ? side + AppSpacing.sm : 0.0;
    final titleMaxWidth = (size.width - reserve * 2).clamp(0.0, size.width);
    final titleSize = layoutChild(
      _TitleBarSlot.title,
      BoxConstraints(maxWidth: titleMaxWidth, maxHeight: size.height),
    );
    positionChild(
      _TitleBarSlot.title,
      Offset(
        (size.width - titleSize.width) / 2,
        (size.height - titleSize.height) / 2,
      ),
    );
    if (hasChild(_TitleBarSlot.leading)) {
      positionChild(
        _TitleBarSlot.leading,
        Offset(0, (size.height - leadingSize.height) / 2),
      );
    }
    if (hasChild(_TitleBarSlot.actions)) {
      positionChild(
        _TitleBarSlot.actions,
        Offset(
          size.width - actionsSize.width,
          (size.height - actionsSize.height) / 2,
        ),
      );
    }
  }

  @override
  Size getSize(BoxConstraints constraints) => constraints.constrain(
    Size(constraints.maxWidth, AppSpacing.minTouchTarget),
  );

  @override
  bool shouldRelayout(_CenteredTitleBarDelegate oldDelegate) => false;
}
