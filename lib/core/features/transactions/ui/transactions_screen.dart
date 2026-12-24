import 'dart:async';

import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/features/cashflow/ui/operations_tabs.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction.dart';
import 'package:finanseapp/core/features/transactions/ui/transactions_view_model.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/app/theme/app_semantic_colors.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_date_header.dart';
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_empty_state.dart';
import 'package:finanseapp/uikit/app_entity_color.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/uikit/app_period_field.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_floating_action_button.dart';
import 'package:finanseapp/uikit/app_operation_list_tile.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_scroll_aware_header.dart';
import 'package:finanseapp/uikit/app_search_field.dart';
import 'package:finanseapp/uikit/app_skeleton.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Опции селекта вида операций в блоке фильтров (24.6): «Все» — это
/// null-фильтр, но значение селекта всегда non-null (без null-опций в
/// `AppSelect`).
enum TransactionKindFilterOption {
  all(null),
  deposit(AssetTransactionKind.deposit),
  withdrawal(AssetTransactionKind.withdrawal),
  transferOut(AssetTransactionKind.transferOut),
  transferIn(AssetTransactionKind.transferIn);

  const TransactionKindFilterOption(this.kind);

  final AssetTransactionKind? kind;

  static TransactionKindFilterOption fromKind(AssetTransactionKind? kind) =>
      switch (kind) {
        null => all,
        AssetTransactionKind.deposit => deposit,
        AssetTransactionKind.withdrawal => withdrawal,
        AssetTransactionKind.transferOut => transferOut,
        AssetTransactionKind.transferIn => transferIn,
      };
}

