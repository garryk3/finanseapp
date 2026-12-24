// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'dart:math' as math;

import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';

/// Пункт popup-меню со значением, подписью и опциональной иконкой.
class AppPopupMenuItem<T> {
  const AppPopupMenuItem({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Overflow-меню для редких действий тайла (edit/archive/delete).
/// Не содержит destructive default без подтверждения (patterns.md §4).
///
/// Меню — `MenuGroup`/`MenuPopup` из shadcn (hover, клавиатура, Escape) внутри
/// собственного `PopupRoute`: системный BACK и тап по скриму закрывают меню,
/// `Navigator` не подменяется, как в shadcn-оверлеях.
///
/// Экраны: trailing-действия списков — Операции, Активы, Цели, Валюты,
/// Категории, Аудит, детали операций.
class AppPopupMenu<T> extends StatefulWidget {
  const AppPopupMenu({
    super.key,
    required this.items,
    required this.onSelected,
    required this.tooltip,
    this.icon = LucideIcons.ellipsisVertical,
    this.enabled = true,
  });

  final List<AppPopupMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final String tooltip;
  final IconData icon;
  final bool enabled;

  @override
  State<AppPopupMenu<T>> createState() => _AppPopupMenuState<T>();
}

class _AppPopupMenuState<T> extends State<AppPopupMenu<T>> {
  final GlobalKey _anchorKey = GlobalKey();

  Future<void> _open() async {
    if (widget.items.isEmpty) return;
    final _MenuSelection<T>? selection =
        await showAppAnchoredPopup<_MenuSelection<T>>(
          context: context,
          anchorKey: _anchorKey,
          builder: (routeContext) => _AppMenuPanel<T>(
            items: widget.items,
            onSelected: (value) =>
                Navigator.of(routeContext).pop(_MenuSelection<T>(value)),
            onDismissed: () => Navigator.of(routeContext).maybePop(),
          ),
        );
    if (!mounted || selection == null) return;
    widget.onSelected(selection.value);
  }

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      key: _anchorKey,
      icon: widget.icon,
      tooltip: widget.tooltip,
      onPressed: widget.enabled ? _open : null,
    );
  }
}

/// Показывает попап у якоря [anchorKey] (22.13): тот же маршрут и layout,
/// что у [AppPopupMenu] — под якорем, при нехватке места над ним, с отступом
/// от краёв экрана; закрывается тапом мимо, BACK и Escape. Возвращает
/// результат `Navigator.pop` панели (null — закрыли без выбора).
///
/// Экраны: FAB-меню «Активы» (выбор типа создаваемого актива),
/// мультиселекты (`AppMultiSelect`).
Future<T?> showAppAnchoredPopup<T>({
  required BuildContext context,
  required GlobalKey anchorKey,
  required WidgetBuilder builder,
}) async {
  final RenderBox? anchor =
      anchorKey.currentContext?.findRenderObject() as RenderBox?;
  final RenderBox? overlay =
      Overlay.of(context).context.findRenderObject() as RenderBox?;
  if (anchor == null ||
      overlay == null ||
      !anchor.hasSize ||
      !overlay.hasSize) {
    return null;
  }
  final Rect anchorRect =
      anchor.localToGlobal(Offset.zero, ancestor: overlay) & anchor.size;
  final String? barrierLabel = Localizations.of<AppLocalizations>(
    context,
    AppLocalizations,
  )?.commonDismiss;
  // Попап — оверлей поверх экрана: не даём ему уйти под плавающий
  // AppNavigationBar/FAB, SafeArea и клавиатуру (26.9).
  final media = MediaQuery.of(context);
  final scaffoldInset = AppScaffold.bottomContentInsetOf(context);
  final bottomInset =
      math.max(scaffoldInset, media.padding.bottom) + media.viewInsets.bottom;
  return Navigator.of(context).push<T>(
    _AppMenuRoute<T>(
      anchor: anchorRect,
      barrierLabel: barrierLabel,
      topInset: media.padding.top,
      bottomInset: bottomInset,
      builder: builder,
    ),
  );
}

/// Показывает popup-меню [items] у якоря [anchorKey] и возвращает выбор
/// (null — закрыли без выбора). Для FAB-меню и других не-listtile якорей;
/// у trailing-действий тайлов предпочтителен [AppPopupMenu].
Future<T?> showAppPopupMenuFrom<T>({
  required BuildContext context,
  required GlobalKey anchorKey,
  required List<AppPopupMenuItem<T>> items,
}) async {
  if (items.isEmpty) return null;
  final selection = await showAppAnchoredPopup<_MenuSelection<T>>(
    context: context,
    anchorKey: anchorKey,
    builder: (routeContext) => _AppMenuPanel<T>(
      items: items,
      onSelected: (value) =>
          Navigator.of(routeContext).pop(_MenuSelection<T>(value)),
      onDismissed: () => Navigator.of(routeContext).maybePop(),
    ),
  );
  return selection?.value;
}

/// Выбор пункта: обёртка нужна, чтобы пункт с `null`-значением отличался от
/// закрытия меню без выбора.
class _MenuSelection<T> {
  const _MenuSelection(this.value);

