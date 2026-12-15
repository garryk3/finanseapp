// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';

/// Варианты кнопки: filled — только главный Save/Create; tonal — вторичные
/// (backup/update); text — навигационные; destructive — только delete/replace.
enum AppButtonVariant { filled, tonal, outlined, text, destructive }

/// Кнопка приложения. [pending] сохраняет ширину, показывает spinner
/// и семантику «Выполняется», блокирует повторный callback (DESIGN.md §5).
///
/// Экраны: все экраны — Save/Create в формах, backup-действия Настроек,
/// «Проверить обновление», Retry в error-состояниях, delete/destructive.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.filled,
    this.pending = false,
    this.expanded = false,
    this.semanticLabel,
    this.pendingLabel = 'Выполняется',
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool pending, expanded;
  final String? semanticLabel;

  /// Семантический статус pending — переопределяется feature (l10n).
  final String pendingLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    final callback = (onPressed == null || pending) ? null : onPressed;
    final labelContent = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Flexible(child: Text(label)),
            ],
          );
    // Pending сохраняет ширину: label остаётся невидимым фоном, поверх —
    // спиннер (foundations.md §4: без layout shift).
    final content = Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Opacity(opacity: pending ? 0 : 1, child: labelContent),
        if (pending)
          SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: switch (variant) {
                AppButtonVariant.filled => scheme.onPrimary,
                AppButtonVariant.destructive => scheme.onError,
                _ => scheme.primary,
              },
            ),
          ),
      ],
    );
    final button = switch (variant) {
      AppButtonVariant.filled => PrimaryButton(
        onPressed: callback,
        child: content,
      ),
      AppButtonVariant.tonal => Button.secondary(
        onPressed: callback,
        // В 22.4 tonal ушёл на shadcn `SecondaryButton` (нейтральный
        // `secondary` ≈ фон карточки) и перестал отличаться от `outlined`
        // (22.9). Возвращаем заливку тональной кнопки из семантических
        // токенов M3: secondaryContainer/onSecondaryContainer.
        style: ButtonStyle.secondary()
            .withBackgroundColor(
              color: scheme.secondaryContainer,
              hoverColor: Color.alphaBlend(
                scheme.onSecondaryContainer.withValues(alpha: 0.08),
                scheme.secondaryContainer,
              ),
              focusColor: Color.alphaBlend(
                scheme.onSecondaryContainer.withValues(alpha: 0.12),
                scheme.secondaryContainer,
              ),
              disabledColor: scheme.surfaceContainerHighest,
            )
            .withForegroundColor(
              color: scheme.onSecondaryContainer,
              disabledColor: scheme.onSurfaceVariant,
            ),
        child: content,
      ),
      AppButtonVariant.outlined => OutlineButton(
        onPressed: callback,
        child: content,
      ),
      AppButtonVariant.text => TextButton(onPressed: callback, child: content),
      AppButtonVariant.destructive => DestructiveButton(
        onPressed: callback,
        child: content,
      ),
    };
    // Высота — не ниже контракта 48dp (22.30): дефолт shadcn ~38dp.
    final wrapped = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: expanded
          ? SizedBox(width: double.infinity, child: button)
          : button,
    );
    return AppShadcnLocalTheme(
      child: Semantics(
        label: semanticLabel ?? label,
        button: true,
        enabled: callback != null,
        value: pending ? pendingLabel : null,
        child: wrapped,
      ),
    );
  }
}
