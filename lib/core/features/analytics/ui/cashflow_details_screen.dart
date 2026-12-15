import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/analytics/logic/analytics_periods.dart';
import 'package:finanseapp/core/features/analytics/ui/cashflow_details_view_model.dart';
import 'package:finanseapp/core/features/analytics/ui/cashflow_period_list.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/features/currencies/ui/manual_rate_dialog.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_breadcrumbs.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_chip.dart';
import 'package:finanseapp/uikit/app_empty_state.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_period_field.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_skeleton.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:go_router/go_router.dart';
import 'package:signals_flutter/signals_flutter.dart';

/// Детализация денежного потока по периодам отдельной страницей (18.5).
class CashflowDetailsScreen extends StatefulWidget {
  const CashflowDetailsScreen({super.key, required this.viewModel});

  final CashflowDetailsViewModel viewModel;

  @override
  State<CashflowDetailsScreen> createState() => _CashflowDetailsScreenState();
}

class _CashflowDetailsScreenState extends State<CashflowDetailsScreen> {
  late CashflowDetailsViewModel _viewModel = widget.viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel.init();
  }

  @override
  void didUpdateWidget(covariant CashflowDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      oldWidget.viewModel.dispose();
      _viewModel = widget.viewModel..init();
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      title: l10n.analyticsDetailsTitle,
      // Детализация аналитики — L3 под аналитикой: крошки (22.46).
      breadcrumbs: [
        AppBreadcrumbItem(
          label: l10n.navMore,
          onTap: () => context.go(AppRoutes.more),
        ),
        AppBreadcrumbItem(
          label: l10n.analyticsTitle,
          onTap: () => context.go(AppRoutes.analytics),
        ),
        AppBreadcrumbItem(label: l10n.analyticsDetailsTitle),
      ],
      body: SignalBuilder(
        builder: (context) => _body(context, l10n, _viewModel),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    CashflowDetailsViewModel vm,
  ) {
    final state = vm.state.value;
    final kind = vm.cashflowKind.value;
    final hasInheritedFilters = kind != null || vm.categoryId.value != null;
    final filtersActive =
        vm.isCustomPeriod ||
        vm.period.value != AnalyticsPeriod.month ||
        hasInheritedFilters;
    final isMonth =
        !vm.isCustomPeriod && vm.period.value == AnalyticsPeriod.month;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.contentMaxWidth),
        child: AppListView(
          padding: const EdgeInsets.only(
            top: AppSpacing.sm,
            bottom: AppSpacing.xl,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppPeriodField(
                      value: vm.effectiveRange,
                      today: vm.today,
                      earliest: vm.earliestDate.value,
                      onChanged: vm.setCustomPeriod,
                    ),
                  ),
                  if (filtersActive) ...[
                    const SizedBox(width: AppSpacing.xs),
                    AppButton(
                      label: l10n.assetsResetFilters,
                      variant: AppButtonVariant.text,
                      onPressed: vm.resetFilters,
                    ),
                  ],
                ],
              ),
            ),
            if (hasInheritedFilters)
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  top: AppSpacing.xs,
                ),
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    if (kind != null)
                      AppChip(
                        label: kind == CashflowKind.income
                            ? l10n.analyticsCashflowIncome
                            : l10n.analyticsCashflowExpense,
                        icon: shadcn.LucideIcons.listFilter,
                      ),
                    if (vm.categoryId.value != null)
                      AppChip(
                        label: l10n.analyticsDetailsCategoryFilter,
                        icon: shadcn.LucideIcons.shapes,
                      ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            if (state is ViewLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      const AppSkeleton(
                        width: double.infinity,
                        height: AppSpacing.minTouchTarget,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  ],
                ),
              )
            else if (state case ViewError(:final errorCode))
              _errorState(context, l10n, vm, errorCode)
            else if (vm.points.value.isEmpty)
              AppEmptyState(
                icon: shadcn.LucideIcons.chartColumn,
                title: isMonth
                    ? l10n.analyticsCashflowEmptyMonthTitle
                    : l10n.analyticsCashflowEmptyTitle,
                message: hasInheritedFilters
                    ? l10n.analyticsDetailsEmptyFilteredMessage
                    : isMonth
                    ? l10n.analyticsCashflowEmptyMonthMessage
                    : l10n.analyticsCashflowEmptyMessage,
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: CashflowPeriodList(
                  points: vm.points.value,
                  l10n: l10n,
                  formatMoney: vm.formatMoney,
                  monthly: vm.monthlyBuckets,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _errorState(
    BuildContext context,
    AppLocalizations l10n,
    CashflowDetailsViewModel vm,
    DomainErrorCode code,
  ) {
    final missing = vm.missingRate.value;
    if (code == DomainErrorCode.rateUnavailable && missing != null) {
      return AppErrorState(
        title: l10n.analyticsRateErrorTitle,
        message: l10n.analyticsRateErrorMessage(
          missing.currencyCode,
          const DateFormatter().format(missing.date),
        ),
        errorLabel: l10n.errorLabel,
        retryLabel: l10n.analyticsEnterRate,
        onRetry: () async {
          final rate = await showManualRateDialog(
            context,
            currencyCode: missing.currencyCode,
          );
          if (rate != null) await vm.submitManualRate(rate);
        },
      );
    }
    return AppErrorState(
      title: l10n.errorStateTitle,
      message: l10n.errorStateMessage,
      errorLabel: l10n.errorLabel,
      retryLabel: l10n.retry,
      onRetry: vm.reload,
    );
  }
}
