import 'dart:async';

import 'package:finanseapp/app/app_restart.dart';
import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/features/backup/logic/backup_view_model.dart';
import 'package:finanseapp/core/features/settings/domain/display_settings_repository.dart';
import 'package:finanseapp/core/features/settings/logic/update_check_view_model.dart';
import 'package:finanseapp/core/features/settings/ui/settings_view_model.dart';
import 'package:finanseapp/core/features/settings/ui/widgets/backup_section.dart';
import 'package:finanseapp/core/features/settings/ui/widgets/update_section.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_list_tile.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_select.dart';
import 'package:finanseapp/uikit/app_switch.dart';
import 'package:finanseapp/uikit/app_text_field.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Настройки: базовая валюта и вход в «О приложении» (10.3).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.viewModel,
    required this.backupViewModel,
    required this.updateViewModel,
  });

  final SettingsViewModel viewModel;
  final BackupViewModel backupViewModel;
  final UpdateCheckViewModel updateViewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  late SettingsViewModel _viewModel = widget.viewModel;
  final TextEditingController _taxController = TextEditingController();
  final FocusNode _taxFocus = FocusNode();
  EffectCleanup? _taxEffectCleanup;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _viewModel.init();
    widget.updateViewModel.init();
    // Поле ставки синхронизируется с загруженной VM-ставкой (22.19);
    // guard по равенству не трогает текст во время ввода.
    _taxEffectCleanup = effect(() {
      final text = '${_viewModel.taxRatePercent.value}';
      if (_taxController.text != text) _taxController.text = text;
    });
    _taxFocus.addListener(_onTaxFocusChanged);
  }

  void _onTaxFocusChanged() {
    if (!_taxFocus.hasFocus) unawaited(_viewModel.commitTaxRate());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      unawaited(_viewModel.commitTaxRate());
    }
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      oldWidget.viewModel.dispose();
      _viewModel = widget.viewModel..init();
    }
    if (!identical(oldWidget.updateViewModel, widget.updateViewModel)) {
      oldWidget.updateViewModel.dispose();
      widget.updateViewModel.init();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_viewModel.commitTaxRate());
    _taxFocus
      ..removeListener(_onTaxFocusChanged)
      ..dispose();
    _taxEffectCleanup?.call();
    _taxController.dispose();
    _viewModel.dispose();
    widget.updateViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      title: l10n.settingsTitle,
      body: SignalBuilder(
        builder: (context) {
          final base = _viewModel.baseCurrency.value;
          return AppListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              AppSection(
                header: l10n.settingsReportsSection,
                // Тот же паттерн, что в «Ещё» (22.12): карточка отделяет
                // пункт от фона в тёмной теме.
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: AppListTile(
                    title: l10n.baseCurrencyTitle,
                    subtitle: base == null
                        ? null
                        : '${base.code} · ${base.name}',
                    leading: const AppIcon(shadcn.LucideIcons.star),
                    onTap: () => context.push(AppRoutes.baseCurrency),
                  ),
                ),
              ),
              AppSection(
                header: l10n.settingsDisplaySection,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppSelect<AppThemePreference>(
                      label: l10n.settingsThemeLabel,
                      value: _viewModel.themePreference.value,
                      items: [
                        AppSelectItem<AppThemePreference>(
                          value: AppThemePreference.system,
                          label: l10n.settingsThemeSystem,
                        ),
                        AppSelectItem<AppThemePreference>(
                          value: AppThemePreference.light,
                          label: l10n.settingsThemeLight,
                        ),
                        AppSelectItem<AppThemePreference>(
                          value: AppThemePreference.dark,
                          label: l10n.settingsThemeDark,
                        ),
                      ],
                      onChanged: (value) =>
                          unawaited(_viewModel.setThemePreference(value)),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppSwitch(
                      value: _viewModel.amountsHidden.value,
                      label: l10n.settingsHideAmountsLabel,
                      onChanged: (value) =>
                          unawaited(_viewModel.setAmountsHidden(value)),
                    ),
                  ],
                ),
              ),
              AppSection(
                header: l10n.settingsTaxSection,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      label: l10n.settingsTaxRateLabel,
                      controller: _taxController,
                      focusNode: _taxFocus,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      errorText: _viewModel.taxRateInvalid.value
                          ? l10n.settingsTaxRateInvalid
                          : null,
                      onChanged: _viewModel.setTaxRateDraftRaw,
                      onSubmitted: (_) => unawaited(_viewModel.commitTaxRate()),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: AppListTile(
                        title: l10n.settingsKeyRatesTitle,
                        subtitle: l10n.settingsKeyRatesSubtitle,
                        leading: const AppIcon(shadcn.LucideIcons.percent),
                        onTap: () => context.push(AppRoutes.keyRates),
                      ),
                    ),
                  ],
                ),
              ),
              BackupSection(
                viewModel: widget.backupViewModel,
                onRestart: restartApp,
              ),
              UpdateSection(viewModel: widget.updateViewModel),
            ],
          );
        },
      ),
    );
  }
}
