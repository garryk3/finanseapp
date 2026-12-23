// ignore_for_file: type=lint
// uikit: единый нижний отступ контента над плавающим баром навигации.
import 'dart:math' as math;

import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:flutter/widgets.dart';

/// Единый нижний отступ контента над плавающим баром навигации (25.5).
///
/// Учитывает высоту бара/SafeArea и запас под FAB текущей страницы
/// ([AppScaffold.bottomContentInsetOf]). `AppListView` применяет
/// [paddingOf] автоматически; `SingleChildScrollView` и фиксированные футеры
/// оборачивают контент этим виджетом. Стандартный зазор над баром —
/// [AppSpacing.scrollBottomGap] (24dp); собственный больший отступ списка
/// сохраняется.
class AppBottomInset extends StatelessWidget {
  const AppBottomInset({
    super.key,
    required this.child,
    this.extra = AppSpacing.scrollBottomGap,
  });

  final Widget child;

  /// Дополнительный зазор над баром/запасом FAB (по умолчанию
  /// [AppSpacing.scrollBottomGap]).
  final double extra;

  /// Нижний padding скроллируемого контента: собственный `bottom` из
  /// [padding] (не меньше [AppSpacing.scrollBottomGap]) + inset бара/FAB.
  static EdgeInsetsGeometry paddingOf(
    BuildContext context,
    EdgeInsetsGeometry? padding,
  ) {
    final resolved = (padding ?? EdgeInsets.zero).resolve(
      Directionality.maybeOf(context) ?? TextDirection.ltr,
    );
    final bottom =
        math.max(resolved.bottom, AppSpacing.scrollBottomGap) +
        AppScaffold.bottomContentInsetOf(context);
    return resolved.copyWith(bottom: bottom);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: extra + AppScaffold.bottomContentInsetOf(context),
      ),
      child: child,
    );
  }
}
