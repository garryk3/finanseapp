// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые виджеты каркаса
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';

/// Masonry-раскладка блоков: элементы распределяются по колонкам от самого
/// короткого столбца, поэтому под низким блоком следующего ряда не остаётся
/// пустоты на высоту соседа (в отличие от построчной `AppAdaptiveGrid`).
///
/// Поведение по ширине — то же, что у сетки (LayoutBuilder, DESIGN.md §4):
/// - `< 600dp` — одна колонка (порядок = порядок списка);
/// - `>= 600dp` — [maxColumns] равные колонки, gap `lg` (иначе `md`).
///
/// Контент центрируется с ограничением ширины [maxWidth], горизонтальные
/// отступы — `AppSpacing.screenPadding(width)`. Ширина на входе должна быть
/// ограничена (контракт скролл-контейнеров приложения).
///
/// Семантический (TalkBack) порядок остаётся порядком списка [children]:
/// перераспределение только визуальное, обход экрана не меняется.
///
/// Экраны: Главная (Dashboard) — блоки разной высоты.
class AppMasonryGrid extends StatelessWidget {
  const AppMasonryGrid({
    super.key,
    required this.children,
    this.maxColumns = 2,
    this.maxWidth = AppSpacing.contentMaxWidth,
  }) : assert(maxColumns >= 1);

  final List<Widget> children;
  final int maxColumns;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final expanded =
            maxColumns > 1 && width >= AppSpacing.twoColumnBreakpoint;
        final columns = expanded ? maxColumns : 1;
        final gap = expanded ? AppSpacing.lg : AppSpacing.md;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding(width),
              ),
              child: _MasonryGridRenderWidget(
                columns: columns,
                gap: gap,
                children: children,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MasonryGridRenderWidget extends MultiChildRenderObjectWidget {
  const _MasonryGridRenderWidget({
    required this.columns,
    required this.gap,
    required super.children,
  });

  final int columns;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMasonryGrid(columns, gap);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderMasonryGrid renderObject,
  ) {
    renderObject
      ..columns = columns
      ..gap = gap;
  }
}

/// Жадное распределение по самой короткой колонке: каждый элемент в порядке
/// списка кладётся туда, где суммарная высота столбца минимальна. Высоты
/// измеряются реальным layout'ом элемента на ширине колонки.
class _MasonryParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderMasonryGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _MasonryParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _MasonryParentData> {
  _RenderMasonryGrid(this._columns, this._gap);

  int _columns;
  double _gap;

  int get columns => _columns;
  set columns(int value) {
    if (_columns == value) return;
    _columns = value;
    markNeedsLayout();
  }

  double get gap => _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MasonryParentData) {
      child.parentData = _MasonryParentData();
    }
  }

  @override
  void performLayout() {
    assert(
      constraints.hasBoundedWidth,
      'AppMasonryGrid требует ограниченной ширины',
    );
    final width = constraints.maxWidth;
    final columnWidth = (width - gap * (columns - 1)) / columns;

    final heights = List<double>.filled(columns, 0);
    final occupied = List<bool>.filled(columns, false);

    var child = firstChild;
    while (child != null) {
      child.layout(
        BoxConstraints.tightFor(width: columnWidth),
        parentUsesSize: true,
      );
      final childSize = child.size;
      var column = 0;
      for (var c = 1; c < columns; c++) {
        if (heights[c] < heights[column]) column = c;
      }
      final double y = occupied[column] ? heights[column] + gap : 0;
      final parentData = child.parentData! as _MasonryParentData;
      parentData.offset = Offset(column * (columnWidth + gap), y);
      heights[column] = y + childSize.height;
      occupied[column] = true;
      child = parentData.nextSibling;
    }

    final totalHeight = heights.reduce(math.max);
    size = constraints.constrain(Size(width, totalHeight));
  }

  // Без явного paint миксин детей не рисует (только defaultPaint) —
  // блоки лейаутятся, но невидимы (баг 22.28: пустая Главная).
  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
