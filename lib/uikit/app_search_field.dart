// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:flutter/services.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_tooltip.dart';

/// Поле поиска с иконкой поиска и кнопкой очистки (высота 40dp, ширина
/// кнопки очистки ≥48dp, этап 23.5).
/// Видимость clear-кнопки синхронизируется с controller; дефолтный clear
/// дополнительно сообщает feature пустое значение через [onChanged].
///
/// Экраны: фильтры журналов и справочников — Операции (query), Активы
/// (query), Аудит (query), длинные списки в bottom sheets.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.onChanged,
    this.onClear,
    this.enabled = true,
    this.clearTooltip = 'Очистить',
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool enabled;

  /// Tooltip кнопки очистки — переопределяется feature (l10n).
  final String clearTooltip;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    return AppShadcnLocalTheme(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppText(widget.label, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.labelGap),
          // Компактная высота поля 40dp (23.5) — вровень с селектами и
          // остальными фильтрами.
          SizedBox(
            height: AppSpacing.controlHeight,
            child: TextField(
              // См. AppTextField: ключ по контроллеру защищает от
              // `onChanged` из shadcn-`didUpdateWidget` во время build.
              key: ObjectKey(widget.controller),
              // Единый радиус полей форм (22.41) — как у селектов.
              borderRadius: AppRadii.input,
              controller: widget.controller,
              onChanged: widget.onChanged,
              enabled: widget.enabled,
              textInputAction: TextInputAction.search,
              hintText: widget.hint,
              // Компактный padding (23.5): при масштабе 1.25 и тексте 1.3
              // дефолтный densityGap не помещался в высоту 40dp.
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              features: <InputFeature>[
                InputLeadingFeature(const Icon(LucideIcons.search)),
                if (widget.controller.text.isNotEmpty)
                  InputTrailingFeature(
                    Semantics(
                      label: widget.clearTooltip,
                      button: true,
                      // Фирменная плашка AppTooltip (22.65): сырой shadcn
                      // Tooltip рисовал голый текст без фона.
                      child: AppTooltip(
                        message: widget.clearTooltip,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: AppSpacing.minTouchTarget,
                            minHeight: AppSpacing.controlHeight,
                          ),
                          child: Center(
                            child: IconButton(
                              icon: const Icon(LucideIcons.x),
                              variance: ButtonVariance.ghost,
                              density: ButtonDensity.compact,
                              onPressed: () {
                                widget.controller.clear();
                                widget.onChanged?.call('');
                                widget.onClear?.call();
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
