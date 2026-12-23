// ignore_for_file: type=lint
// uikit: единственное место, где разрешены сырые Material-виджеты
// (см. AGENTS.md «Сырые Material-виджеты», CI-гейты).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:finanseapp/app/theme/app_shadcn_theme.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_dialog.dart';
import 'package:finanseapp/uikit/app_text.dart';

/// Какой пресет выбран в диалоге периода (22.80): экранам с пресетами
/// важно отличить «Всё время»/«Месяц»/«Год» от произвольного диапазона,
/// даже если диапазон совпал с сегодняшним днём.
enum AppPeriodPreset { month, year, all, custom }

/// Результат выбора периода: диапазон + выбранный пресет.
final class AppPeriodSelection {
  const AppPeriodSelection({required this.range, required this.preset});

  final DateRange range;
  final AppPeriodPreset preset;
}

/// Поле выбора периода (22.37): показывает точный интервал
/// «дата–дата» отображаемых данных (без словесных подписей вида
/// «Произвольный период»); по тапу открывает диалог с календарём
/// диапазона и кнопками пресетов «Месяц» / «Год» / «Всё время».
///
/// Конец каждого пресета — [today]; начало «Всё время» — [earliest]
/// (первая запись в БД), без него — [today]. Произвольный диапазон
/// из календаря сбрасывается выбором любого пресета.
///
/// Экраны: журнал «Доходы и расходы», детализация денежного потока,
/// Аналитика, сравнение активов, денежный поток недвижимости.
class AppPeriodField extends StatelessWidget {
  const AppPeriodField({
    super.key,
    required this.value,
    required this.today,
    this.earliest,
    required this.onChanged,
    this.onSelected,
    this.label,
    this.enabled = true,
  });

  /// Текущий отображаемый интервал.
  final DateRange value;

  /// «Сегодня» — конец всех пресетов.
  final LocalDate today;

  /// Начало пресета «Всё время» (первая запись в БД).
  final LocalDate? earliest;

  final ValueChanged<DateRange> onChanged;

  /// Полный выбор с пресетом (22.80); если задан, заменяет [onChanged].
  final ValueChanged<AppPeriodSelection>? onSelected;

  /// Подпись над полем (как у селектов); null — без подписи.
  final String? label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    const formatter = DateFormatter();
    final text =
        '${formatter.format(value.start)}–${formatter.format(value.end)}';
    final field = ConstrainedBox(
      // Высота фильтра = 32dp, как у остальных компактных контролов (24.2).
      constraints: const BoxConstraints(minHeight: AppSpacing.controlHeight),
      child: Clickable(
        onPressed: enabled ? () => _open(context) : null,
        decoration: WidgetStatePropertyAll<Decoration>(
          BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
            border: Border.all(color: scheme.outline),
            borderRadius: AppRadii.input,
          ),
        ),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: AppText(
                text,
                style: theme.textTheme.bodyLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              LucideIcons.calendarRange,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
    return AppShadcnLocalTheme(
      child: label == null
          ? field
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppText(label!, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.labelGap),
                field,
              ],
            ),
    );
  }

  Future<void> _open(BuildContext context) async {
    // Диалог выравнивается левым краем по полю (22.50): на широком
    // окне центрирование по окну уводило его влево от поля (рейл).
    final box = context.findRenderObject();
    final anchorLeft = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero).dx
        : null;
    final result = await showAppPeriodDialog(
      context,
      value: value,
      today: today,
      earliest: earliest,
      anchorLeft: anchorLeft,
    );
    if (result == null) return;
    final selected = onSelected;
    if (selected != null) {
      selected(result);
    } else {
      onChanged(result.range);
    }
  }
}

/// Диалог выбора периода: календарь диапазона + пресеты (22.37).
/// Возвращает выбранный интервал; отмена — null. Пресет применяется
/// сразу и закрывает диалог.
Future<AppPeriodSelection?> showAppPeriodDialog(
  BuildContext context, {
  required DateRange value,
  required LocalDate today,
  LocalDate? earliest,
  double? anchorLeft,
}) {
  return showAppDialog<AppPeriodSelection>(
    context: context,
    anchorLeft: anchorLeft,
    // Два месяца календаря (280 + 20 + 280 = 580dp) + padding диалога 48.
    maxWidth: 628,
    builder: (context) =>
        _PeriodDialog(value: value, today: today, earliest: earliest),
  );
}

