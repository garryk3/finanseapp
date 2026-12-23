// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Ленивый или фиксированный список. Для неограниченных журналов используется
/// `.builder` (DESIGN.md §4: lazy builder для journals).
///
/// Внутри shell с плавающим нижним баром (24.1.1) к нижнему padding
/// автоматически добавляется высота бара (`bottomNavigationBarInsetOf`),
/// поэтому последние строки, поля и кнопки форм не перекрываются баром.
/// Собственный нижний отступ экрана (в т.ч. запас под FAB) сохраняется.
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

  EdgeInsetsGeometry? _resolvePadding(BuildContext context) {
    final inset = AppScaffold.bottomNavigationBarInsetOf(context);
    if (inset <= 0) return padding;
    final resolved = (padding ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );
    return resolved.copyWith(bottom: resolved.bottom + inset);
  }

  @override
  Widget build(BuildContext context) {
    final effectivePadding = _resolvePadding(context);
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
