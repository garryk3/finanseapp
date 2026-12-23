// ignore_for_file: type=lint
// Зона дизайн-токенов: типографика приложения в ролях M3 (DESIGN.md §3).
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Текстовые роли приложения в именах M3-эпохи.
///
/// Стили собираются из компактной шкалы [compactTypography] (примитивы
/// shadcn [shadcn.Typography] уменьшены на шаг, минимальный размер 11sp) с
/// явными межстрочными интервалами ролей. Шкала ставится и в shadcn-тему,
/// поэтому сырые контролы (табы, селекты, кнопки, поля) берут те же размеры.
class AppTextTheme {
  const AppTextTheme({
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
  });

  /// Межстрочные интервалы ролей: плотнее дефолтных, но без обрезки
  /// верхних/нижних выносных при системном масштабе шрифта.
  static const double displayHeight = 1.15;
  static const double headlineHeight = 1.25;
  static const double titleHeight = 1.3;
  static const double bodyHeight = 1.35;
  static const double metaHeight = 1.3;
  static const double labelHeight = 1.2;

  /// Компактная типографическая шкала shadcn (этап 23.2, углублена в 24.2).
  ///
  /// Максимум 26sp (согласовано с владельцем): метки/xSmall 11, small 12,
  /// base 13, large 14, xLarge 15, x2Large 20, x3Large 24, x4Large/x5Large
  /// 26; h1 24, h2 20, h3 17, h4 14, p 13; x6–x9 также capped 26. Высоты
  /// строк заданы явно, чтобы блоки и строки оставались плотными и не
  /// обрезались при системном масштабе.
  static shadcn.Typography compactTypography(shadcn.Typography base) {
    TextStyle sized(TextStyle style, double fontSize, double height) =>
        style.copyWith(fontSize: fontSize, height: height);
    return base.copyWith(
      xSmall: () => sized(base.xSmall, 11, metaHeight),
      small: () => sized(base.small, 12, metaHeight),
      base: () => sized(base.base, 13, bodyHeight),
      large: () => sized(base.large, 14, bodyHeight),
      xLarge: () => sized(base.xLarge, 15, titleHeight),
      x2Large: () => sized(base.x2Large, 20, headlineHeight),
      x3Large: () => sized(base.x3Large, 24, headlineHeight),
      x4Large: () => sized(base.x4Large, 26, displayHeight),
      x5Large: () => sized(base.x5Large, 26, displayHeight),
      x6Large: () => sized(base.x6Large, 26, displayHeight),
      x7Large: () => sized(base.x7Large, 26, displayHeight),
      x8Large: () => sized(base.x8Large, 26, displayHeight),
      x9Large: () => sized(base.x9Large, 26, displayHeight),
      h1: () => sized(base.h1, 24, headlineHeight),
      h2: () => sized(base.h2, 20, headlineHeight),
      h3: () => sized(base.h3, 17, headlineHeight),
      h4: () => sized(base.h4, 14, titleHeight),
      p: () => sized(base.p, 13, bodyHeight),
      blockQuote: () => sized(base.blockQuote, 13, bodyHeight),
      inlineCode: () => sized(base.inlineCode, 12, metaHeight),
      lead: () => sized(base.lead, 14, bodyHeight),
      textLarge: () => sized(base.textLarge, 15, titleHeight),
      textSmall: () => sized(base.textSmall, 12, metaHeight),
      textMuted: () => sized(base.textMuted, 12, metaHeight),
    );
  }

  factory AppTextTheme.fromShadcn(shadcn.Typography t) {
    final FontWeight medium = t.medium.fontWeight ?? FontWeight.w500;
    final FontWeight semiBold = t.semiBold.fontWeight ?? FontWeight.w600;
    final FontWeight bold = t.bold.fontWeight ?? FontWeight.w700;
    return AppTextTheme(
      displayLarge: t.x5Large.copyWith(fontWeight: bold, height: displayHeight),
      displayMedium: t.x4Large.copyWith(
        fontWeight: bold,
        height: displayHeight,
      ),
      displaySmall: t.x3Large.copyWith(
        fontWeight: semiBold,
        height: displayHeight,
      ),
      headlineLarge: t.x3Large.copyWith(
        fontWeight: semiBold,
        height: headlineHeight,
      ),
      headlineMedium: t.x2Large.copyWith(
        fontWeight: semiBold,
        height: headlineHeight,
      ),
      // Заголовок экрана/hero-итог — крупный (24sp), остальные роли компактны.
      headlineSmall: t.x3Large.copyWith(
        fontWeight: semiBold,
        height: headlineHeight,
      ),
      titleLarge: t.xLarge.copyWith(fontWeight: semiBold, height: titleHeight),
      titleMedium: t.base.copyWith(fontWeight: semiBold, height: titleHeight),
      titleSmall: t.small.copyWith(fontWeight: semiBold, height: titleHeight),
      bodyLarge: t.base.copyWith(height: bodyHeight),
      bodyMedium: t.small.copyWith(height: bodyHeight),
      bodySmall: t.xSmall.copyWith(height: metaHeight),
      labelLarge: t.small.copyWith(fontWeight: medium, height: labelHeight),
      labelMedium: t.xSmall.copyWith(fontWeight: medium, height: labelHeight),
      labelSmall: t.xSmall.copyWith(fontWeight: medium, height: labelHeight),
    );
  }

  final TextStyle displayLarge, displayMedium, displaySmall;
  final TextStyle headlineLarge, headlineMedium, headlineSmall;
  final TextStyle titleLarge, titleMedium, titleSmall;
  final TextStyle bodyLarge, bodyMedium, bodySmall;
  final TextStyle labelLarge, labelMedium, labelSmall;
}
