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
/// Action-варианты (кроме `text`) имеют минимальную визуальную ширину
/// [AppSpacing.buttonMinWidth] (160dp), чтобы Save/Delete/Изменить на разных
/// экранах были близки по размеру; длинная подпись расширяет кнопку.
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

  /// Компактный вертикальный padding (25.2): на мобильной платформе
  /// shadcn масштабирует дефолтные 8dp до 10dp сверху/снизу, и внутри
  /// визуальной высоты 32dp текст обрезается. Горизонтальный отступ остаётся
  /// единым для всех вариантов, вертикальный — 0: высоту задаёт SizedBox.
  static const EdgeInsetsGeometry _compactPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
    vertical: 0,
  );

  static EdgeInsetsGeometry _compactButtonPadding(
    BuildContext context,
    Set<WidgetState> states,
    EdgeInsetsGeometry defaultValue,
  ) => _compactPadding;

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
      AppButtonVariant.filled => ComponentTheme<PrimaryButtonTheme>(
        data: PrimaryButtonTheme(padding: _compactButtonPadding),
        child: PrimaryButton(onPressed: callback, child: content),
      ),
      // Tonal остаётся на shadcn `Button.secondary`: заливка из семантических
      // токенов M3 (secondaryContainer/onSecondaryContainer), отличается от
      // outlined (22.9). Padding переопределён, чтобы не обрезать подпись.
      AppButtonVariant.tonal => Button.secondary(
        onPressed: callback,
        style: ButtonStyle.secondary()
            .withPadding(padding: _compactPadding)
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
      AppButtonVariant.outlined => ComponentTheme<OutlineButtonTheme>(
        data: OutlineButtonTheme(padding: _compactButtonPadding),
        child: OutlineButton(onPressed: callback, child: content),
      ),
      AppButtonVariant.text => ComponentTheme<TextButtonTheme>(
        data: TextButtonTheme(padding: _compactButtonPadding),
        child: TextButton(onPressed: callback, child: content),
      ),
      AppButtonVariant.destructive => ComponentTheme<DestructiveButtonTheme>(
        data: DestructiveButtonTheme(padding: _compactButtonPadding),
        child: DestructiveButton(onPressed: callback, child: content),
      ),
    };
    // Компактная визуальная кнопка 32dp (24.2) внутри хит-зоны 48dp
    // (22.30): тап по верхней/нижней полосе тоже срабатывает, а standalone
    // цель остаётся ≥48dp. Экранные панели/формы берут тот же размер.
    // 24.1.1: action-кнопки получают общую минимальную ширину, чтобы
    // «Сохранить»/«Удалить»/«Изменить» на разных экранах были близки по
    // размеру; длинная подпись может расширить кнопку сверх минимума.
    // Text-навигация остаётся по содержимому. 24.15: в tight-контекстах
    // (Column stretch, Expanded, список) кнопка снова заполняет ширину,
    // как до 24.2; в свободных Row/Wrap остаётся intrinsic ≥ buttonMinWidth.
    return AppShadcnLocalTheme(
      child: Semantics(
        label: semanticLabel ?? label,
        button: true,
        enabled: callback != null,
        value: pending ? pendingLabel : null,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fillWidth =
                (expanded || constraints.hasTightWidth) &&
                constraints.hasBoundedWidth;
            final visual = fillWidth
                ? SizedBox(
                    width: double.infinity,
                    height: AppSpacing.compactButtonHeight,
                    child: button,
                  )
                : ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: variant == AppButtonVariant.text
                          ? 0
                          : AppSpacing.buttonMinWidth,
                    ),
                    child: SizedBox(
                      height: AppSpacing.compactButtonHeight,
                      child: button,
                    ),
                  );
            final wrapped = GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: callback,
              child: SizedBox(
                height: AppSpacing.minTouchTarget,
                child: fillWidth
                    ? Center(child: visual)
                    : Center(widthFactor: 1, child: visual),
              ),
            );
            return wrapped;
          },
        ),
      ),
    );
  }
}
