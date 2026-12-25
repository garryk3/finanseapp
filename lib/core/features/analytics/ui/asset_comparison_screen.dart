import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/chart_series_colors.dart';
import 'package:finanseapp/core/features/analytics/logic/analytics_periods.dart';
import 'package:finanseapp/core/features/analytics/ui/asset_comparison_view_model.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_chart_data.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_chart_frame.dart';
import 'package:finanseapp/uikit/app_empty_state.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/uikit/app_period_field.dart';
import 'package:finanseapp/uikit/app_chart_legend.dart';
import 'package:finanseapp/uikit/app_line_chart.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_scroll_aware_header.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_segmented_control.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Сравнение 2–5 активов за общий период (12.2).
class AssetComparisonScreen extends StatefulWidget {
  const AssetComparisonScreen({super.key, required this.viewModel});

  final AssetComparisonViewModel viewModel;

  @override
  State<AssetComparisonScreen> createState() => _AssetComparisonScreenState();
}

class _AssetComparisonScreenState extends State<AssetComparisonScreen> {
  late AssetComparisonViewModel _viewModel = widget.viewModel;
  bool _headerFocused = false;
  bool _filtersExpanded = false;

  @override
  void initState() {
    super.initState();
    _viewModel.init();
  }

  @override
  void didUpdateWidget(covariant AssetComparisonScreen oldWidget) {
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
      title: l10n.comparisonTitle,
      body: SignalBuilder(
        builder: (context) {
          final vm = _viewModel;
          if (vm.state.value is ViewError) {
            return AppErrorState(
              title: l10n.errorStateTitle,
              message: l10n.errorStateMessage,
              errorLabel: l10n.errorLabel,
              retryLabel: l10n.retry,
              onRetry: vm.init,
            );
          }
          if (vm.state.value is ViewLoading) {
            return Center(child: AppText(l10n.commonLoading));
          }
          final maxHeaderHeight = MediaQuery.sizeOf(context).height * 0.55;
          return AppScrollAwareSection(
            forceVisible: _headerFocused,
            header: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeaderHeight),
              // Скролл длинного выбора активов не должен прятать шапку
              // (24.17): уведомления внутреннего списка гасятся здесь.
              child: NotificationListener<ScrollNotification>(
                onNotification: (_) => true,
                child: SingleChildScrollView(
                  child: Focus(
                    onFocusChange: (focused) {
                      if (_headerFocused != focused) {
                        setState(() => _headerFocused = focused);
                      }
                    },
                    child: AppSection(
                      header: l10n.comparisonSelectTitle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 28.6: выбор активов — сворачиваемый мультиселект
                          // как в Операциях; по умолчанию список свёрнут и не
                          // занимает пол-экрана.
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: MergeSemantics(
                              child: Semantics(
                                expanded: _filtersExpanded,
                                child: AppButton(
                                  label: _filtersExpanded
                                      ? l10n.comparisonFiltersHide
                                      : l10n.comparisonFiltersShow,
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
                          if (_filtersExpanded) ...[
                            const SizedBox(height: AppSpacing.xs),
                            AppText(l10n.comparisonSelectHint),
                            const SizedBox(height: AppSpacing.xs),
                            AppMultiSelect<int>(
                              items: [
                                for (final asset in vm.assets.value)
                                  AppSelectItem(
                                    value: asset.id,
                                    label: asset.name,
                                  ),
                              ],
                              values: vm.selected.value,
                              placeholder: l10n.comparisonAssetsPlaceholder,
                              doneLabel: l10n.commonDone,
                              showReset: false,
                              minSelected: AssetComparisonViewModel.minAssets,
                              maxSelected: AssetComparisonViewModel.maxAssets,
                              onChanged: vm.setSelectedAssets,
                            ),
                          ],
                          if (vm.ready) ...[
                            const SizedBox(height: AppSpacing.sm),
                            // Табы режима всегда выше поля периода (23.9).
                            AppSegmentedControl<AssetComparisonMode>(
                              segments: [
                                AppSegment(
                                  value: AssetComparisonMode.absolute,
                                  label: l10n.comparisonModeAbsolute,
                                ),
                                AppSegment(
                                  value: AssetComparisonMode.normalized,
                                  label: l10n.comparisonModeNormalized,
                                ),
                              ],
                              selected: {vm.mode.value},
                              onSelectionChanged: (values) =>
                                  vm.setMode(values.first),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppPeriodField(
                              value: vm.effectiveRange,
                              today: vm.today,
                              earliest: vm.earliestDate.value,
                              onSelected: (selection) {
                                if (selection.preset ==
                                    AppPeriodPreset.custom) {
                                  vm.setRange(selection.range);
                                } else {
                                  vm.setPeriod(switch (selection.preset) {
                                    AppPeriodPreset.month =>
                                      AnalyticsPeriod.month,
                                    AppPeriodPreset.year =>
                                      AnalyticsPeriod.year,
                                    _ => AnalyticsPeriod.all,
                                  });
                                }
                              },
                              onChanged: vm.setRange,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            child: AppListView(
              children: [
                if (!vm.ready) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppEmptyState(
                    title: l10n.comparisonNoAssets,
                    message: l10n.comparisonSelectHint,
                    icon: shadcn.LucideIcons.gitCompare,
                    actionLabel: l10n.comparisonGoAssets,
                    onAction: () => context.go(AppRoutes.assets),
                  ),
                ] else if (vm.series.value.isEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: AppText(l10n.comparisonEmpty),
                  ),
                ] else ...[
                  const SizedBox(height: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: AppChartFrame(
                      title: l10n.comparisonChartTitle,
                      subtitle: vm.mode.value == AssetComparisonMode.normalized
                          ? l10n.comparisonChartBase
                          : null,
                      accessibleSummary: _summary(l10n, vm),
                      child: AppLineChart(
                        series: _chartSeries(vm),
                        accessibleSummary: _summary(l10n, vm),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: AppChartLegend(
                      items: [
                        for (var i = 0; i < vm.series.value.length; i++)
                          AppChartLegendItem(
                            label: vm.series.value[i].asset.name,
                            colorKey: _colorAt(i),
                            dashed: i.isOdd,
                          ),
                      ],
                    ),
                  ),
                  AppSection(
                    header: l10n.comparisonTableTitle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final item in vm.series.value) ...[
                          AppText(item.asset.name),
                          for (var j = 0; j < item.points.length; j++)
                            MergeSemantics(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: AppText(
                                      '${item.points[j].date.day.toString().padLeft(2, '0')}.'
                                      '${item.points[j].date.month.toString().padLeft(2, '0')}.'
                                      '${(item.points[j].date.year % 100).toString().padLeft(2, '0')}',
                                    ),
                                  ),
                                  AppText(vm.valueText(item, j)),
                                ],
                              ),
                            ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  List<AppLineChartSeries> _chartSeries(AssetComparisonViewModel vm) {
    final result = <AppLineChartSeries>[];
    for (var i = 0; i < vm.series.value.length; i++) {
      final item = vm.series.value[i];
      if (item.points.isEmpty) continue;
      result.add(
        AppLineChartSeries(
          id: '${item.asset.id}',
          label: item.asset.name,
          colorKey: _colorAt(i),
          dashed: i.isOdd,
          points: [
            for (var j = 0; j < item.points.length; j++)
              AppChartPoint(
                x: DateTime(
                  item.points[j].date.year,
                  item.points[j].date.month,
                  item.points[j].date.day,
                ),
                y: item.values[j],
                label:
                    '${item.points[j].date.day.toString().padLeft(2, '0')}.'
                    '${item.points[j].date.month.toString().padLeft(2, '0')}.'
                    '${(item.points[j].date.year % 100).toString().padLeft(2, '0')}',
                valueText: vm.valueText(item, j),
              ),
          ],
        ),
      );
    }
    return result;
  }

  String _summary(AppLocalizations l10n, AssetComparisonViewModel vm) {
    final parts = <String>[];
    for (final item in vm.series.value) {
      if (item.values.isEmpty) continue;
      final values = item.values;
      final minIndex = values.indexOf(values.reduce((a, b) => a < b ? a : b));
      final maxIndex = values.indexOf(values.reduce((a, b) => a > b ? a : b));
      parts.add(
        l10n.comparisonSummaryLine(
          item.asset.name,
          vm.lastValueText(item),
          vm.valueText(item, minIndex),
          vm.valueText(item, maxIndex),
        ),
      );
    }
    return '${_effectivePeriodLabel(l10n, vm)}. ${parts.join('; ')}';
  }

  AppChartSeriesKey _colorAt(int index) => const [
    AppChartSeriesKey.netWorth,
    AppChartSeriesKey.expense,
    AppChartSeriesKey.assets,
  ][(index ~/ 2) % 3];

  /// Пресет — словом, произвольный диапазон — только даты (22.37).
  String _effectivePeriodLabel(
    AppLocalizations l10n,
    AssetComparisonViewModel vm,
  ) {
    if (vm.customRange.value == null) {
      return _periodLabel(l10n, vm.period.value);
    }
    const formatter = DateFormatter();
    final range = vm.effectiveRange;
    return '${formatter.format(range.start)}–${formatter.format(range.end)}';
  }

  String _periodLabel(AppLocalizations l10n, AnalyticsPeriod value) =>
      switch (value) {
        AnalyticsPeriod.month => l10n.analyticsPeriodMonth,
        AnalyticsPeriod.threeMonths => l10n.analyticsPeriodThreeMonths,
        AnalyticsPeriod.sixMonths => l10n.analyticsPeriodSixMonths,
        AnalyticsPeriod.year => l10n.analyticsPeriodYear,
        AnalyticsPeriod.all => l10n.analyticsPeriodAll,
      };
}
