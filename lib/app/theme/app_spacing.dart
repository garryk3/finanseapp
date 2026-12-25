// ignore_for_file: type=lint
// Зона дизайн-токенов: spacing/shape scale приложения (см. DESIGN.md §4).
import 'package:flutter/widgets.dart';

/// Единый spacing scale (4/8/12/16/24/32/48) и layout-константы.
///
/// Экраны: все экраны приложения (сетки, отступы карточек и форм).
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Единый зазор «подпись поля → элемент формы» (22.16): xxs=4 читался
  /// как отсутствие отступа, поэтому подпись отделяется шагом xs.
  static const double labelGap = xs;

  /// Минимальный touch target (WCAG 2.2 AA) для самостоятельных действий
  /// (иконки, FAB, primary CTA, список).
  static const double minTouchTarget = 48;

  /// Высота компактных фильтров, полей и сегментов (этап 23.5, 24.2 — 32dp,
  /// 26.2 — 36dp): единое значение для табов, селектов, инпутов, поиска,
  /// периода и поля фильтров. Осознанное исключение из [minTouchTarget] по
  /// решению владельца; standalone-кнопки остаются ≥48dp.
  static const double controlHeight = 36;

  /// Вертикальный padding строки списка: компактнее прежних 8dp, чтобы
  /// строки умещались при сохранении touch target ≥48dp (этап 23.2).
  static const double listTileVertical = 6;

  /// Визуальная высота плотной кнопки/панели (24.2, 26.2 — 36dp) при
  /// сохранении внешней hit-area 48dp.
  static const double compactButtonHeight = 36;

  /// Высота компактных удаляемых чипсов внутри поля фильтра (этап 29):
  /// `controlHeight (36) - 2 * xxs (4)`, чтобы один ряд чипсов не увеличивал
  /// высоту `AppFilterField` относительно пустого поля.
  static const double filterChipHeight = 28;

  /// Минимальная визуальная ширина action-кнопок `AppButton` (24.1.1):
  /// Save/Delete/Изменить и т.п. на разных экранах близки по ширине, а не
  /// сжимаются по длине подписи. Text-навигация (variant text) не ограничена.
  static const double buttonMinWidth = 160;

  /// Стандартный нижний зазор (24dp) скроллируемого контента над плавающим
  /// баром навигации (25.5): добавляется к высоте бара и запасу под FAB
  /// единым `AppBottomInset`/`AppListView`.
  static const double scrollBottomGap = lg;

  /// Запас под FAB внизу скроллируемого контента (25.5): визуальная высота
  /// FAB + воздух над плавающим баром; применяется единым `AppBottomInset`.
  static const double fabClearance = minTouchTarget + md;

  /// Максимальная ширина контентных сеток (dashboard, аналитика).
  static const double contentMaxWidth = 1200;

  /// Максимальная ширина форм — они остаются одной колонкой даже на широких экранах.
  static const double formMaxWidth = 640;

  /// Breakpoint адаптивной сетки: `<600dp` — одна колонка, `>=600dp` — две.
  static const double twoColumnBreakpoint = 600;

  /// Горизонтальный padding экрана: compact 16, expanded 24.
  static double screenPadding(double width) =>
      width >= twoColumnBreakpoint ? lg : md;
}

/// Радиусы скругления поверхностей.
///
/// Экраны: карточки, инпуты, шимеры, sheets — все поверхности приложения.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius input = BorderRadius.all(Radius.circular(md));
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}
