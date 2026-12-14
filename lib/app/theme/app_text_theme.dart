// ignore_for_file: type=lint
// Зона дизайн-токенов: типографика приложения в ролях M3 (DESIGN.md §3).
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Текстовые роли приложения в именах M3-эпохи.
///
/// Стили собираются из примитивов shadcn [shadcn.Typography] (размеры и
/// начертания пакета), поэтому экраны получают типографику shadcn, не
/// переписывая `.textTheme.bodyMedium` и подобные обращения.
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

  factory AppTextTheme.fromShadcn(shadcn.Typography t) {
    final FontWeight medium = t.medium.fontWeight ?? FontWeight.w500;
    final FontWeight semiBold = t.semiBold.fontWeight ?? FontWeight.w600;
    final FontWeight bold = t.bold.fontWeight ?? FontWeight.w700;
    return AppTextTheme(
      displayLarge: t.x5Large.copyWith(fontWeight: bold),
      displayMedium: t.x4Large.copyWith(fontWeight: bold),
      displaySmall: t.x3Large.copyWith(fontWeight: semiBold),
      headlineLarge: t.x3Large.copyWith(fontWeight: semiBold),
      headlineMedium: t.x2Large.copyWith(fontWeight: semiBold),
      headlineSmall: t.x2Large,
      titleLarge: t.xLarge.copyWith(fontWeight: semiBold),
      titleMedium: t.base.copyWith(fontWeight: semiBold),
      titleSmall: t.small.copyWith(fontWeight: semiBold),
      bodyLarge: t.base,
      bodyMedium: t.small,
      bodySmall: t.xSmall,
      labelLarge: t.small.copyWith(fontWeight: medium),
      labelMedium: t.xSmall.copyWith(fontWeight: medium),
      labelSmall: t.xSmall.copyWith(fontSize: 11, fontWeight: medium),
    );
  }

  final TextStyle displayLarge, displayMedium, displaySmall;
  final TextStyle headlineLarge, headlineMedium, headlineSmall;
  final TextStyle titleLarge, titleMedium, titleSmall;
  final TextStyle bodyLarge, bodyMedium, bodySmall;
  final TextStyle labelLarge, labelMedium, labelSmall;
}
