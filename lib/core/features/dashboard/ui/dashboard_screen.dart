import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_cashflow.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_cashflow_difference.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_goals.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_info_grid.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_locked_assets.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_net_worth.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_overdue_accounts.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_recent_operations.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_safety_cushion.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_tax_estimate.dart';
import 'package:finanseapp/core/features/currencies/logic/rate_refresh_service.dart';
import 'package:finanseapp/core/features/dashboard/ui/dashboard_view_model.dart';
import 'package:finanseapp/core/features/notifications/domain/notification_repository.dart';
import 'package:finanseapp/core/features/notifications/ui/notification_bell.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_bottom_inset.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/uikit/app_floating_action_button.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_money_visibility.dart';
import 'package:finanseapp/uikit/app_popup_menu.dart';
import 'package:finanseapp/uikit/app_refresh_indicator.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_snack_bar.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_skeleton.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_top_app_bar.dart';
import 'package:finanseapp/uikit/app_warning_banner.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Главная: net worth, quick actions, цели и последние операции (10.1).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.viewModel,
    this.notificationRepository,
  });

  final DashboardViewModel viewModel;

  /// Лента уведомлений (23.11); null — колокольчик не показывается
  /// (точечные тесты без DI).
  final NotificationRepository? notificationRepository;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late DashboardViewModel _viewModel = widget.viewModel;
  final GlobalKey _fabKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _viewModel.init();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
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

  /// Ручное обновление курсов с плашки (22.26): паттерн валютного
  /// экрана — результат тостом; при успехе плашка уходит сама
  /// (пересчёт по `exchangeRateRevision` в VM), при ошибке остаётся.
  Future<void> _refreshRates(
    AppLocalizations l10n,
    DashboardViewModel vm,
  ) async {
    final RateRefreshReport? report;
    try {
      report = await vm.refreshRates();
    } on Exception {
      if (!mounted) return;
      showAppSnackBar(context, message: l10n.errorStateMessage, isError: true);
      return;
    }
    if (!mounted || report == null) return;
    if (report.hasFailures) {
      showAppSnackBar(
        context,
        message: l10n.currenciesRefreshFailed(report.failures.length),
        isError: true,
      );
      return;
    }
    showAppSnackBar(
      context,
      message: report.refreshed == 0
          ? l10n.currenciesRefreshUpToDate
          : l10n.currenciesRefreshDone(report.refreshed),
    );
  }

  /// Pull-to-refresh Главной (27.2): обновляет курсы/ставку и пересчитывает
  /// блоки; ошибка сети по валютам — тостом, как у ручного обновления курсов.
  Future<void> _onRefresh(AppLocalizations l10n, DashboardViewModel vm) async {
    final RateRefreshReport? report;
    try {
      report = await vm.refresh();
    } on Exception {
      if (!mounted) return;
      showAppSnackBar(context, message: l10n.errorStateMessage, isError: true);
      return;
    }
    if (!mounted || report == null) return;
    if (report.hasFailures) {
      showAppSnackBar(
        context,
        message: l10n.currenciesRefreshFailed(report.failures.length),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SignalBuilder(
      builder: (context) {
        final hidden = _viewModel.amountsHidden.value;
        return AppMoneyVisibility(
          hidden: hidden,
          child: AppScaffold(
            appBar: AppTopAppBar(
              title: l10n.navDashboard,
              actions: [
                if (widget.notificationRepository case final repository?)
                  NotificationBell(repository: repository),
                // Иконка = действие, как у остальных тумблеров (22.10):
                // видимые суммы → eyeOff («скрыть»), скрытые → eye («показать»).
                AppIconButton(
                  icon: hidden
                      ? shadcn.LucideIcons.eye
                      : shadcn.LucideIcons.eyeOff,
                  tooltip: hidden
                      ? l10n.dashboardShowAmounts
                      : l10n.dashboardHideAmounts,
                  onPressed: _viewModel.toggleAmountsHidden,
                ),
              ],
            ),
            // Быстрые действия — FAB с плюсом и меню (24.13).
            floatingActionButton: AppFloatingActionButton(
              key: _fabKey,
              icon: shadcn.LucideIcons.plus,
              tooltip: l10n.dashboardQuickActions,
              onPressed: () => _openQuickActions(l10n),
            ),
            body: SignalBuilder(
              builder: (context) {
                final vm = _viewModel;
                return switch (vm.state.value) {
                  ViewLoading() => const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        AppSkeleton(width: double.infinity, height: 120),
                        SizedBox(height: AppSpacing.sm),
                        AppSkeleton(width: double.infinity, height: 56),
                        SizedBox(height: AppSpacing.xs),
                        AppSkeleton(width: double.infinity, height: 56),
                      ],
                    ),
                  ),
                  ViewError() => AppErrorState(
                    title: l10n.errorStateTitle,
                    message: l10n.errorStateMessage,
                    errorLabel: l10n.errorLabel,
                    retryLabel: l10n.retry,
                    onRetry: vm.reload,
                  ),
                  ViewData() => _body(context, l10n, vm),
                };
              },
            ),
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    DashboardViewModel vm,
  ) {
    final summary = vm.netWorth.value;
    final base = vm.baseCurrency.value;
    final overdue = vm.overdueAccounts.value;
    final cushion = vm.safetyCushion.value;
    final value = summary == null ? '—' : vm.formatMoney(summary.total);
    final currencyCode = vm.netWorthError.value != null
        ? base?.code ?? ''
        : summary?.total.currencyCode ?? base?.code ?? '';
    final subtitle = <String>[
      const DateFormatter().format(vm.today.value),
      if (currencyCode.isNotEmpty) currencyCode,
    ].join(' · ');
    final breakdown = <DashboardNetWorthPart>[
      if (vm.netWorthError.value == null && summary != null)
        for (final kind in AssetKind.values)
          if (!(summary.byAssetKind[kind]?.isZero ?? true))
            DashboardNetWorthPart(
              label: _netWorthKindLabel(l10n, kind),
              value: vm.formatMoney(summary.byAssetKind[kind]!),
            ),
    ];
    final staleDate = vm.staleRateDate.value;
    final infoCells = <Widget>[
      if (vm.cashflowDifference.value != null ||
          vm.cashflowDifferenceError.value != null)
        DashboardCashflowDifference(
          summary: vm.cashflowDifference.value,
          error: vm.cashflowDifferenceError.value,
          l10n: l10n,
          formatMoney: vm.formatMoney,
          onEnterRate: () => context.go('${AppRoutes.analytics}?period=3m'),
          embedded: true,
        ),
      if (vm.hasLockedAssets.value)
        DashboardLockedAssets(
          total: vm.lockedTotal.value,
          share: vm.lockedShare.value,
          error: vm.lockedError.value,
          l10n: l10n,
          formatMoney: vm.formatMoney,
          onTap: () => context.go(AppRoutes.assets),
          embedded: true,
        ),
      if (vm.taxEstimate.value != null || vm.taxError.value != null)
        DashboardTaxEstimate(
          estimate: vm.taxEstimate.value,
          ratePercent: vm.taxRatePercent.value,
          error: vm.taxError.value,
          l10n: l10n,
          formatMoney: vm.formatMoney,
          onEnterKeyRates: () => context.push(AppRoutes.keyRates),
          embedded: true,
        ),
      if (cushion != null || vm.safetyCushionError.value != null)
        DashboardSafetyCushion(
          cushion: cushion,
          error: vm.safetyCushionError.value,
          l10n: l10n,
          formatMoney: vm.formatMoney,
          onRetry: vm.reload,
          embedded: true,
        ),
    ];
    final blocks = <Widget>[
      if (staleDate != null)
        AppWarningBanner(
          message: l10n.dashboardStaleRateBanner(
            const DateFormatter().format(staleDate),
          ),
          // Иконка обновления курсов на плашке (22.26): pending
          // показывает спиннер и блокирует повторный запуск.
          trailing: AppIconButton(
            icon: shadcn.LucideIcons.refreshCw,
            tooltip: l10n.currenciesRefreshTooltip,
            pending: vm.refreshingRates.value,
            pendingLabel: l10n.currenciesRefreshPending,
            onPressed: vm.rateRefreshService == null
                ? null
                : () => _refreshRates(l10n, vm),
          ),
        ),
      AppSection(
        emphasized: true,
        header: l10n.dashboardOverview,
        padded: false,
        child: DashboardNetWorth(
          title: l10n.dashboardNetWorthTitle,
          value: switch (vm.netWorthError.value) {
            null => value,
            DomainErrorCode.rateUnavailable => l10n.assetBaseUnavailable,
            _ => l10n.dashboardNetWorthUnavailable,
          },
          subtitle: subtitle,
          breakdown: breakdown,
          onTap: () => context.go(AppRoutes.analytics),
        ),
      ),
      if (vm.cashflowError.value != null)
        AppSection(
          emphasized: true,
          header: l10n.dashboardCashflowTitle,
          padded: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(
                vm.cashflowError.value == DomainErrorCode.rateUnavailable
                    ? l10n.dashboardCashflowRateUnavailable
                    : l10n.dashboardCashflowUnavailable,
              ),
              if (vm.cashflowError.value ==
                  DomainErrorCode.rateUnavailable) ...[
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: l10n.analyticsEnterRate,
                  variant: AppButtonVariant.text,
                  onPressed: () =>
                      context.go('${AppRoutes.analytics}?period=year'),
                ),
              ],
            ],
          ),
        )
      else if (vm.cashflowSummary.value != null)
        DashboardCashflow(
          summary: vm.cashflowSummary.value!,
          points: vm.cashflowPoints.value,
          baseCurrency: vm.currencyOf(vm.cashflowSummary.value!.currencyCode),
          periodLabel:
              '${const DateFormatter().format(vm.cashflowRange.start)}'
              ' – ${const DateFormatter().format(vm.cashflowRange.end)}',
          l10n: l10n,
          formatMoney: vm.formatMoney,
          padded: false,
          onOpenAnalytics: () =>
              context.go('${AppRoutes.analytics}?period=year'),
          onOpenDetails: () =>
              context.push(AppRoutes.analyticsDetailsPath(period: 'year')),
          onAddExpense: () =>
              context.push('${AppRoutes.cashflowNew}?kind=expense'),
        ),
      if (infoCells.isNotEmpty)
        AppSection(
          emphasized: true,
          header: l10n.dashboardInfoTitle,
          padded: false,
          child: DashboardInfoGrid(children: infoCells),
        ),
      if (overdue.isNotEmpty)
        DashboardOverdueAccounts(
          accounts: overdue,
          l10n: l10n,
          onAccount: (id) => context.push(AppRoutes.assetDetailsPath(id)),
        ),
      DashboardGoals(
        goals: vm.goals.value,
        l10n: l10n,
        formatMoney: vm.formatMoney,
        padded: false,
        onGoal: (id) => context.push(AppRoutes.goalDetailsPath(id)),
        onAll: () => context.go(AppRoutes.goals),
        onAdd: () => context.push(AppRoutes.goalNew),
      ),
      DashboardRecentOperations(
        operations: vm.recentOperations.value,
        assetNames: vm.assetNames.value,
        assetColorKeys: vm.assetColorKeys.value,
        l10n: l10n,
        formatMoney: vm.formatMoney,
        padded: false,
        onOpen: (id) => context.push(AppRoutes.transactionDetailsPath(id)),
        onAll: () => context.go(AppRoutes.operationsTab(tab: 'transactions')),
        unknownAssetName: l10n.dashboardUnknownAsset,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gap = width >= AppSpacing.twoColumnBreakpoint
            ? AppSpacing.md
            : AppSpacing.sm;
        return AppRefreshIndicator(
          onRefresh: () => _onRefresh(l10n, vm),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            // FAB (24.13) и плавающий нижний бар (24.1): единый
            // AppBottomInset добавляет высоту бара + запас под FAB + зазор 24
            // (25.5), последний блок остаётся над ними.
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: AppBottomInset(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.contentMaxWidth,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding(width),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < blocks.length; i++) ...[
                          if (i > 0) SizedBox(height: gap),
                          blocks[i],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _netWorthKindLabel(AppLocalizations l10n, AssetKind kind) =>
      switch (kind) {
        AssetKind.account => l10n.dashboardNetWorthAccounts,
        AssetKind.investment => l10n.dashboardNetWorthInvestments,
        AssetKind.property => l10n.dashboardNetWorthProperty,
      };

  Future<void> _openQuickActions(AppLocalizations l10n) async {
    final action = await showAppPopupMenuFrom<String>(
      context: context,
      anchorKey: _fabKey,
      items: [
        AppPopupMenuItem(
          value: 'income',
          label: l10n.cashflowIncome,
          icon: shadcn.LucideIcons.plus,
        ),
        AppPopupMenuItem(
          value: 'expense',
          label: l10n.cashflowExpense,
          icon: shadcn.LucideIcons.minus,
        ),
        AppPopupMenuItem(
          value: 'transfer',
          label: l10n.transferAction,
          icon: shadcn.LucideIcons.arrowLeftRight,
        ),
      ],
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'income':
        context.push('${AppRoutes.cashflowNew}?kind=income');
      case 'expense':
        context.push('${AppRoutes.cashflowNew}?kind=expense');
      default:
        context.push(AppRoutes.transferNew);
    }
  }
}
