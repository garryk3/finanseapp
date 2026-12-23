// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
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
/// Всегда растягивается на всю ширину контейнера: сегменты делят её равномерно,
/// подпись центрируется (22.71). Горизонтальной прокрутки нет — на узких
/// экранах сегменты не должны двигать контейнер; подпись, которая не влезает,
/// при наведении прокручивается `OverflowMarquee` (22.72), в покое — статично
/// обрезается по центру (без постоянной анимации).
///
/// [height] задаёт высоту всего контрола (по умолчанию
/// `AppSpacing.controlHeight` 32dp — вровень с компактными полями
/// поиска/селектов, этап 24.2; сегменты получают высоту минус рамка и
/// внутренний отступ трека).
///
/// Экраны: хост Операции (Доходы и расходы / Операции по активам / Регулярные),
/// CategoriesScreen (доходы/расходы), AuditScreen (asset tx / cashflow),
/// SubgroupsScreen (банки/брокеры), Аналитика (периоды, виды активов).
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.height,
  }) : assert(selected.length == 1, 'single-select требует ровно один segment');

  final List<AppSegment<T>> segments;
  final Set<T> selected;
  final ValueChanged<Set<T>> onSelectionChanged;

  /// Высота всего контрола; null — компактная [AppSpacing.controlHeight] 32dp.
  final double? height;

  /// Внутренний отступ трека (2+2): при 32dp и мобильном масштабе шрифта
  /// подписи (15sp) строка помещается целиком (24.3). Рамка трека в
  /// раскладке не участвует.
  static const double _trackInsets = 4;

  /// Внутренний отступ трека вокруг сегментов.
  static const double _trackPadding = _trackInsets / 2;

  /// Радиус подсветки сегмента: концентричен внешнему радиусу трека
  /// (`AppRadii.md`) с учётом внутреннего отступа (24.1.1).
  static const BorderRadius _segmentRadius = BorderRadius.all(
    Radius.circular(AppRadii.md - _trackPadding),
  );

  /// Горизонтальный отступ подписи внутри сегмента.
  static const double _labelPadding = AppSpacing.xs;

  /// Размер иконки сегмента.
  static const double _iconSize = 18;

  @override
  Widget build(BuildContext context) {
    final selectedValue = selected.single;
    final scheme = AppTheme.of(context).colorScheme;
    // Все переключатели — высотой с компактные фильтры 32dp (24.2).
    final controlHeight = height ?? AppSpacing.controlHeight;
    // При системном шрифте 1.3 фиксированная высота обрезала бы подписи
    // сегментов: тогда контрол растёт по содержимому (design review H2).
    final textScaled = MediaQuery.textScalerOf(context).scale(14) > 14.5;
    return AppShadcnLocalTheme(
      child: SizedBox(
        width: double.infinity,
        height: textScaled ? null : controlHeight,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: controlHeight),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final segmentWidth =
                  constraints.hasBoundedWidth && segments.isNotEmpty
                  ? (constraints.maxWidth - _trackInsets) / segments.length
                  : null;
              // `expands` в shadcn растягивает группу по поперечной оси (высоте
              // для горизонтальной группы) и снимает IntrinsicHeight. Внутри
              // вертикального скролла высота не ограничена — infinite height.
              // Ширину растягивают сами `Expanded`-сегменты.
              final control = ButtonGroup.horizontal(
                expands: false,
                children: <Widget>[
                  for (final segment in segments)
                    Expanded(
                      child: _segment(
                        segment,
                        selectedValue,
                        scheme,
                        controlHeight,
                        segmentWidth == null
                            ? null
                            : segmentWidth -
                                  _labelPadding * 2 -
                                  (segment.icon == null
                                      ? 0
                                      : _iconSize + AppSpacing.xs),
                      ),
                    ),
                ],
              );
              // Трек группы: невыбранные сегменты не должны сливаться с фоном
              // страницы (22.9). Заливка `surfaceContainerHighest` (muted
              // shadcn) + граница читаются в тёмной и светлой теме; выбранный
              // сегмент — «пилюля» цвета surface.
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: AppRadii.input,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(_trackPadding),
                  child: control,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _segment(
    AppSegment<T> segment,
    T selected,
    AppColorScheme scheme,
    double controlHeight,
    double? labelMaxWidth,
  ) {
    // Минимальная высота сегмента — высота контрола минус внутренний
    // отступ трека (2+2, 24.3; рамка в раскладку не входит).
    final segmentHeight = controlHeight - _trackInsets;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: segmentHeight),
      child: SelectedButton(
        value: segment.value == selected,
        onChanged: (_) => onSelectionChanged({segment.value}),
        // Невыбранный сегмент прозрачен (виден трек группы), выбранный —
        // «пилюля» цвета surface: контрастна в обеих темах. Радиус сегмента
        // концентричен треку: radiusMd трека (AppRadii.md) минус внутренний
        // отступ _trackPadding (24.1.1) — дефолтный shadcn radiusMd (6dp)
        // не совпадал с блоком и «обрубал» углы подсветки.
        // Компактный вертикальный padding (24.3): дефолтный `_buttonPadding`
        // shadcn (8dp сверху/снизу) в сегменте высотой 26dp вжимал строку
        // подписи до 6dp и обрезал её снизу. С xxs (4dp) строка (до 19.5dp
        // при мобильном масштабе шрифта 1.25) помещается целиком;
        // горизонтальный xs — как `_labelPadding`.
        style: ButtonStyle.ghost()
            .withPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xxs,
              ),
            )
            .withBorderRadius(borderRadius: _segmentRadius)
            .withForegroundColor(
              color: scheme.onSurfaceVariant,
              hoverColor: scheme.onSurface,
            ),
        selectedStyle: ButtonStyle.secondary()
            .withPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xxs,
              ),
            )
            .withBorderRadius(borderRadius: _segmentRadius)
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
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.xs,
          children: <Widget>[
            if (segment.icon != null) Icon(segment.icon, size: _iconSize),
            // Подпись равного сегмента: по центру; не влезает — при наведении
            // бегущая строка внутри сегмента (22.72).
            Flexible(
              child: _SegmentLabel(
                label: segment.label,
                maxWidth: labelMaxWidth,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Подпись сегмента: по центру, обрезается по ширине сегмента; при наведении
/// не влезающая подпись прокручивается `OverflowMarquee` (22.72).
class _SegmentLabel extends StatefulWidget {
  const _SegmentLabel({required this.label, this.maxWidth});

  final String label;

  /// Ширина, доступная подписи; null — ограничения неизвестны.
  final double? maxWidth;

  @override
  State<_SegmentLabel> createState() => _SegmentLabelState();
}

class _SegmentLabelState extends State<_SegmentLabel> {
  bool _hovered = false;

  bool _fits(BuildContext context, double maxWidth) {
    final painter = TextPainter(
      text: TextSpan(
        text: widget.label,
        style: DefaultTextStyle.of(context).style,
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final fits = painter.width <= maxWidth;
    painter.dispose();
    return fits;
  }

  @override
  Widget build(BuildContext context) {
    final label = Text(
      widget.label,
      maxLines: 1,
      softWrap: false,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      semanticsLabel: widget.label,
    );
    final maxWidth = widget.maxWidth;
    if (maxWidth == null) return label;
    final fits = _fits(context, maxWidth);
    // На узком экране подпись обрезается с многоточием (22.80); бегущая
    // строка — только по наведению и без reduce motion: постоянная анимация
    // в табах была бы навязчивой (22.72).
    final marquee =
        !fits && _hovered && !MediaQuery.disableAnimationsOf(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: marquee ? OverflowMarquee(child: label) : label,
      ),
    );
  }
}
