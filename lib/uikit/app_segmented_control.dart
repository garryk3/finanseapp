// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'dart:async';

import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_color_scheme.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';

/// Сегмент single-select переключателя.
class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Сегментированный контрол (single-select; пустой selected запрещён — assert).
///
/// [expanded] растягивает сегменты по ширине (равномерно через `Expanded`).
/// Не-expanded вариант нужен для узких экранов и длинных подписей: содержимое
/// прокручивается горизонтально, показывает контрастный scrollbar, edge-fade и
/// автоматически подводит выбранный сегмент в видимую область (inputs.md §4).
/// Прокручивается только сама полоса, родительский вертикальный список не
/// двигается.
///
/// [height] задаёт высоту всего контрола в expanded-режиме (сегменты
/// получают высоту минус рамка и внутренний отступ трека) — для
/// переключателей вровень с полями высотой 48dp (22.60). В expanded-режиме
/// подпись сегмента обрезается эллипсисом в одну строку.
///
/// Экраны: хост Операции (Доходы и расходы / Операции по активам / Регулярные),
/// CategoriesScreen (доходы/расходы), AuditScreen (asset tx / cashflow),
/// SubgroupsScreen (банки/брокеры), Аналитика (периоды).
class AppSegmentedControl<T> extends StatefulWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.expanded = true,
    this.height,
  }) : assert(selected.length == 1, 'single-select требует ровно один segment');

  final List<AppSegment<T>> segments;
  final Set<T> selected;
  final ValueChanged<Set<T>> onSelectionChanged;
  final bool expanded;

  /// Высота всего контрола (expanded-режим, 22.60); null — интринсивная.
  final double? height;

  @override
  State<AppSegmentedControl<T>> createState() => _AppSegmentedControlState<T>();
}

class _AppSegmentedControlState<T> extends State<AppSegmentedControl<T>> {
  final GlobalKey _selectedKey = GlobalKey();
  final ScrollController _controller = ScrollController();
  bool _canScrollLeft = false;
  bool _canScrollRight = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateScrollEdges);
    _scheduleScrollToSelected();
  }

  @override
  void didUpdateWidget(covariant AppSegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected.single != widget.selected.single) {
      _scheduleScrollToSelected();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_updateScrollEdges)
      ..dispose();
    super.dispose();
  }

  void _scheduleScrollToSelected() {
    if (widget.expanded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _updateScrollEdges();
      final context = _selectedKey.currentContext;
      if (context == null || !_controller.hasClients) return;
      final renderObject = context.findRenderObject();
      if (renderObject == null) return;
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      unawaited(
        _controller.position.ensureVisible(
          renderObject,
          alignment: 0.5,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 150),
          curve: Curves.easeOut,
        ),
      );
    });
  }

  void _updateScrollEdges() {
    if (!mounted || !_controller.hasClients) return;
    final position = _controller.position;
    final canLeft = position.pixels > 0.5;
    final canRight = position.pixels < position.maxScrollExtent - 0.5;
    if (canLeft == _canScrollLeft && canRight == _canScrollRight) return;
    setState(() {
      _canScrollLeft = canLeft;
      _canScrollRight = canRight;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected.single;
    final scheme = AppTheme.of(context).colorScheme;
    // `expands` в shadcn растягивает группу по поперечной оси (высоте для
    // горизонтальной группы) и снимает IntrinsicHeight. Внутри вертикального
    // скролла высота не ограничена, поэтому это даёт infinite height. Ширину
    // растягивают сами `Expanded`-сегменты, а высоту оставляем интринсивной.
    Widget control = ButtonGroup.horizontal(
      expands: false,
      children: <Widget>[
        for (final segment in widget.segments)
          if (widget.expanded)
            Expanded(child: _segment(segment, selected, scheme))
          else
            _segment(segment, selected, scheme),
      ],
    );
    // Трек группы: невыбранные сегменты не должны сливаться с фоном страницы
    // (22.9). Заливка `surfaceContainerHighest` (muted shadcn) + граница
    // читаются и в тёмной, и в светлой теме; выбранный сегмент — «пилюля»
    // цвета surface.
    control = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: AppRadii.input,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(padding: const EdgeInsets.all(3), child: control),
    );
    if (widget.expanded) {
      return AppShadcnLocalTheme(
        child: SizedBox(
          width: double.infinity,
          height: widget.height,
          child: control,
        ),
      );
    }
    return AppShadcnLocalTheme(
      child: Stack(
        children: [
          Scrollbar(
            controller: _controller,
            thumbVisibility: true,
            trackVisibility: true,
            thickness: 3,
            radius: const Radius.circular(3),
            color: scheme.primary,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: SingleChildScrollView(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                child: control,
              ),
            ),
          ),
          if (_canScrollLeft)
            _EdgeFade(
              alignment: AlignmentDirectional.centerStart,
              color: scheme.surface,
            ),
          if (_canScrollRight)
            _EdgeFade(
              alignment: AlignmentDirectional.centerEnd,
              color: scheme.surface,
            ),
        ],
      ),
    );
  }

  Widget _segment(AppSegment<T> segment, T selected, AppColorScheme scheme) {
    // Высота сегмента — заданная высота контрола минус рамка трека (1+1)
    // и его внутренний отступ (3+3) (22.60).
    final segmentHeight = widget.height == null ? null : widget.height! - 8;
    return SizedBox(
      height: segmentHeight,
      child: SelectedButton(
        value: segment.value == selected,
        onChanged: (_) => widget.onSelectionChanged({segment.value}),
        // Невыбранный сегмент прозрачен (виден трек группы), выбранный —
        // «пилюля» цвета surface с рамкой: контрастна в обеих темах.
        style: ButtonStyle.ghost().withForegroundColor(
          color: scheme.onSurfaceVariant,
          hoverColor: scheme.onSurface,
        ),
        selectedStyle: ButtonStyle.secondary()
            .withBackgroundColor(
              color: scheme.surface,
              hoverColor: scheme.surface,
              focusColor: scheme.surface,
            )
            .withForegroundColor(
              color: scheme.onSurface,
              disabledColor: scheme.onSurfaceVariant,
            ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: <Widget>[
            if (segment.icon != null) Icon(segment.icon, size: 18),
            KeyedSubtree(
              key: !widget.expanded && segment.value == selected
                  ? _selectedKey
                  : null,
              // В expanded-режиме сегмент равной ширины: длинная подпись
              // обрезается эллипсисом, а не переполняет сегмент (22.60).
              child: widget.expanded
                  ? Flexible(
                      child: Text(
                        segment.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Text(segment.label),
            ),
          ],
        ),
      ),
    );
  }
}

class _EdgeFade extends StatelessWidget {
  const _EdgeFade({required this.alignment, required this.color});

  final AlignmentGeometry alignment;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fromLeft = alignment == AlignmentDirectional.centerStart;
    return PositionedDirectional(
      start: fromLeft ? 0 : null,
      end: fromLeft ? null : 0,
      top: 0,
      bottom: 6,
      width: 20,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: fromLeft ? Alignment.centerLeft : Alignment.centerRight,
              end: fromLeft ? Alignment.centerRight : Alignment.centerLeft,
              colors: [color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}
