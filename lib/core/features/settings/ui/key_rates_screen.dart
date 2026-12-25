import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/settings/ui/key_rates_view_model.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_breadcrumbs.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_date_picker_field.dart';
import 'package:finanseapp/uikit/app_dialog.dart';
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_empty_state.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_list_tile.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_skeleton.dart';
import 'package:finanseapp/uikit/app_snack_bar.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_text_field.dart';
import 'package:finanseapp/uikit/app_top_app_bar.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

LocalDate _monthStart(LocalDate date) => LocalDate(date.year, date.month, 1);

String _monthLabel(
  BuildContext context,
  LocalDate date, {
  bool capitalize = true,
}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final formatted = DateFormat(
    'LLLL yyyy',
    locale,
  ).format(date.toUtcDateTime());
  if (!capitalize || formatted.isEmpty) return formatted;
  return formatted[0].toUpperCase() + formatted.substring(1);
}

/// Ключевые ставки ЦБ РФ (26.7): просмотр загруженных/ручных ставок и их
/// правка (например, если загрузка с сайта ЦБ не удалась).
class KeyRatesScreen extends StatefulWidget {
  const KeyRatesScreen({super.key, required this.viewModel});

  final KeyRatesViewModel viewModel;

  @override
  State<KeyRatesScreen> createState() => _KeyRatesScreenState();
}

class _KeyRatesScreenState extends State<KeyRatesScreen> {
  late KeyRatesViewModel _viewModel = widget.viewModel;

  @override
  void initState() {
    super.initState();
    unawaited(_viewModel.init());
  }

  @override
  void didUpdateWidget(covariant KeyRatesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      oldWidget.viewModel.dispose();
      _viewModel = widget.viewModel;
      unawaited(_viewModel.init());
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openDialog({CbrKeyRate? rate}) async {
    final l10n = AppLocalizations.of(context);
    final saved = await showAppDialog<bool>(
      context: context,
      builder: (_) => _KeyRateDialog(
        viewModel: _viewModel,
        initial: rate,
        today: LocalDate.fromDateTime(DateTime.now()),
      ),
    );
    if (saved == true && mounted) {
      showAppSnackBar(context, message: l10n.keyRatesSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      appBar: AppTopAppBar(
        title: l10n.keyRatesTitle,
        breadcrumbs: [
          AppBreadcrumbItem(
            label: l10n.navMore,
            onTap: () => context.go(AppRoutes.more),
          ),
          AppBreadcrumbItem(
            label: l10n.currenciesTitle,
            onTap: () => context.go(AppRoutes.currencies),
          ),
          AppBreadcrumbItem(label: l10n.keyRatesTitle),
        ],
      ),
      body: SignalBuilder(
        builder: (context) {
          final state = _viewModel.state.value;
          return switch (state) {
            ViewLoading() => Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    const AppSkeleton(width: double.infinity, height: 56),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
            ),
            ViewError() => AppErrorState(
              title: l10n.errorStateTitle,
              message: l10n.errorStateMessage,
              errorLabel: l10n.errorLabel,
              retryLabel: l10n.retry,
              onRetry: () => unawaited(_viewModel.refresh(force: true)),
            ),
            ViewData(:final value) => _list(context, l10n, value),
          };
        },
      ),
    );
  }

  Widget _list(
    BuildContext context,
    AppLocalizations l10n,
    List<CbrKeyRate> rates,
  ) {
    final hasMore = _viewModel.hasMore.value;
    final loadingMore = _viewModel.loadingMore.value;
    return AppListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: AppText(
            l10n.keyRatesExplanation,
            style: AppTheme.of(context).textTheme.bodyMedium.copyWith(
              color: AppTheme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (rates.isEmpty)
          AppEmptyState(
            icon: shadcn.LucideIcons.percent,
            title: l10n.keyRatesEmptyTitle,
            message: l10n.keyRatesEmptyMessage,
          )
        else
          for (var i = 0; i < rates.length; i++) ...[
            AppListTile(
              key: ValueKey(rates[i].id),
              title: _monthLabel(context, rates[i].date),
              subtitle: rates[i].source == ExchangeRateSource.manual
                  ? l10n.keyRatesSourceManual
                  : l10n.ratesHistorySourceCbr,
              leading: const AppIcon(shadcn.LucideIcons.percent),
              trailing: AppText(
                l10n.keyRatesPercentValue(
                  formatKeyRatePercent(rates[i].ratePercent),
                ),
                style: AppTheme.of(context).textTheme.titleSmall.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              onTap: () => unawaited(_openDialog(rate: rates[i])),
            ),
            if (i < rates.length - 1)
              const AppDivider(indent: AppSpacing.md, endIndent: AppSpacing.md),
          ],
        if (hasMore)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              0,
            ),
            child: AppButton(
              label: l10n.keyRatesLoadMore,
              variant: AppButtonVariant.tonal,
              expanded: true,
              pending: loadingMore,
              pendingLabel: l10n.keyRatesLoadMorePending,
              onPressed: loadingMore ? null : () => unawaited(_loadMore()),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton(
            label: l10n.keyRatesAdd,
            variant: AppButtonVariant.tonal,
            icon: shadcn.LucideIcons.plus,
            expanded: true,
            onPressed: () => unawaited(_openDialog()),
          ),
        ),
      ],
    );
  }

  Future<void> _loadMore() async {
    try {
      await _viewModel.loadMore();
    } on Exception {
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: AppLocalizations.of(context).errorStateMessage,
        isError: true,
      );
    }
  }
}

