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
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_entity_color.dart';
import 'package:finanseapp/uikit/app_empty_state.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_chip.dart';
import 'package:finanseapp/uikit/app_filter_field.dart';
import 'package:finanseapp/uikit/app_period_field.dart';
import 'package:finanseapp/uikit/app_floating_action_button.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_operation_list_tile.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_scroll_aware_header.dart';
import 'package:finanseapp/uikit/app_search_field.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_skeleton.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_cashflow_summary.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Опции селекта вида операций в блоке фильтров (24.5): «Все» — это
/// null-фильтр, но значение селекта всегда non-null (без null-опций в
/// `AppSelect`).
enum CashflowKindFilterOption {
  all(null),
  income(CashflowKind.income),
  expense(CashflowKind.expense);

  const CashflowKindFilterOption(this.kind);

  final CashflowKind? kind;

  static CashflowKindFilterOption fromKind(CashflowKind? kind) =>
      switch (kind) {
        null => all,
        CashflowKind.income => income,
        CashflowKind.expense => expense,
      };
}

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

  /// Дополнительные фильтры свёрнуты по умолчанию (23.3); под табами
  /// только переключатель фильтров, вид операций — селект в панели (24.5).
  bool _filtersExpanded = false;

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
                const SizedBox(height: AppSpacing.md),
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

  /// Подпись периода в сводке: пресеты — словами, произвольный
  /// диапазон — только даты (22.37).
  static String _summaryPeriodLabel(
    AppLocalizations l10n,
    CashflowViewModel vm,
  ) => switch (vm.period.value) {
    CashflowJournalPeriod.month => l10n.cashflowPeriodMonth,
    CashflowJournalPeriod.year => l10n.cashflowPeriodYear,
    CashflowJournalPeriod.all => l10n.cashflowPeriodAll,
    CashflowJournalPeriod.custom =>
      '${const DateFormatter().format(vm.effectiveRange.start)}'
          '–${const DateFormatter().format(vm.effectiveRange.end)}',
  };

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
      body: LayoutBuilder(
        builder: (context, bodyConstraints) {
          // Заголовок фильтров (табы 64 + переключатель 48; вид операций
          // переехал в панель в 24.5) и минимум списка (120) резервируются;
          // раскрытая панель скроллится внутри остатка, чтобы на 360×640/1.3
          // не было overflow.
          const headerHeight = 64 + 48;
          final double? maxPanelHeight = bodyConstraints.hasBoundedHeight
              ? (bodyConstraints.maxHeight - headerHeight - 120).clamp(
                  0.0,
                  double.infinity,
                )
              : null;
          return AppScrollAwareArea(
            forceVisible: _filtersExpanded,
            builder: (context, scroll) => Column(
              children: [
                AppScrollAwareHeader(
                  controller: scroll,
                  forceVisible: _filtersExpanded,
                  child: Padding(
                    // Горизонтальный отступ как у фильтров ниже (md), чтобы
                    // левый край табов совпадал с поиском и селектами (22.79).
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    // Одиночный ряд табов — на всю ширину контейнера (22.79).
                    child: OperationsTabs(
                      current: 'cashflow',
                      onChanged: widget.onTabChanged,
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
                    // Под табами только переключатель фильтров (24.5); вид
                    // операций — селект в раскрываемой панели фильтров.
                    final activeFilters = vm.additionalFiltersCount;
                    final toggleLabel = _filtersExpanded
                        ? l10n.operationsFiltersHide
                        : activeFilters > 0
                        ? l10n.operationsFiltersShowCount(activeFilters)
                        : l10n.operationsFiltersShow;
                    final header = Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: MergeSemantics(
                          child: Semantics(
                            expanded: _filtersExpanded,
                            child: AppButton(
                              label: toggleLabel,
                              icon: _filtersExpanded
                                  ? shadcn.LucideIcons.chevronUp
                                  : shadcn.LucideIcons.chevronDown,
                              variant: AppButtonVariant.text,
                              onPressed: () => setState(
                                () => _filtersExpanded = !_filtersExpanded,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                    final kindSelect = AppSelect<CashflowKindFilterOption>(
                      label: l10n.cashflowFilterKindLabel,
                      value: CashflowKindFilterOption.fromKind(vm.kind.value),
                      hint: l10n.cashflowFilterAll,
                      items: [
                        for (final option in CashflowKindFilterOption.values)
                          AppSelectItem(
                            value: option,
                            label: switch (option) {
                              CashflowKindFilterOption.all =>
                                l10n.cashflowFilterAll,
                              CashflowKindFilterOption.income =>
                                l10n.cashflowIncome,
                              CashflowKindFilterOption.expense =>
                                l10n.cashflowExpense,
                            },
                          ),
                      ],
                      onChanged: (option) => vm.setKind(option.kind),
                    );
                    // Поля фильтров собираются в фазе build (чтение сигналов
                    // подписывает SignalBuilder); LayoutBuilder только раскладывает.
                    final periodField = AppPeriodField(
                      label: l10n.cashflowFilterPeriodLabel,
                      value: vm.effectiveRange,
                      today: vm.today,
                      earliest: vm.earliestDate.value,
                      onSelected: (selection) {
                        if (selection.preset == AppPeriodPreset.custom) {
                          vm.setCustomPeriod(selection.range);
                        } else {
                          vm.setPeriod(switch (selection.preset) {
                            AppPeriodPreset.month =>
                              CashflowJournalPeriod.month,
                            AppPeriodPreset.year => CashflowJournalPeriod.year,
                            _ => CashflowJournalPeriod.all,
                          });
                        }
                      },
                      onChanged: vm.setCustomPeriod,
                    );
                    final filters = Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          kindSelect,
                          const SizedBox(height: AppSpacing.md),
                          AppSearchField(
                            controller: _search,
                            label: l10n.cashflowSearchLabel,
                            hint: l10n.cashflowSearchHint,
                            onChanged: vm.setQuery,
                            onClear: () => vm.setQuery(''),
                            clearTooltip: l10n.cashflowSearchClear,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          periodField,
                          const SizedBox(height: AppSpacing.xs),
                          // Общий фильтр — полноширинное поле как у селекта
                          // (22.77): пусто — плейсхолдер «Все фильтры», выбрано —
                          // чипы с крестиком, блок растёт по высоте.
                          AppFilterField(
                            placeholder: l10n.cashflowAllFilters,
                            semanticLabel: l10n.cashflowFilters,
                            onTap: _openAdvancedFilters,
                            chips: [
                              if (vm.categoryId.value case final categoryId?)
                                AppChip(
                                  label:
                                      vm.categories.value
                                          .where((c) => c.id == categoryId)
                                          .firstOrNull
                                          ?.name ??
                                      l10n.cashflowCategoryLabel,
                                  onDeleted: () => vm.setCategory(null),
                                  deleteTooltip: l10n.cashflowFilterChipClear,
                                ),
                              if (vm.propertyId.value case final propertyId?)
                                AppChip(
                                  label:
                                      vm.properties.value
                                          .where((p) => p.id == propertyId)
                                          .firstOrNull
                                          ?.name ??
                                      l10n.cashflowPropertyLabel,
                                  onDeleted: () => vm.setProperty(null),
                                  deleteTooltip: l10n.cashflowFilterChipClear,
                                ),
                              if (vm.accountId.value case final accountId?)
                                AppChip(
                                  label:
                                      vm.accounts.value
                                          .where((a) => a.id == accountId)
                                          .firstOrNull
                                          ?.name ??
                                      l10n.cashflowAccountLabel,
                                  onDeleted: () => vm.setAccount(null),
                                  deleteTooltip: l10n.cashflowFilterChipClear,
                                ),
                              if (vm.currencyCode.value case final code?)
                                AppChip(
                                  label: code,
                                  onDeleted: () => vm.setCurrency(null),
                                  deleteTooltip: l10n.cashflowFilterChipClear,
                                ),
                            ],
                          ),
                          if (vm.filtersActive && !listEmpty)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: AppButton(
                                label: l10n.cashflowResetFilters,
                                variant: AppButtonVariant.text,
                                onPressed: _resetFilters,
                              ),
                            ),
                        ],
                      ),
                    );
                    return AppScrollAwareHeader(
                      controller: scroll,
                      forceVisible: _filtersExpanded,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          header,
                          if (_filtersExpanded)
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: maxPanelHeight ?? double.infinity,
                              ),
                              child: SingleChildScrollView(child: filters),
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
                                const AppSkeleton(
                                  width: double.infinity,
                                  height: 56,
                                ),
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
                                        message:
                                            l10n.cashflowFilteredEmptyMessage,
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
        },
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
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            // 24.7: при фильтре вида операции показываем только выбранную
            // метрику — иначе расход в «Доходе» рисуется ложным нулём.
            child: AppCashflowSummary(
              incomeText: _rub(totals.income),
              expenseText: _rub(totals.expense),
              netText: _rub(totals.net),
              periodLabel:
                  '${l10n.cashflowSummaryInRub} · '
                  '${_summaryPeriodLabel(l10n, vm)}',
              incomeLabel: l10n.cashflowTotalsIncome,
              expenseLabel: l10n.cashflowTotalsExpense,
              netLabel: l10n.cashflowTotalsNet,
              showIncome: vm.kind.value != CashflowKind.expense,
              showExpense: vm.kind.value != CashflowKind.income,
              showNet: vm.kind.value == null,
            ),
          );
        }
        final item = items[index - 1];
        if (item is LocalDate) {
          return AppDateHeader(const DateFormatter().format(item));
        }
        final entry = item as CashflowEntry;
        final income = entry.kind == CashflowKind.income;
        final hasNextInSameDay =
            index < items.length && items[index] is CashflowEntry;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppOperationListTile(
              key: ValueKey(entry.id),
              title: vm.categoryName(entry.categoryId),
              typeLabel: income ? l10n.cashflowIncome : l10n.cashflowExpense,
              icon: income
                  ? shadcn.LucideIcons.arrowDownLeft
                  : shadcn.LucideIcons.arrowUpRight,
              amountText: '${income ? '+' : '−'}${vm.formatAmount(entry)}',
              dateText: '',
              tone: income ? AppMoneyTone.income : AppMoneyTone.expense,
              iconColor: vm.categoryColorKey(entry.categoryId) == null
                  ? null
                  : resolveEntityColor(
                      context,
                      vm.categoryColorKey(entry.categoryId),
                    ),
              comment: entry.comment,
              onTap: () => _open(entry.id),
            ),
            if (hasNextInSameDay)
              const AppDivider(indent: AppSpacing.md, endIndent: AppSpacing.md),
          ],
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
