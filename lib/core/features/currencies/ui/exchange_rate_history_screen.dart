import 'dart:async';

import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/ui/exchange_rate_history_view_model.dart';
import 'package:finanseapp/core/features/currencies/ui/manual_rate_dialog.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/core/presentation/exchange_rate_formatter.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_bottom_inset.dart';
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_breadcrumbs.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_empty_state.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_icon_button.dart';
import 'package:finanseapp/uikit/app_list_tile.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_scroll_aware_header.dart';
import 'package:finanseapp/uikit/app_skeleton.dart';
import 'package:finanseapp/uikit/app_snack_bar.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:finanseapp/uikit/app_top_app_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// История загруженных курсов валют (22.27): список постранично по
/// 20 с кнопкой «Загрузить ещё»; источник каждого курса — ЦБ или ручной.
class ExchangeRateHistoryScreen extends StatefulWidget {
  const ExchangeRateHistoryScreen({super.key, required this.viewModel});

  final ExchangeRateHistoryViewModel viewModel;

  @override
  State<ExchangeRateHistoryScreen> createState() =>
      _ExchangeRateHistoryScreenState();
}

class _ExchangeRateHistoryScreenState extends State<ExchangeRateHistoryScreen> {
  late ExchangeRateHistoryViewModel _viewModel = widget.viewModel;

  @override
  void initState() {
    super.initState();
    unawaited(_viewModel.init());
  }

  @override
  void didUpdateWidget(covariant ExchangeRateHistoryScreen oldWidget) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      appBar: AppTopAppBar(
        title: l10n.ratesHistoryTitle,
        breadcrumbs: [
          AppBreadcrumbItem(
            label: l10n.navMore,
            onTap: () => context.go(AppRoutes.more),
          ),
          AppBreadcrumbItem(
            label: l10n.currenciesTitle,
            onTap: () => context.go(AppRoutes.currencies),
          ),
          AppBreadcrumbItem(label: l10n.ratesHistoryTitle),
        ],
      ),
      body: AppScrollAwareSection(
        header: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: AppText(
            l10n.ratesHistoryExplanation,
            style: AppTheme.of(context).textTheme.bodyMedium.copyWith(
              color: AppTheme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SignalBuilder(
                builder: (context) => switch (_viewModel.state.value) {
                  ViewLoading() => AppScrollAwarePadded(
                    child: Padding(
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
                  ),
                  ViewError() => AppScrollAwarePadded(
                    child: AppErrorState(
                      title: l10n.errorStateTitle,
                      message: l10n.errorStateMessage,
                      errorLabel: l10n.errorLabel,
                      retryLabel: l10n.retry,
                      onRetry: () => unawaited(_viewModel.init()),
                    ),
                  ),
                  ViewData(:final value) =>
                    value.isEmpty
                        ? AppScrollAwarePadded(
                            child: AppEmptyState(
                              icon: shadcn.LucideIcons.history,
                              title: l10n.ratesHistoryEmptyTitle,
                              message: l10n.ratesHistoryEmptyMessage,
                            ),
                          )
                        : _list(value, l10n),
                },
              ),
            ),
            SignalBuilder(
              builder: (context) {
                if (!_viewModel.hasMore.value) {
                  return const SizedBox.shrink();
                }
                return AppBottomInset(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      0,
                    ),
                    child: AppButton(
                      label: l10n.ratesHistoryLoadMore,
                      variant: AppButtonVariant.tonal,
                      expanded: true,
                      pending: _viewModel.loadingMore.value,
                      pendingLabel: l10n.currenciesRefreshPending,
                      onPressed: _loadMore,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(
    List<ExchangeRate> rates,
    AppLocalizations l10n,
  ) => AppListView.builder(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    itemCount: rates.length,
    itemBuilder: (context, index) {
      final rate = rates[index];
      final source = switch (rate.source) {
        ExchangeRateSource.cbr => l10n.ratesHistorySourceCbr,
        ExchangeRateSource.manual => l10n.ratesHistorySourceManual,
      };
      // Курс — через presentation-форматтер, не сырой Decimal (22.34):
      // разделитель локали и ограниченная точность; семантика тайла
      // ниже собирается из тех же строк и совпадает с видимым текстом.
      final formattedRate = const ExchangeRateFormatter().format(
        rate.rateToRub,
        locale: Localizations.localeOf(context).toLanguageTag(),
      );
      final title = '${rate.currencyCode} · $formattedRate ₽';
      final subtitle = '${const DateFormatter().format(rate.date)} · $source';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListTile(
            key: ValueKey(rate.id),
            title: title,
            subtitle: subtitle,
            semanticLabel: '$title, $subtitle',
            leading: const AppIcon(shadcn.LucideIcons.banknote),
            // Исправление неверно загруженного курса (22.53).
            trailing: AppIconButton(
              icon: shadcn.LucideIcons.pencil,
              tooltip: l10n.ratesHistoryEdit,
              onPressed: () => unawaited(_editRate(rate)),
            ),
          ),
          if (index < rates.length - 1)
            const AppDivider(indent: AppSpacing.md, endIndent: AppSpacing.md),
        ],
      );
    },
  );

  Future<void> _editRate(ExchangeRate rate) async {
    final l10n = AppLocalizations.of(context);
    final newRate = await showManualRateDialog(
      context,
      currencyCode: rate.currencyCode,
      initialRate: rate.rateToRub,
    );
    if (newRate == null || !mounted) return;
    try {
      await _viewModel.editRate(rate, newRate);
    } on DomainException catch (error) {
      if (!mounted) return;
      final immutable = error.fieldErrors['rate'] == 'validationRateImmutable';
      showAppSnackBar(
        context,
        message: immutable
            ? l10n.ratesHistoryEditImmutable
            : l10n.errorStateMessage,
        isError: true,
      );
    } on Exception {
      if (!mounted) return;
      showAppSnackBar(context, message: l10n.errorStateMessage, isError: true);
    }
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