class _KeyRateDialog extends StatefulWidget {
  const _KeyRateDialog({
    required this.viewModel,
    required this.today,
    this.initial,
  });

  final KeyRatesViewModel viewModel;
  final LocalDate today;
  final CbrKeyRate? initial;

  @override
  State<_KeyRateDialog> createState() => _KeyRateDialogState();
}

class _KeyRateDialogState extends State<_KeyRateDialog> {
  late LocalDate _date = _monthStart(widget.initial?.date ?? widget.today);
  late final TextEditingController _rateController = TextEditingController(
    text: widget.initial == null
        ? ''
        : formatKeyRatePercent(widget.initial!.ratePercent),
  );
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final rate = _parseRate(_rateController.text);
    if (rate == null || rate <= Decimal.zero) {
      setState(() => _error = l10n.keyRatesRateInvalid);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final result = await widget.viewModel.saveManual(_date, rate);
    if (!mounted) return;
    if (result is Failure<void>) {
      setState(() {
        _saving = false;
        _error = result.error.fieldErrors['rate'] == 'validationRatePositive'
            ? l10n.keyRatesRateInvalid
            : l10n.errorStateMessage;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  static Decimal? _parseRate(String raw) =>
      Decimal.tryParse(raw.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final edit = widget.initial != null;
    final monthLabel = _monthLabel(context, _date);
    final title = edit
        ? l10n.keyRatesEditTitle(_monthLabel(context, _date, capitalize: false))
        : l10n.keyRatesAddTitle;
    return PopScope(
      canPop: !_saving,
      child: AppDialog(
        title: AppText(title),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppDatePickerField(
              label: l10n.keyRatesDateLabel,
              valueText: monthLabel,
              firstDate: DateTime(2013),
              lastDate: DateTime(widget.today.year + 1, 12, 31),
              enabled: !edit,
              onChanged: (value) => setState(
                () => _date = _monthStart(LocalDate.fromDateTime(value)),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.keyRatesRateLabel,
              controller: _rateController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              errorText: _error,
              autofocus: true,
            ),
          ],
        ),
        actions: [
          AppButton(
            label: l10n.commonCancel,
            variant: AppButtonVariant.text,
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
          ),
          AppButton(
            label: l10n.commonSave,
            pending: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
