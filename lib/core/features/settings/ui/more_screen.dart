import 'package:finanseapp/app/routes.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/core/features/settings/ui/more_view_model.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_card.dart';
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_list_tile.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// «Ещё»: точка входа в справочники/настройки/аудит. Секции добавляются
/// задачами 4.x–10.x; сейчас — защита приложения.
class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key, required this.viewModel});

  final MoreViewModel viewModel;

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  late MoreViewModel _viewModel = widget.viewModel;

  @override
  void didUpdateWidget(covariant MoreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      oldWidget.viewModel.dispose();
      _viewModel = widget.viewModel;
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppScaffold(
      title: l10n.navMore,
      body: SignalBuilder(
        builder: (context) => AppListView(
          padding: EdgeInsets.only(
            bottom:
                AppSpacing.xl + AppScaffold.bottomNavigationBarInsetOf(context),
          ),
          children: [
            // Группы пунктов — карточкой (22.12): в тёмной теме голые
            // строки сливались с фоном, а колонка без stretch центрировала
            // строки разной ширины (иконки/текст не на одной оси).
            AppSection(
              header: l10n.moreOverviewSection,
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppListTile(
                      title: l10n.analyticsTitle,
                      leading: const AppIcon(shadcn.LucideIcons.chartLine),
                      onTap: () => context.push(AppRoutes.analytics),
                    ),
                    const AppDivider(
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                    AppListTile(
                      title: l10n.comparisonTitle,
                      leading: const AppIcon(shadcn.LucideIcons.gitCompare),
                      onTap: () => context.push(AppRoutes.comparison),
                    ),
                    const AppDivider(
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                    AppListTile(
                      title: l10n.auditTitle,
                      leading: const AppIcon(shadcn.LucideIcons.history),
                      onTap: () => context.push(AppRoutes.audit),
                    ),
                  ],
                ),
              ),
            ),
            AppSection(
              header: l10n.moreReferencesSection,
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppListTile(
                      title: l10n.categoriesTitle,
                      leading: const AppIcon(shadcn.LucideIcons.shapes),
                      onTap: () =>
                          context.push(AppRoutes.categoriesPath('expense')),
                    ),
                    const AppDivider(
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                    AppListTile(
                      title: l10n.subgroupsTitle,
                      leading: const AppIcon(shadcn.LucideIcons.landmark),
                      onTap: () =>
                          context.push(AppRoutes.subgroupsPath('bank')),
                    ),
                    const AppDivider(
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                    AppListTile(
                      title: l10n.currenciesTitle,
                      leading: const AppIcon(
                        shadcn.LucideIcons.circleDollarSign,
                      ),
                      onTap: () => context.push(AppRoutes.currencies),
                    ),
                  ],
                ),
              ),
            ),
            AppSection(
              header: l10n.moreAppSection,
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppListTile(
                      title: l10n.settingsTitle,
                      leading: const AppIcon(shadcn.LucideIcons.settings),
                      onTap: () => context.push(AppRoutes.settings),
                    ),
                    const AppDivider(
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                    AppListTile(
                      title: l10n.aboutTitle,
                      leading: const AppIcon(shadcn.LucideIcons.info),
                      onTap: () => context.push(AppRoutes.about),
                    ),
                  ],
                ),
              ),
            ),
            AppSection(
              header: l10n.moreSecuritySection,
              child: AppCard(
                padding: EdgeInsets.zero,
                child: AppListTile(
                  title: l10n.appLockTitle,
                  leading: const AppIcon(shadcn.LucideIcons.lock),
                  onTap: () => context.push(AppRoutes.applockManage),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
