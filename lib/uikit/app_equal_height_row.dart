// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Два блока в строке с равной высотой, равной максимальной высоте блока
/// в строке (24.13). Не использует IntrinsicHeight, поэтому поддерживает
/// детей с LayoutBuilder (например, AppAmountBlur при скрытых суммах).
///
/// Контракт пересчёта: при смене контента ячейки (сигналы/скрытие сумм)
/// виджет строки пересобирается, `updateRenderObject` вызывает
/// `markNeedsLayout` и строка заново измеряет максимальную высоту. Внутренний
/// relayout ребёнка без пересборки ряда не обновляет высоту строки (дети
/// получают tight height и являются relayout-boundary).
///
/// Экраны: Главная (группа «Информация», цели).
class AppEqualHeightRow extends StatelessWidget {
  const AppEqualHeightRow({
    super.key,
    required this.first,
    this.second,
    this.gap = 0,
    this.divider,
  });

  final Widget first;
  final Widget? second;
  final double gap;
  final Widget? divider;

  @override
  Widget build(BuildContext context) {
    final right = second;
    if (right == null) return _EqualHeightRow(gap: 0, children: [first]);
    return _EqualHeightRow(
      gap: gap,
      children: [
        first,
        divider ?? SizedBox(width: gap),
        right,
      ],
    );
  }
}

class _EqualHeightRow extends MultiChildRenderObjectWidget {
  const _EqualHeightRow({required this.gap, required super.children});

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEqualHeightRow(gap);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderEqualHeightRow renderObject,
  ) {
    renderObject.gap = gap;
    // Дети получают tight height и становятся relayout-boundary; при
    // обновлении дерева (сигналы, скрытие сумм) строку нужно измерить заново.
    renderObject.markNeedsLayout();
  }
}

class _EqualHeightRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEqualHeightRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EqualHeightRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EqualHeightRowParentData> {
  _RenderEqualHeightRow(this._gap);

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EqualHeightRowParentData) {
      child.parentData = _EqualHeightRowParentData();
    }
  }

  @override
  void performLayout() {
    assert(
      constraints.hasBoundedWidth,
      'AppEqualHeightRow требует ограниченной ширины',
    );
    final width = constraints.maxWidth;
    final count = childCount;
    final cellWidth = count == 3 ? (width - _gap) / 2 : width;
    final children = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      children.add(child);
      child = (child.parentData! as _EqualHeightRowParentData).nextSibling;
    }
    var maxHeight = 0.0;
    for (var i = 0; i < children.length; i++) {
      if (count == 3 && i == 1) continue;
      final box = children[i];
      box.layout(
        BoxConstraints.tightFor(width: cellWidth),
        parentUsesSize: true,
      );
      if (box.size.height > maxHeight) maxHeight = box.size.height;
    }
    final height = constraints.constrainHeight(maxHeight);
    var dx = 0.0;
    for (var i = 0; i < children.length; i++) {
      final box = children[i];
      final isDivider = count == 3 && i == 1;
      final childWidth = isDivider ? _gap : cellWidth;
      box.layout(
        BoxConstraints.tightFor(width: childWidth, height: height),
        parentUsesSize: true,
      );
      final parentData = box.parentData! as _EqualHeightRowParentData;
      parentData.offset = Offset(dx, 0);
      dx += childWidth;
    }
    size = constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
