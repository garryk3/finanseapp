import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_tap_region.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Показывает тост как дополнительное подтверждение действия — не
/// единственный канал ошибки (DESIGN.md §5). Требует `ToastLayer` в дереве
/// (ставит `ShadcnApp`).
///
/// Экраны: все экраны CRUD — подтверждение create/update/delete/archive,
/// backup-действия Настроек. `isError` — критические сбои с icon-стилизацией.
Future<void> showAppSnackBar(
  BuildContext context, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
  bool isError = false,
}) async {
  final theme = AppTheme.of(context);
  final scheme = theme.colorScheme;
  final background = isError ? scheme.errorContainer : scheme.inverseSurface;
  // При errorContainer дефолтный onInverseSurface даёт ~1.2:1 —
  // явный onErrorContainer (WCAG AA).
  final foreground = isError
      ? scheme.onErrorContainer
      : scheme.onInverseSurface;
  // Плавающий нижний бар shell и FAB перекрывают нижнюю часть экрана:
  // поднимаем тост над ними (29.6/29.9). Контекст State экрана находится выше
  // его собственного AppScaffold, поэтому inset этого экрана (в т.ч. FAB)
  // может не попасть в наследника — добавляем запас FAB, если contentInset не
  // больше barInset. ToastLayer уже добавляет SafeArea, поэтому компенсируем
  // inset за вычетом нижнего safe area.
  final navInset = AppScaffold.bottomNavigationBarInsetOf(context);
  final contentInset = AppScaffold.bottomContentInsetOf(context);
  final effectiveInset = contentInset > navInset
      ? contentInset
      : contentInset + AppSpacing.fabClearance;
  final view = View.of(context);
  final safeBottom = view.padding.bottom / view.devicePixelRatio;
  final bottomLift = effectiveInset > 0
      ? (effectiveInset - safeBottom).clamp(0.0, double.infinity).toDouble()
      : 0.0;
  showToast(
    context: context,
    // bottomLeft: тост не перекрывает FAB справа внизу (22.9); у shadcn
    // ToastLocation смещения нет, длинные сообщения зону FAB пересекают.
    location: ToastLocation.bottomLeft,
    showDuration: const Duration(seconds: 4),
    builder: (context, overlay) => Padding(
      padding: EdgeInsets.only(bottom: bottomLift),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadii.card,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (isError) ...<Widget>[
                  AppIcon(LucideIcons.circleAlert, size: 20, color: foreground),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: AppText(
                    message,
                    style: theme.textTheme.bodyMedium.copyWith(
                      color: foreground,
                    ),
                  ),
                ),
                if (actionLabel != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.sm),
                  // Действие рисуем текстом в цвете сообщения: ghost-кнопка
                  // на inverseSurface была бы нечитаема.
                  AppTapRegion(
                    semanticLabel: actionLabel,
                    onTap: () {
                      overlay.close();
                      onAction?.call();
                    },
                    // Тап-цель действия — не ниже контракта 48dp (22.30).
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        widthFactor: 1.0,
                        heightFactor: 1.0,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          child: AppText(
                            actionLabel,
                            style: theme.textTheme.bodyMedium.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