/// Журнал операций по активам: фильтры, группы по дате, детали (6.3).
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    super.key,
    required this.viewModel,
    required this.onTabChanged,
  });

  final TransactionsViewModel viewModel;
  final ValueChanged<String> onTabChanged;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  late TransactionsViewModel _viewModel = widget.viewModel;
  final _search = TextEditingController();

  /// Дополнительные фильтры свёрнуты по умолчанию (23.3); под табами
  /// всегда виден только вид операций.
  bool _filtersExpanded = false;

  @override
  void initState() {
    super.initState();
    _viewModel.init();
  }

  @override
  void didUpdateWidget(covariant TransactionsScreen oldWidget) {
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

  Future<void> _add() async {
    final saved = await context.push<bool>(AppRoutes.transactionNew);
    if (!mounted || saved != true) return;
    _viewModel.reload();
  }

  Future<void> _open(int id) async {
    await context.push(AppRoutes.transactionDetailsPath(id));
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
        tooltip: l10n.transactionsAdd,
        onPressed: _add,
      ),
      body: LayoutBuilder(
        builder: (context, bodyConstraints) {
          // Заголовок фильтров (табы 64 + переключатель 48; вид операций
          // переехал в панель в 24.6) и минимум списка (120) резервируются;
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
                      current: 'transactions',
                      onChanged: widget.onTabChanged,
                    ),
                  ),
                ),
                Expanded(
                  child: SignalBuilder(
                    builder: (context) {
                      final vm = _viewModel;
                      final state = vm.state.value;
                      final hasRows =
                          state is ViewData<List<AssetTransaction>> &&
                          state.value.isNotEmpty;
                      final showFilters = hasRows || vm.filtersActive;
                      // Под табами только переключатель фильтров (24.6); вид
                      // операции и остальные фильтры — в раскрываемой панели.
                      final activeFilters = vm.additionalFiltersCount;
                      final toggleLabel = _filtersExpanded
                          ? l10n.operationsFiltersHide
                          : activeFilters > 0
                          ? l10n.operationsFiltersShowCount(activeFilters)
                          : l10n.operationsFiltersShow;
                      final kindSelect = AppSelect<TransactionKindFilterOption>(
                        label: l10n.cashflowFilterKindLabel,
                        value: TransactionKindFilterOption.fromKind(
                          vm.kind.value,
                        ),
                        hint: l10n.transactionsFilterAll,
                        items: [
                          for (final option
                              in TransactionKindFilterOption.values)
                            AppSelectItem(
                              value: option,
                              label: switch (option) {
                                TransactionKindFilterOption.all =>
                                  l10n.transactionsFilterAll,
                                TransactionKindFilterOption.deposit =>
                                  l10n.transactionsFilterDeposit,
                                TransactionKindFilterOption.withdrawal =>
                                  l10n.transactionsFilterWithdrawal,
                                TransactionKindFilterOption.transferOut =>
                                  l10n.transactionsFilterTransferOut,
                                TransactionKindFilterOption.transferIn =>
                                  l10n.transactionsFilterTransferIn,
                              },
                            ),
                        ],
                        onChanged: (option) => vm.setKind(option.kind),
                      );
                      // Поля фильтров собираются в фазе build (чтение сигналов
                      // подписывает SignalBuilder, включая поздний приход активов
                      // и earliestDate); LayoutBuilder только раскладывает.
                      final assetsFilter = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppText(l10n.transactionsFilterAssets),
                          const SizedBox(height: AppSpacing.xs),
                          AppMultiSelect<int>(
                            items: _assetItems(l10n, vm),
                            values: vm.assetIds.value,
                            placeholder:
                                l10n.transactionsFilterAssetsPlaceholder,
                            resetLabel: l10n.assetsKindsClear,
                            onChanged: vm.setAssetIds,
                          ),
                        ],
                      );
                      final periodFilter = AppPeriodField(
                        label: l10n.transactionsFilterPeriodLabel,
                        value: vm.effectiveRange,
                        today: vm.today,
                        earliest: vm.earliestDate.value,
                        onSelected: (selection) {
                          if (selection.preset == AppPeriodPreset.all) {
                            vm.setAllTime();
                          } else {
                            vm.setRange(selection.range);
                          }
                        },
                        onChanged: vm.setRange,
                      );
                      final panel = Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            kindSelect,
                            const SizedBox(height: AppSpacing.sm),
                            // «Активы | Период» в ряд на широком экране
                            // (22.44); на компактном — столбцом во всю ширину,
                            // иначе диапазон периода обрезается (22.80).
                            LayoutBuilder(
                              builder: (context, constraints) =>
                                  constraints.maxWidth <
                                      AppSpacing.twoColumnBreakpoint
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        assetsFilter,
                                        const SizedBox(height: AppSpacing.sm),
                                        periodFilter,
                                      ],
                                    )
                                  : Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(child: assetsFilter),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(child: periodFilter),
                                      ],
                                    ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppSearchField(
                              controller: _search,
                              label: l10n.transactionsSearchLabel,
                              hint: l10n.transactionsSearchHint,
                              onChanged: vm.setQuery,
                              onClear: () => vm.setQuery(''),
                              clearTooltip: l10n.transactionsSearchClear,
                            ),
                          ],
                        ),
                      );
                      return Column(
                        children: [
                          if (showFilters)
                            AppScrollAwareHeader(
                              controller: scroll,
                              forceVisible: _filtersExpanded,
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                    ),
                                    child: Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: MergeSemantics(
                                        child: Semantics(
                                          expanded: _filtersExpanded,
                                          child: AppButton(
                                            label: toggleLabel,
                                            icon: _filtersExpanded
                                                ? shadcn.LucideIcons.chevronUp
                                                : shadcn
                                                      .LucideIcons
                                                      .chevronDown,
                                            variant: AppButtonVariant.text,
                                            onPressed: () => setState(
                                              () => _filtersExpanded =
                                                  !_filtersExpanded,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_filtersExpanded)
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxHeight:
                                            maxPanelHeight ?? double.infinity,
                                      ),
                                      child: SingleChildScrollView(
                                        child: panel,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          Expanded(
                            child: switch (state) {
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
                                    ? (vm.filtersActive
                                          ? AppEmptyState(
                                              icon: shadcn.LucideIcons.searchX,
                                              title: l10n
                                                  .transactionsFilteredEmptyTitle,
                                              message: l10n
                                                  .transactionsFilteredEmptyMessage,
                                              actionLabel:
                                                  l10n.transactionsResetFilters,
                                              onAction: _resetFilters,
                                            )
                                          : AppEmptyState(
                                              icon: shadcn
                                                  .LucideIcons
                                                  .receiptText,
                                              title:
                                                  l10n.transactionsEmptyTitle,
                                              message:
                                                  l10n.transactionsEmptyMessage,
                                              actionLabel: l10n.transactionsAdd,
                                              onAction: _add,
                                            ))
                                    : _journal(context, l10n, vm, value),
                            },
                          ),
                        ],
                      );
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
    TransactionsViewModel vm,
    List<AssetTransaction> transactions,
  ) {
    final items = <Object>[];
    LocalDate? lastDate;
    for (final transaction in transactions) {
      if (lastDate != transaction.occurredOn) {
        items.add(transaction.occurredOn);
        lastDate = transaction.occurredOn;
      }
      items.add(transaction);
    }
    final showMore = vm.hasMore.value;
    final loadingMore = vm.loadingMore.value;
    return AppListView.builder(
      itemCount: items.length + (showMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (showMore && index == items.length) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AppButton(
              label: l10n.journalLoadMore,
              variant: AppButtonVariant.outlined,
              pending: loadingMore,
              onPressed: loadingMore ? null : vm.loadMore,
            ),
          );
        }
        final item = items[index];
        if (item is LocalDate) {
          return AppDateHeader(const DateFormatter().format(item));
        }
        final transaction = item as AssetTransaction;
        final incoming =
            transaction.kind == AssetTransactionKind.deposit ||
            transaction.kind == AssetTransactionKind.transferIn;
        final isTransfer =
            transaction.kind == AssetTransactionKind.transferIn ||
            transaction.kind == AssetTransactionKind.transferOut;
        final hasNextInSameDay =
            index + 1 < items.length && items[index + 1] is AssetTransaction;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppOperationListTile(
              key: ValueKey(transaction.id),
              title: vm.assetName(transaction),
              typeLabel: _kindLabel(l10n, transaction.kind),
              icon: _kindIcon(transaction.kind),
              amountText:
                  '${incoming ? '+' : '−'}${vm.formatAmount(transaction)}',
              dateText: '',
              tone: isTransfer
                  ? AppMoneyTone.transfer
                  : (incoming ? AppMoneyTone.income : AppMoneyTone.expense),
              iconColor: vm.assetColorKey(transaction) == null
                  ? null
                  : resolveEntityColor(context, vm.assetColorKey(transaction)),
              onTap: () => _open(transaction.id),
            ),
            if (hasNextInSameDay)
              const AppDivider(indent: AppSpacing.md, endIndent: AppSpacing.md),
          ],
        );
      },
    );
  }

  /// Пункты мультиселекта активов: подгруппы по видам (недвижимость,
  /// инвестиции, счета), внутри группы — по имени (22.22).
  static List<AppSelectItem<int>> _assetItems(
    AppLocalizations l10n,
    TransactionsViewModel vm,
  ) {
    String kindLabel(AssetKind kind) => switch (kind) {
      AssetKind.property => l10n.assetKindProperty,
      AssetKind.investment => l10n.assetKindInvestment,
      AssetKind.account => l10n.assetKindAccount,
    };

    final items = <AppSelectItem<int>>[];
    for (final kind in const [
      AssetKind.property,
      AssetKind.investment,
      AssetKind.account,
    ]) {
      final ofKind =
          vm.assets.value.where((asset) => asset.kind == kind).toList()
            ..sort((a, b) => a.name.compareTo(b.name));
      for (final asset in ofKind) {
        items.add(
          AppSelectItem<int>(
            value: asset.id,
            label: asset.name,
            icon: switch (asset.kind) {
              AssetKind.account => shadcn.LucideIcons.wallet,
              AssetKind.investment => shadcn.LucideIcons.trendingUp,
              AssetKind.property => shadcn.LucideIcons.house,
            },
            colorKey: vm.assetColorKeyFor(asset),
            group: kindLabel(kind),
          ),
        );
      }
    }
    return items;
  }

  static IconData _kindIcon(AssetTransactionKind kind) => switch (kind) {
    AssetTransactionKind.deposit => shadcn.LucideIcons.circlePlus,
    AssetTransactionKind.withdrawal => shadcn.LucideIcons.circleMinus,
    AssetTransactionKind.transferOut => shadcn.LucideIcons.arrowUpRight,
    AssetTransactionKind.transferIn => shadcn.LucideIcons.arrowDownLeft,
  };

  static String _kindLabel(AppLocalizations l10n, AssetTransactionKind kind) =>
      switch (kind) {
        AssetTransactionKind.deposit => l10n.transactionKindDeposit,
        AssetTransactionKind.withdrawal => l10n.transactionKindWithdrawal,
        AssetTransactionKind.transferOut => l10n.transactionKindTransferOut,
        AssetTransactionKind.transferIn => l10n.transactionKindTransferIn,
      };
}