class _PeriodDialog extends StatefulWidget {
  const _PeriodDialog({
    required this.value,
    required this.today,
    this.earliest,
  });

  final DateRange value;
  final LocalDate today;
  final LocalDate? earliest;

  @override
  State<_PeriodDialog> createState() => _PeriodDialogState();
}

class _PeriodDialogState extends State<_PeriodDialog> {
  late DateRange _draft = widget.value;

  DateRange get _monthPreset => DateRange(
    start: LocalDate(widget.today.year, widget.today.month, 1),
    end: widget.today,
  );

  DateRange get _yearPreset =>
      DateRange(start: LocalDate(widget.today.year, 1, 1), end: widget.today);

  DateRange get _allPreset {
    final start = widget.earliest ?? widget.today;
    return DateRange(
      start: start.compareTo(widget.today) > 0 ? widget.today : start,
      end: widget.today,
    );
  }

  void _applyPreset(DateRange range, AppPeriodPreset preset) =>
      Navigator.of(context)
          .pop(AppPeriodSelection(range: range, preset: preset));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const formatter = DateFormatter();
    return AppDialog(
      title: AppText(l10n.periodDialogTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Пресеты: в ряд, пока хватает ширины; на узком диалоге —
          // столбцом на всю ширину, иначе третья кнопка обрезалась (22.79).
          LayoutBuilder(
            builder: (context, constraints) {
              final buttons = <Widget>[
                AppButton(
                  label: l10n.analyticsPeriodMonth,
                  variant: AppButtonVariant.tonal,
                  onPressed: () =>
                      _applyPreset(_monthPreset, AppPeriodPreset.month),
                ),
                AppButton(
                  label: l10n.analyticsPeriodYear,
                  variant: AppButtonVariant.tonal,
                  onPressed: () =>
                      _applyPreset(_yearPreset, AppPeriodPreset.year),
                ),
                AppButton(
                  label: l10n.analyticsPeriodAll,
                  variant: AppButtonVariant.tonal,
                  onPressed: () =>
                      _applyPreset(_allPreset, AppPeriodPreset.all),
                ),
              ];
              if (constraints.maxWidth < 300) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    buttons[0],
                    const SizedBox(height: AppSpacing.xs),
                    buttons[1],
                    const SizedBox(height: AppSpacing.xs),
                    buttons[2],
                  ],
                );
              }
              return Row(
                children: <Widget>[
                  Expanded(child: buttons[0]),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: buttons[1]),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: buttons[2]),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              // Два месяца (580dp) требуют content-ширины не меньше 580;
              // иначе — одна колонка с переключением месяцев и масштабом
              // под доступную ширину (22.79).
              final twoMonths = constraints.maxWidth >= 580;
              final calendar = DatePickerDialog(
                key: ValueKey(
                  '${_draft.start.toIsoString()}|${_draft.end.toIsoString()}',
                ),
                initialViewType: CalendarViewType.date,
                selectionMode: CalendarSelectionMode.range,
                viewMode: twoMonths
                    ? CalendarSelectionMode.range
                    : CalendarSelectionMode.single,
                initialValue: CalendarValue.range(
                  _draft.start.toUtcDateTime(),
                  _draft.end.toUtcDateTime(),
                ),
                onChanged: (value) {
                  if (value == null) return;
                  final range = value.toRange();
                  setState(() {
                    _draft = DateRange(
                      start: LocalDate.fromDateTime(range.start),
                      end: LocalDate.fromDateTime(range.end),
                    );
                  });
                },
              );
              if (twoMonths) return calendar;
              return FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topCenter,
                child: calendar,
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          AppText(
            '${formatter.format(_draft.start)}–${formatter.format(_draft.end)}',
            style: AppTheme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: <Widget>[
        AppButton(
          label: l10n.commonCancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: l10n.commonDone,
          onPressed: () => Navigator.of(context).pop(
            AppPeriodSelection(range: _draft, preset: AppPeriodPreset.custom),
          ),
        ),
      ],
    );
  }
}
