// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_entity_color.dart';
import 'package:finanseapp/uikit/app_dialog.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Поле выбора цвета сущности (категория/банк/брокер): превью-свотч и hex,
/// палитра shadcn `ColorPicker` в диалоге. Результат — `#RRGGBB`.
///
/// Экраны: CategoryForm, CategoriesScreen (редактирование), SubgroupsScreen
/// (создание и редактирование).
class AppColorPicker extends StatelessWidget {
  const AppColorPicker({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String? value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final selected = await showAppDialog<String>(
      context: context,
      builder: (_) => _ColorPickerDialog(
        title: label,
        initial: resolveEntityColor(context, value),
        persistUnchanged: parseEntityHexColor(value) != null,
        defaultHint: l10n.colorDefault,
      ),
    );
    if (selected != null) onChanged(selected);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final color = resolveEntityColor(context, value);
    final explicitHex = parseEntityHexColor(value) != null;
    final hex = explicitHex ? colorToHex(color).toUpperCase() : null;
    final previewText = hex ?? AppLocalizations.of(context).colorDefault;
    return AppShadcnLocalTheme(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppText(label, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.labelGap),
          Semantics(
            button: true,
            enabled: enabled,
            label: '$label, $previewText',
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.controlHeight,
              ),
              child: Clickable(
                onPressed: enabled ? () => _pick(context) : null,
                padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
                  EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                ),
                decoration: WidgetStatePropertyAll<Decoration>(
                  BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(
                      alpha: 0.4,
                    ),
                    border: Border.all(color: scheme.outline),
                    borderRadius: AppRadii.input,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.outline),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppText(
                        previewText,
                        style: theme.textTheme.bodyLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronsUpDown,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorPickerDialog extends StatefulWidget {
  const _ColorPickerDialog({
    required this.title,
    required this.initial,
    required this.persistUnchanged,
    required this.defaultHint,
  });

  final String title;
  final Color initial;
  final bool persistUnchanged;
  final String defaultHint;

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late ColorDerivative _selected = ColorDerivative.fromColor(widget.initial);
  bool _changed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final color = _selected.toColor();
    final hex = colorToHex(color).toUpperCase();
    final showDefault = !widget.persistUnchanged && !_changed;
    return AppDialog(
      title: AppText(widget.title),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.outline),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppText(
                showDefault ? widget.defaultHint : hex,
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: SizedBox(
              width: 240,
              child: ColorPicker(
                value: _selected,
                showAlpha: false,
                showHistoryButton: false,
                onChanged: (value) => setState(() {
                  _selected = value;
                  _changed = true;
                }),
              ),
            ),
          ),
        ],
      ),
      actions: [
        AppButton(
          label: l10n.commonCancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: l10n.commonDone,
          onPressed: () =>
              Navigator.of(context)
                  .pop(widget.persistUnchanged || _changed ? hex : null),
        ),
      ],
    );
  }
}
