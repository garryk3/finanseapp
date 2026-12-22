// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'dart:ui' as ui;

import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Как прячется значение при скрытых суммах (22.25).
enum AppAmountMask {
  /// Ряд крупных точек фиксированной длины — силуэт суммы не угадывается.
  dots,

  /// Размытие канваса (графики): точки вместо графика сломают layout.
  blur,
}

/// Прячет денежное значение, когда активно [AppMoneyVisibility]
/// (D21.4): по умолчанию — 6 крупных точек фиксированной длины;
/// [AppAmountMask.blur] оставлен для канвасов графиков.
/// При `hidden` дополнительно исключает узел из семантики, чтобы
/// TalkBack не прочитал скрытую сумму.
///
/// Используется для значений, которые не идут через `AppMoneyText`
/// (например, денежные части составных текстов и график).
///
/// Экраны: Dashboard (карточки целей, подушка безопасности, график).
class AppAmountBlur extends StatelessWidget {
  const AppAmountBlur({
    super.key,
    required this.child,
    this.blurSigma = 4,
    this.mask = AppAmountMask.dots,
  });

  final Widget child;

  /// Радиус размытия (симметричный по осям), по умолчанию 4.
  final double blurSigma;

  /// Способ маскировки; по умолчанию — точки (22.25).
  final AppAmountMask mask;

  /// Фиксированная длина маски-ряда: ширина скрытой суммы не зависит
  /// от её значения и не «прыгает» при смене данных.
  static const hiddenDots = '••••••';

  @override
  Widget build(BuildContext context) {
    if (!AppMoneyVisibility.of(context)) return child;
    // `container: true` обязателен: без собственного узла флаг `hidden`
    // поглощается ближайшим родительским узлом с подписью (например,
    // `Semantics` в `AppCard`) и теряется — сумма снова попадает в label
    // карточки и читается TalkBack'ом.
    final masked = switch (mask) {
      AppAmountMask.dots => _DotsMask(child: child),
      AppAmountMask.blur => ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: child,
      ),
    };
    return Semantics(container: true, hidden: true, child: masked);
  }
}

/// Точки вместо скрытого текста в боксе того же размера (23.8).
///
/// Размер считается тем же `TextPainter`/стилем, что и у скрываемого
/// текста (шрифт, height, переносы), поэтому переключение видимости сумм не
/// меняет высоту/ширину блоков. Сама сумма в дерево не попадает.
class _DotsMask extends StatelessWidget {
  const _DotsMask({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final info = _textInfoOf(child);
    if (info == null) return _FallbackDotsMask(child: child);
    return LayoutBuilder(
      builder: (context, constraints) {
        final baseStyle = DefaultTextStyle.of(context).style.merge(info.style);
        final painter =
            TextPainter(
              text: TextSpan(text: info.data, style: baseStyle),
              textAlign: info.align ?? TextAlign.start,
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              maxLines: info.maxLines,
              ellipsis: info.overflow == TextOverflow.ellipsis ? '…' : null,
              locale: Localizations.maybeLocaleOf(context),
            )..layout(
              maxWidth: constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : double.infinity,
            );
        final size = painter.size;
        final dotsStyle = baseStyle.copyWith(
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        );
        return ExcludeSemantics(
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: Align(
              alignment: _alignmentFor(info.align),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppAmountBlur.hiddenDots,
                  style: dotsStyle,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static _TextMaskInfo? _textInfoOf(Widget child) {
    if (child is AppText) {
      return _TextMaskInfo(
        data: child.data,
        style: child.style,
        align: child.textAlign,
        maxLines: child.maxLines,
        overflow: child.overflow,
      );
    }
    if (child is Text && child.data != null) {
      return _TextMaskInfo(
        data: child.data!,
        style: child.style,
        align: child.textAlign,
        maxLines: child.maxLines,
        overflow: child.overflow,
      );
    }
    return null;
  }

  static AlignmentGeometry _alignmentFor(TextAlign? align) => switch (align) {
    TextAlign.center => Alignment.center,
    TextAlign.right || TextAlign.end => AlignmentDirectional.centerEnd,
    _ => AlignmentDirectional.centerStart,
  };
}

final class _TextMaskInfo {
  const _TextMaskInfo({
    required this.data,
    required this.style,
    required this.align,
    required this.maxLines,
    required this.overflow,
  });

  final String data;
  final TextStyle? style;
  final TextAlign? align;
  final int? maxLines;
  final TextOverflow? overflow;
}

/// Fallback для нетекстовых child: сохраняет layout невидимым держателем.
class _FallbackDotsMask extends StatelessWidget {
  const _FallbackDotsMask({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    return ExcludeSemantics(
      child: Stack(
        children: <Widget>[
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: ExcludeSemantics(child: child),
          ),
          Positioned.fill(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppAmountBlur.hiddenDots,
                  style: style,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
