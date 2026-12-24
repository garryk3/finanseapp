import 'dart:async';

import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/features/assets/domain/asset.dart';
import 'package:finanseapp/core/features/assets/ui/assets_view_model.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_asset_list_tile.dart';
import 'package:finanseapp/uikit/app_empty_state.dart';
import 'package:finanseapp/uikit/app_entity_color.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/uikit/app_floating_action_button.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_popup_menu.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_scroll_aware_header.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_search_field.dart';
import 'package:finanseapp/uikit/app_switch.dart';
import 'package:finanseapp/uikit/app_skeleton.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Активы: единый каталог с поиском, видом, архивом и созданием (5.3).
class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key, required this.viewModel});

  final AssetsViewModel viewModel;

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  late AssetsViewModel _viewModel = widget.viewModel;
  final _search = TextEditingController();
  final GlobalKey _fabKey = GlobalKey();
  bool _headerFocused = false;

  @override
  void initState() {
    super.initState();
    _viewModel.init();
  }

  @override
  void didUpdateWidget(covariant AssetsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      unawaited(oldWidget.viewModel.dispose());
      _search.clear();
      _viewModel = widget.viewModel..init();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    unawaited(_viewModel.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      title: l10n.navAssets,
      // FAB с подписью «Актив» открывает меню выбора типа (22.13).
      floatingActionButton: AppFloatingActionButton(
        key: _fabKey,
        icon: shadcn.LucideIcons.plus,
        tooltip: l10n.assetsAddAsset,
        label: l10n.assetsFabLabel,
        onPressed: _addAsset,
      ),
      body: SignalBuilder(
        builder: (context) {
          final vm = _viewModel;
          final showFilters = vm.total.value > 0 || vm.filtersActive;
          final data = vm.state.value;
          final listEmpty =
              data is ViewData<List<AssetSnapshot>> && data.value.isEmpty;
          final archivedOnly =
              listEmpty && vm.total.value > 0 && !vm.filtersActive;
          return AppScrollAwareSection(
            forceVisible: _headerFocused || vm.query.value.trim().isNotEmpty,
            header: Focus(
              onFocusChange: (focused) {
                if (_headerFocused != focused) {
                  setState(() => _headerFocused = focused);
                }
              },
              child: showFilters
                  ? Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            // Поиск и селект вида актива на одном уровне
                            // (22.45): широкая ширина — в ряд (поиск шире
                            // селекта), узкая — друг под другом во всю ширину.
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final searchField = AppSearchField(
                                  controller: _search,
                                  label: l10n.assetsSearchLabel,
                                  hint: l10n.assetsSearchHint,
                                  onChanged: vm.setQuery,
                                  onClear: () => vm.setQuery(''),
                                  clearTooltip: l10n.assetsSearchClear,
                                );
                                final kindSelect = AppSelect<AssetKind?>(
                                  label: l10n.assetsFilterKindLabel,
                                  value: vm.kind.value,
                                  hint: l10n.assetsFilterAll,
                                  items: [
                                    AppSelectItem<AssetKind?>(
                                      value: null,
                                      label: l10n.assetsFilterAll,
                                    ),
                                    AppSelectItem<AssetKind?>(
                                      value: AssetKind.account,
                                      label: l10n.assetKindAccount,
                                    ),
                                    AppSelectItem<AssetKind?>(
                                      value: AssetKind.investment,
                                      label: l10n.assetKindInvestment,
                                    ),
                                    AppSelectItem<AssetKind?>(
                                      value: AssetKind.property,
                                      label: l10n.assetKindProperty,
                                    ),
                                  ],
                                  onChanged: vm.setKind,
                                );
                                if (constraints.maxWidth <
                                    AppSpacing.twoColumnBreakpoint) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      searchField,
                                      const SizedBox(height: AppSpacing.sm),
                                      kindSelect,
                                    ],
                                  );
                                }
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 2, child: searchField),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(child: kindSelect),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          // «Только активные» — switch (22.39): ON —
                          // только активные (showArchived=false), OFF —
                          // с архивными. Отдельной кнопки «Сбросить
                          // фильтры» нет (22.68): каждый фильтр
                          // сбрасывается своим контролом; общий сброс —
                          // действие пустого состояния выборки ниже.
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: AppSwitch(
                              label: l10n.assetsArchivedHide,
                              value: !vm.showArchived.value,
                              onChanged: (activeOnly) =>
                                  vm.setShowArchived(!activeOnly),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            child: switch (vm.state.value) {
              ViewLoading() => AppScrollAwarePadded(
                child: Padding(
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
              ),
              ViewError() => AppScrollAwarePadded(
                child: AppErrorState(
                  title: l10n.errorStateTitle,
                  message: l10n.errorStateMessage,
                  errorLabel: l10n.errorLabel,
                  retryLabel: l10n.retry,
                  onRetry: vm.retry,
                ),
              ),
              ViewData(:final value) =>
                value.isEmpty
                    ? AppScrollAwarePadded(
                        child: vm.filtersActive
                            ? AppEmptyState(
                                icon: shadcn.LucideIcons.searchX,
                                title: l10n.assetsFilteredEmptyTitle,
                                message: l10n.assetsFilteredEmptyMessage,
                                actionLabel: l10n.assetsResetFilters,
                                onAction: _resetFilters,
                              )
                            : archivedOnly
                            ? AppEmptyState(
                                icon: shadcn.LucideIcons.archive,
                                title: l10n.assetsAllArchivedTitle,
                                message: l10n.assetsAllArchivedMessage,
                                actionLabel: l10n.assetsShowArchivedAction,
                                onAction: () => vm.setShowArchived(true),
                              )
                            // 22.13: кнопки «Добавить актив» в пустом
                            // состоянии нет — создание только FAB «Актив».
                            : AppEmptyState(
                                icon: shadcn.LucideIcons.wallet,
                                title: l10n.assetsEmptyTitle,
                                message: l10n.assetsEmptyMessage,
                              ),
                      )
                    : AppListView.builder(
                        itemCount: value.length,
                        itemBuilder: (context, index) {
                          final snapshot = value[index];
                          final asset = snapshot.asset;
                          final base = vm.baseEquivalent(snapshot);
                          return AppAssetListTile(
                            key: ValueKey(asset.id),
                            name: asset.name,
                            kindLabel: _kindLabel(l10n, asset.kind),
                            amountText: vm.formatAmount(snapshot.currentValue),
                            baseAmountText:
                                base.text ??
                                (base.unavailable
                                    ? l10n.assetBaseUnavailable
                                    : null),
                            icon: _kindIcon(asset.kind),
                            iconColor: vm.assetColorKey(asset) == null
                                ? null
                                : resolveEntityColor(
                                    context,
                                    vm.assetColorKey(asset),
                                  ),
                            archived: asset.archivedAt != null,
                            archivedLabel: l10n.accountArchivedBadge,
                            onTap: () => context.push(
                              AppRoutes.assetDetailsPath(asset.id),
                            ),
                          );
                        },
                      ),
            },
          );
        },
      ),
    );
  }

  void _resetFilters() {
    _search.clear();
    FocusScope.of(context).unfocus();
    _viewModel.resetFilters();
  }

  /// Меню выбора типа актива у FAB (22.13): якорный попап вместо диалога.
  Future<void> _addAsset() async {
    final l10n = AppLocalizations.of(context);
    final kind = await showAppPopupMenuFrom<String>(
      context: context,
      anchorKey: _fabKey,
      items: [
        AppPopupMenuItem(
          value: 'account',
          label: l10n.assetsAddAccount,
          icon: shadcn.LucideIcons.wallet,
        ),
        AppPopupMenuItem(
          value: 'investment',
          label: l10n.assetsAddInvestment,
          icon: shadcn.LucideIcons.trendingUp,
        ),
        AppPopupMenuItem(
          value: 'property',
          label: l10n.assetsAddProperty,
          icon: shadcn.LucideIcons.house,
        ),
      ],
    );
    if (!mounted || kind == null) return;
    context.push(switch (kind) {
      'account' => AppRoutes.accountNew,
      'investment' => AppRoutes.investmentNew,
      _ => AppRoutes.propertyNew,
    });
  }

  static String _kindLabel(AppLocalizations l10n, AssetKind kind) =>
      switch (kind) {
        AssetKind.account => l10n.assetKindAccount,
        AssetKind.investment => l10n.assetKindInvestment,
        AssetKind.property => l10n.assetKindProperty,
      };

  static IconData _kindIcon(AssetKind kind) => switch (kind) {
    AssetKind.account => shadcn.LucideIcons.wallet,
    AssetKind.investment => shadcn.LucideIcons.trendingUp,
    AssetKind.property => shadcn.LucideIcons.house,
  };
}
