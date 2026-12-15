// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые виджеты каркаса
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:flutter/widgets.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_date_picker_field.dart';
import 'package:finanseapp/uikit/app_dialog.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Общий диалог выбора произвольного диапазона дат (22.18, выделение из
/// 22.15): два поля календаря; начало позже конца — ошибка, «Готово»
/// недоступно. Возвращает выбранный диапазон; отмена — null.
///
/// [initial] — текущее значение (предзаполнение); без него — текущий месяц
/// (начало месяца → сегодня). Диапазон полей ограничен 2000–2100.
Future<DateRange?> showAppDateRangeDialog(
  BuildContext context, {
  DateRange? initial,
}) async {
  final l10n = AppLocalizations.of(context);
  final today = DateTime.now();
  var start =
      initial?.start.toUtcDateTime() ?? DateTime(today.year, today.month, 1);
  var end = initial?.end.toUtcDateTime() ?? today;
  final formatter = const DateFormatter();

  return showAppDialog<DateRange>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final invalid = start.isAfter(end);
        return AppDialog(
          title: AppText(l10n.dateRangeTitle),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDatePickerField(
                label: l10n.dateRangeStart,
                valueText: formatter.format(LocalDate.fromDateTime(start)),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                errorText: invalid ? l10n.dateRangeInvalid : null,
                onChanged: (value) => setState(() => start = value),
              ),
              const SizedBox(height: AppSpacing.md),
              AppDatePickerField(
                label: l10n.dateRangeEnd,
                valueText: formatter.format(LocalDate.fromDateTime(end)),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                onChanged: (value) => setState(() => end = value),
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
              onPressed: invalid
                  ? null
                  : () => Navigator.of(context).pop(
                      DateRange(
                        start: LocalDate.fromDateTime(start),
                        end: LocalDate.fromDateTime(end),
                      ),
                    ),
            ),
          ],
        );
      },
    ),
  );
}