  final T value;
}

class _AppMenuPanel<T> extends StatelessWidget {
  const _AppMenuPanel({
    required this.items,
    required this.onSelected,
    required this.onDismissed,
  });

  final List<AppPopupMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    return AppShadcnLocalTheme(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 192),
        child: MenuGroup(
          direction: Axis.vertical,
          onDismissed: onDismissed,
          subMenuOffset: const Offset(AppSpacing.sm, -AppSpacing.xs),
          children: <MenuItem>[
            for (final item in items)
              MenuButton(
                // Закрываем маршрут сами — callback вызывается уже после
                // закрытия меню (иначе его диалог закрылся бы вместе с меню).
                autoClose: false,
                leading: item.icon == null ? null : Icon(item.icon),
                onPressed: (_) => onSelected(item.value),
                child: Text(item.label),
              ),
          ],
          builder: (context, children) => MenuPopup(children: children),
        ),
      ),
    );
  }
}

class _AppMenuRoute<T> extends PopupRoute<T> {
  _AppMenuRoute({
    required this.anchor,
    required this.builder,
    required String? barrierLabel,
    required this.topInset,
    required this.bottomInset,
  }) : _barrierLabel = barrierLabel;

  final Rect anchor;
  final WidgetBuilder builder;
  final String? _barrierLabel;
  final double topInset;
  final double bottomInset;

  @override
  bool get barrierDismissible => true;

  /// Без затемнения: меню закрывается тапом мимо, но не окрашивает экран.
  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => _barrierLabel;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 120);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return CustomSingleChildLayout(
      delegate: _AppMenuLayout(
        anchor: anchor,
        textDirection: Directionality.of(context),
        topInset: topInset,
        bottomInset: bottomInset,
      ),
      child: Builder(builder: builder),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
      child: child,
    );
  }
}

/// Позиционирует меню у кнопки: под ней, при нехватке места — над ней,
/// с отступом от краёв экрана.
class _AppMenuLayout extends SingleChildLayoutDelegate {
  const _AppMenuLayout({
    required this.anchor,
    required this.textDirection,
    required this.topInset,
    required this.bottomInset,
  });

  static const double _margin = AppSpacing.xs;
  static const double _gap = AppSpacing.xxs;

  final Rect anchor;
  final TextDirection textDirection;
  final double topInset;
  final double bottomInset;

  double get _topLimit => topInset + _margin;
  double get _bottomLimit => bottomInset + _margin;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(
      maxWidth: math.max(0, constraints.maxWidth - _margin * 2),
      maxHeight: math.max(0, constraints.maxHeight - _topLimit - _bottomLimit),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final double preferredLeft = textDirection == TextDirection.ltr
        ? anchor.left
        : anchor.right - childSize.width;
    final double maxLeft = math.max(
      _margin,
      size.width - childSize.width - _margin,
    );
    final double left = preferredLeft.clamp(_margin, maxLeft);

    final double below = anchor.bottom + _gap;
    final double above = anchor.top - childSize.height - _gap;
    final double maxTop = math.max(
      _topLimit,
      size.height - _bottomLimit - childSize.height,
    );
    final double top =
        (below + childSize.height <= size.height - _bottomLimit ? below : above)
            .clamp(_topLimit, maxTop);
    return Offset(left, top);
  }

  @override
  bool shouldRelayout(_AppMenuLayout oldDelegate) =>
      anchor != oldDelegate.anchor ||
      textDirection != oldDelegate.textDirection ||
      topInset != oldDelegate.topInset ||
      bottomInset != oldDelegate.bottomInset;
}
