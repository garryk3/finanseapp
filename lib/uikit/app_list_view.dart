// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/uikit/app_bottom_inset.dart';
import 'package:finanseapp/uikit/app_scroll_aware_header.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Ленивый или фиксированный список. Для неограниченных журналов используется
/// `.builder` (DESIGN.md §4: lazy builder для journals).
///
/// Нижний padding единый (25.5 через [AppBottomInset.paddingOf]): собственный
/// `bottom` (не меньше [AppSpacing.scrollBottomGap]) + inset плавающего бара навигации и
/// запас под FAB текущей страницы (`AppScaffold.bottomContentInsetOf`).
/// Поэтому последние строки, поля и кнопки форм не перекрываются баром/FAB;
/// магические `bottom: 88` на экранах больше не нужны.
///
/// Экраны: все списки приложения — журналы Операций/Активов/Целей, Ещё,
/// Настройки, формы, Аудит, результаты поиска.
class AppListView extends StatelessWidget {
  const AppListView({
    super.key,
    required this.children,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
    this.controller,
  }) : itemCount = null,
       itemBuilder = null;

  const AppListView.builder({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding,
    this.controller,
    this.physics,
  }) : children = null,
       shrinkWrap = false;

  final List<Widget>? children;
  final int? itemCount;
  final NullableIndexedWidgetBuilder? itemBuilder;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    // Место overlay-шапки (26.5) — верхний отступ внутри скролла: уезжает
    // вместе с контентом, а не остаётся фиксированной полосой.
    final headerExtent = AppScrollAwareHeaderExtent.maybeOf(context);
    final padded = headerExtent == 0
        ? padding
        : (padding ?? EdgeInsets.zero).add(EdgeInsets.only(top: headerExtent));
    final effectivePadding = AppBottomInset.paddingOf(context, padded);
    final builder = itemBuilder;
    if (builder != null) {
      return ListView.builder(
        itemCount: itemCount,
        itemBuilder: builder,
        padding: effectivePadding,
        shrinkWrap: shrinkWrap,
        physics: physics,
        controller: controller,
      );
    }
    return ListView(
      padding: effectivePadding,
      shrinkWrap: shrinkWrap,
      physics: physics,
      controller: controller,
      children: children ?? const <Widget>[],
    );
  }
}
