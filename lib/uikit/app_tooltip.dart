// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Tooltip для элементов, чей смысл иначе неочевиден (icon-only действия).
///
/// Поверхность — нейтральная компактная плашка `inverseSurface/
/// onInverseSurface` (22.11): shadcn `TooltipContainer` по умолчанию красил
/// её в `primary` (seed-зелёный — слишком ярко, особенно в тёмной теме) и
/// давал крупные отступы. Показ/скрытие — на `RawTooltip` из
/// `flutter/widgets`: он же отдаёт семантический tooltip (TalkBack) и
/// остаётся находкой `find.byTooltip` в тестах.
///
/// [visual] = false — только семантическая подсказка без всплывающей
/// плашки (кнопка «назад»: действие очевидно, а hover-плашка закрывала
/// саму стрелку). [preferBelow] = false — плашка над целью (FAB у нижнего
/// края: снизу ей не хватает места, и она заезжала на соседние блоки).
///
/// Экраны: все экраны — trailing-действия тайлов, маркеры графиков,
/// пояснения курсоров/иконок в деталях операций.
class AppTooltip extends StatelessWidget {
  const AppTooltip({
    super.key,
    required this.message,
    required this.child,
    this.preferBelow = true,
    this.visual = true,
  });

  final String message;
  final Widget child;

  /// Плашка под целью (true) или над ней (false).
  final bool preferBelow;

  /// Показывать ли визуальную плашку; семантика сохраняется всегда.
  final bool visual;

  /// Позиция плашки: `target` в контексте — центр цели, поэтому якорь
  /// сдвигается на её край (иначе плашка наползает на нижнюю/верхнюю
  /// половину цели). Горизонталь и уход от краёв экрана — за
  /// `positionDependentBox` с margin по умолчанию.
  Offset _position(TooltipPositionContext context) {
    final halfHeight = context.targetSize.height / 2;
    final anchor = Offset(
      context.target.dx,
      preferBelow
          ? context.target.dy + halfHeight
          : context.target.dy - halfHeight,
    );
    return positionDependentBox(
      size: context.overlaySize,
      childSize: context.tooltipSize,
      target: anchor,
      verticalOffset: AppSpacing.xxs,
      preferBelow: preferBelow,
    );
  }

  @override
  Widget build(BuildContext context) {
    return RawTooltip(
      semanticsTooltip: message,
      positionDelegate: _position,
      tooltipBuilder: (context, animation) => FadeTransition(
        opacity: animation,
        child: visual
            ? AppShadcnLocalTheme(child: _TooltipSurface(message: message))
            : const SizedBox.shrink(),
      ),
      child: child,
    );
  }
}

/// Нейтральная поверхность плашки: `inverseSurface` + компактные отступы.
class _TooltipSurface extends StatelessWidget {
  const _TooltipSurface({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTheme.of(context);
    final scheme = tokens.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: AppText(
          message,
          style: tokens.textTheme.bodySmall.copyWith(
            color: scheme.onInverseSurface,
          ),
        ),
      ),
    );
  }
}
