// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'dart:ui' as ui;

import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';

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
      AppAmountMask.dots => ExcludeSemantics(child: _Dots()),
      AppAmountMask.blur => ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: child,
      ),
    };
    return Semantics(container: true, hidden: true, child: masked);
  }
}

/// Крупные точки фиксированной длины вместо скрытой суммы (22.25).
class _Dots extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Роль темы вместо локального copyWith(fontSize:) — точки следуют
    // компактной шкале (этап 23.2); высоту строки задаёт роль.
    final style = DefaultTextStyle.of(context).style
        .merge(AppTheme.of(context).textTheme.headlineSmall);
    return Text(
      AppAmountBlur.hiddenDots,
      style: style.copyWith(letterSpacing: 2),
      maxLines: 1,
    );
  }
}
