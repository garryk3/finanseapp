import 'dart:async';

import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_entry.dart';
import 'package:finanseapp/core/features/cashflow/logic/cashflow_calculator.dart';
import 'package:finanseapp/core/features/cashflow/ui/cashflow_view_model.dart';
import 'package:finanseapp/core/features/cashflow/ui/operations_tabs.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/core/presentation/money_formatter.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_date_header.dart';
import 'package:finanseapp/uikit/app_dialog.dart';
import 'package:finanseapp/uikit/app_empty_state.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/core/domain/common/date_range.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_date_picker_field.dart';
import 'package:finanseapp/uikit/app_floating_action_button.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_operation_list_tile.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_search_field.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_skeleton.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_cashflow_summary.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Журнал доходов и расходов (7.1).
class CashflowScreen extends StatefulWidget {
  const CashflowScreen({
    super.key,
    required this.viewModel,
    required this.onTabChanged,
  });

  final CashflowViewModel viewModel;
  final ValueChanged<String> onTabChanged;

  @override
  State<CashflowScreen> createState() => _CashflowScreenState();
}

class _CashflowScreenState extends State<CashflowScreen> {
  late CashflowViewModel _viewModel = widget.viewModel;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.init();
  }

  @override
  void didUpdateWidget(covariant CashflowScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      oldWidget.viewModel.dispose();
      _search.clear();
      _viewModel = widget.viewModel..init();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _search.clear();
    FocusScope.of(context).unfocus();
    _viewModel.resetFilters();
  }

  Future<void> _openAdvancedFilters() async {
    final l10n = AppLocalizations.of(context);
    await showAppDialog<void>(
      context: context,
      builder: (context) => AppDialog(
        title: AppText(l10n.cashflowFilters),
        scrollable: true,
        content: SignalBuilder(
          builder: (context) {
            final vm = _viewModel;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSelect<int>(
                  label: l10n.cashflowCategoryLabel,
                  value: vm.categoryId.value,
                  hint: l10n.cashflowAllCategories,
                  items: [
                    for (final category in vm.categories.value)
                      AppSelectItem(value: category.id, label: category.name),
                  ],
                  onChanged: (value) => vm.setCategory(value),
                ),
                AppSelect<int>(
                  label: l10n.cashflowPropertyLabel,
                  value: vm.propertyId.value,
                  hint: l10n.cashflowAllProperties,
                  items: [
                    for (final property in vm.properties.value)
                      AppSelectItem(value: property.id, label: property.name),
                  ],
                  searchable: true,
                  onChanged: (value) => vm.setProperty(value),
                ),
                const SizedBox(height: AppSpacing.md),
                AppSelect<int>(
                  label: l10n.cashflowAccountLabel,
                  value: vm.accountId.value,
                  hint: l10n.cashflowAllAccounts,
                  items: [
                    for (final account in vm.accounts.value)
                      AppSelectItem(
                        value: account.id,
                        label: account.name,
                        subtitle: account.currencyCode,
                      ),
                  ],
                  searchable: true,
                  onChanged: (value) => vm.setAccount(value),
                ),
                const SizedBox(height: AppSpacing.md),
                AppSelect<String>(
                  label: l10n.cashflowCurrencyLabel,
                  value: vm.currencyCode.value,
                  hint: l10n.cashflowAllCurrencies,
                  items: [
                    for (final code in vm.currencies.value.keys)
                      AppSelectItem(value: code, label: code),
                  ],
                  onChanged: (value) => vm.setCurrency(value),
                ),
              ],
            );
          },
        ),
        actions: [
          AppButton(
            label: l10n.commonDone,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  /// Календарь произвольного периода (22.15): два поля даты в диалоге;
  /// «Готово» недоступно при начале позже конца.
  Future<void> _openCustomPeriod() async {
    final l10n = AppLocalizations.of(context);
    final vm = _viewModel;
    final today = DateTime.now();
    var start =
        vm.customRange.value?.start.toUtcDateTime() ??
        DateTime(today.year, today.month, 1);
    var end = vm.customRange.value?.end.toUtcDateTime() ?? today;
    final formatter = const DateFormatter();
    final range = await showAppDialog<DateRange>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final invalid = start.isAfter(end);
          return AppDialog(
            title: AppText(l10n.cashflowPeriodCustom),
            scrollable: true,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppDatePickerField(
                  label: l10n.cashflowPeriodStart,
                  valueText: formatter.format(LocalDate.fromDateTime(start)),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  errorText: invalid ? l10n.cashflowPeriodInvalid : null,
                  onChanged: (value) => setState(() => start = value),
                ),
                const SizedBox(height: AppSpacing.md),
                AppDatePickerField(
                  label: l10n.cashflowPeriodEnd,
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
    if (!mounted || range == null) return;
    vm.setCustomPeriod(range);
  }

  static String _customPeriodLabel(
    AppLocalizations l10n,
    CashflowViewModel vm,
  ) {
    final range = vm.customRange.value;
    if (range == null) return l10n.cashflowPeriodCustom;
    const formatter = DateFormatter();
    return '${l10n.cashflowPeriodCustom}: '
        '${formatter.format(range.start)}–${formatter.format(range.end)}';
  }

  Future<void> _add() async {
    final saved = await context.push<bool>(AppRoutes.cashflowNew);
    if (!mounted || saved != true) return;
    _viewModel.reload();
  }

  Future<void> _open(int id) async {
    await context.push(AppRoutes.cashflowDetailsPath(id));
    if (!mounted) return;
    _viewModel.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      title: l10n.navOperations,
      floatingActionButton: AppFloatingActionButton(
        icon: shadcn.LucideIcons.plus,
        tooltip: l10n.cashflowAdd,
        onPressed: _add,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding(
                MediaQuery.sizeOf(context).width,
              ),
              vertical: AppSpacing.sm,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.formMaxWidth,
                ),
                child: OperationsTabs(
                  current: 'cashflow',
                  onChanged: widget.onTabChanged,
                ),
              ),
            ),
          ),
          SignalBuilder(
            builder: (context) {
              final vm = _viewModel;
              final state = vm.state.value;
              if (state is! ViewData<List<CashflowEntry>> ||
                  (state.value.isEmpty && !vm.filtersActive)) {
                return const SizedBox.shrink();
              }
              final listEmpty = state.value.isEmpty;
              final advancedCount =
                  (vm.categoryId.value == null ? 0 : 1) +
                  (vm.accountId.value == null ? 0 : 1) +
                  (vm.currencyCode.value == null ? 0 : 1) +
                  (vm.propertyId.value == null ? 0 : 1);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppSearchField(
                      controller: _search,
                      label: l10n.cashflowSearchLabel,
                      hint: l10n.cashflowSearchHint,
                      onChanged: vm.setQuery,
                      onClear: () => vm.setQuery(''),
                      clearTooltip: l10n.cashflowSearchClear,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // Селекты вместо кнопок-чипов (22.15): два поля в ряд
                    // без горизонтального скролла; период — с календарём
                    // произвольного диапазона.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppSelect<CashflowKind?>(
                            label: l10n.cashflowFilterKindLabel,
                            value: vm.kind.value,
                            hint: l10n.cashflowFilterAll,
                            items: [
                              AppSelectItem<CashflowKind?>(
                                value: null,
                                label: l10n.cashflowFilterAll,
                              ),
                              AppSelectItem<CashflowKind?>(
                                value: CashflowKind.income,
                                label: l10n.cashflowIncome,
                              ),
                              AppSelectItem<CashflowKind?>(
                                value: CashflowKind.expense,
                                label: l10n.cashflowExpense,
                              ),
                            ],
                            onChanged: vm.setKind,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppSelect<CashflowJournalPeriod>(
                            label: l10n.cashflowFilterPeriodLabel,
                            value: vm.period.value,
                            hint: l10n.cashflowPeriodAll,
                            items: [
                              AppSelectItem<CashflowJournalPeriod>(
                                value: CashflowJournalPeriod.month,
                                label: l10n.cashflowPeriodMonth,
                              ),
                              AppSelectItem<CashflowJournalPeriod>(
                                value: CashflowJournalPeriod.year,
                                label: l10n.cashflowPeriodYear,
                              ),
                              AppSelectItem<CashflowJournalPeriod>(
                                value: CashflowJournalPeriod.all,
                                label: l10n.cashflowPeriodAll,
                              ),
                              AppSelectItem<CashflowJournalPeriod>(
                                value: CashflowJournalPeriod.custom,
                                label: _customPeriodLabel(l10n, vm),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == CashflowJournalPeriod.custom) {
                                _openCustomPeriod();
                              } else {
                                vm.setPeriod(value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: AppButton(
                              label: advancedCount == 0
                                  ? l10n.cashflowFilters
                                  : l10n.cashflowFiltersWithCount(
                                      advancedCount,
                                    ),
                              variant: AppButtonVariant.text,
                              onPressed: _openAdvancedFilters,
                            ),
                          ),
                        ),
                        if (vm.filtersActive && !listEmpty)
                          AppButton(
                            label: l10n.cashflowResetFilters,
                            variant: AppButtonVariant.text,
                            onPressed: _resetFilters,
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: SignalBuilder(
              builder: (context) {
                final vm = _viewModel;
                return switch (vm.state.value) {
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
                    onRetry: vm.init,
                  ),
                  ViewData(:final value) =>
                    value.isEmpty
                        ? AppListView(
                            children: [
                              if (vm.filtersActive)
                                AppEmptyState(
                                  icon: shadcn.LucideIcons.searchX,
                                  title: l10n.cashflowFilteredEmptyTitle,
                                  message: l10n.cashflowFilteredEmptyMessage,
                                  actionLabel: l10n.cashflowResetFilters,
                                  onAction: _resetFilters,
                                )
                              else
                                AppEmptyState(
                                  icon: shadcn.LucideIcons.receiptText,
                                  title: l10n.cashflowEmptyTitle,
                                  message: l10n.cashflowEmptyMessage,
                                  actionLabel: l10n.cashflowAdd,
                                  onAction: _add,
                                ),
                            ],
                          )
                        : _journal(context, l10n, vm, value),
                };
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _journal(
    BuildContext context,
    AppLocalizations l10n,
    CashflowViewModel vm,
    List<CashflowEntry> entries,
  ) {
    final totals = CashflowCalculator.totals(entries);
    final items = <Object>[];
    LocalDate? lastDate;
    for (final entry in entries) {
      if (lastDate != entry.occurredOn) {
        items.add(entry.occurredOn);
        lastDate = entry.occurredOn;
      }
      items.add(entry);
    }
    return AppListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AppCashflowSummary(
              incomeText: _rub(totals.income),
              expenseText: _rub(totals.expense),
              netText: _rub(totals.net),
              periodLabel:
                  '${l10n.cashflowSummaryInRub} · '
                  '${switch (vm.period.value) {
                    CashflowJournalPeriod.month => l10n.cashflowPeriodMonth,
                    CashflowJournalPeriod.year => l10n.cashflowPeriodYear,
                    CashflowJournalPeriod.all => l10n.cashflowPeriodAll,
                    CashflowJournalPeriod.custom => _customPeriodLabel(l10n, vm),
                  }}',
              incomeLabel: l10n.cashflowTotalsIncome,
              expenseLabel: l10n.cashflowTotalsExpense,
              netLabel: l10n.cashflowTotalsNet,
            ),
          );
        }
        final item = items[index - 1];
        if (item is LocalDate) {
          return AppDateHeader(const DateFormatter().format(item));
        }
        final entry = item as CashflowEntry;
        final income = entry.kind == CashflowKind.income;
        return AppOperationListTile(
          key: ValueKey(entry.id),
          title: vm.categoryName(entry.categoryId),
          typeLabel: income ? l10n.cashflowIncome : l10n.cashflowExpense,
          icon: income
              ? shadcn.LucideIcons.arrowDownLeft
              : shadcn.LucideIcons.arrowUpRight,
          amountText: '${income ? '+' : '−'}${vm.formatAmount(entry)}',
          dateText: '',
          tone: income ? AppMoneyTone.income : AppMoneyTone.expense,
          comment: entry.comment,
          onTap: () => _open(entry.id),
        );
      },
    );
  }

  static String _rub(Money money) => const MoneyFormatter().format(
    money,
    const Currency(
      code: 'RUB',
      name: 'Рубль',
      fractionDigits: 2,
      isPreset: true,
      isEnabled: true,
    ),
  );
}
