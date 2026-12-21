// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_tooltip.dart';

/// Icon-only кнопка. [tooltip] обязателен — единственный текстовый канал
/// для icon-only действия (touch target ≥48dp).
///
/// Экраны: все экраны — trailing-действия тайлов (edit/delete/archive),
/// очистка поиска, действия app bar, закрытие sheets.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.variant = AppButtonVariant.text,
    this.pending = false,
    this.pendingLabel = 'Выполняется',
    this.showVisualTooltip = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool pending;

  /// Семантический статус pending — переопределяется feature (l10n).
  final String pendingLabel;

  /// Визуальная hover-плашка тултипа; семантическая подсказка остаётся
  /// всегда. false — для очевидных действий (кнопка «назад», 22.11).
  final bool showVisualTooltip;

  @override
  Widget build(BuildContext context) {
    final callback = (onPressed == null || pending) ? null : onPressed;
    final scheme = AppTheme.of(context).colorScheme;
    final spinner = SizedBox(
      height: 18,
      width: 18,
      child: CircularProgressIndicator(strokeWidth: 2, color: scheme.primary),
    );
    final effectiveIcon = pending ? spinner : Icon(icon);
    final button = IconButton(
      icon: effectiveIcon,
      onPressed: callback,
      variance: switch (variant) {
        AppButtonVariant.filled => ButtonVariance.primary,
        AppButtonVariant.tonal => ButtonVariance.secondary,
        AppButtonVariant.outlined => ButtonVariance.outline,
        AppButtonVariant.destructive => ButtonVariance.destructive,
        AppButtonVariant.text => ButtonVariance.ghost,
      },
    );
    // shadcn IconButton не умеет `tooltip:` — uikit-tooltip с семантикой.
    // Хит-зона — не ниже контракта 48×48dp (22.30); дефолт shadcn 45dp.
    return AppShadcnLocalTheme(
      child: Semantics(
        label: tooltip,
        button: true,
        enabled: callback != null,
        value: pending ? pendingLabel : null,
        child: AppTooltip(
          message: tooltip,
          visual: showVisualTooltip,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: button,
          ),
        ),
      ),
    );
  }
}
