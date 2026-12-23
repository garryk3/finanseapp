// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Поле выбора даты: read-only инпут с иконкой календаря, открывает shadcn
/// date picker (RU-локаль из MaterialApp). Возвращает DateTime без
/// бизнес-конвертации — ViewModel преобразует LocalDate (inputs.md §2).
///
/// Отображаемое значение — [valueText] (подпись приходит готовой из feature,
/// K1: сигнатура без DateTime value — поле показывает placeholder, пока
/// значение не выбрано). Диапазон [firstDate]..[lastDate] кладётся в
/// `stateBuilder` календаря (вне диапазона даты disabled).
///
/// Экраны: TransactionForm, TransferForm, CashflowForm (дата операции),
/// ValuationForm (дата оценки), GoalForm (targetDate), фильтры периода
/// Аналитики.
class AppDatePickerField extends StatelessWidget {
  const AppDatePickerField({
    super.key,
    required this.label,
    required this.valueText,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.errorText,
    this.helperText,
    this.enabled = true,
  });

  final String label, valueText;
  final DateTime firstDate, lastDate;
  final ValueChanged<DateTime> onChanged;
  final String? errorText, helperText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final textTheme = theme.textTheme;
    final below = errorText ?? helperText;
    return AppShadcnLocalTheme(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppText(label, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.labelGap),
          // Компактный триггер 32dp (24.2): дефолтная обвязка OutlineButton
          // в shadcn-пикере даёт ~42dp; вертикальный padding xxs — вровень
          // с остальными контролами полей, а внешняя высота фиксирует
          // controlHeight при любом line-height.
          SizedBox(
            height: AppSpacing.controlHeight,
            child: ComponentTheme<OutlineButtonTheme>(
              data: OutlineButtonTheme(
                padding: (context, states, resolved) => EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
              ),
              child: DatePicker(
                value: null,
                enabled: enabled,
                placeholder: AppText(
                  valueText,
                  style: textTheme.bodyLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                stateBuilder: (DateTime date) =>
                    (date.isBefore(firstDate) || date.isAfter(lastDate))
                    ? DateState.disabled
                    : DateState.enabled,
                onChanged: (DateTime? picked) {
                  if (picked != null) onChanged(picked);
                },
              ),
            ),
          ),
          if (below != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            AppText(
              below,
              style: errorText == null
                  ? textTheme.bodySmall
                  : textTheme.bodySmall.copyWith(
                      color: theme.colorScheme.error,
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
