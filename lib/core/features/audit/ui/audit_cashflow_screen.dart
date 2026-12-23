import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/features/audit/ui/audit_cashflow_view_model.dart';
import 'package:finanseapp/core/features/audit/ui/cashflow_revision_list.dart';
import 'package:finanseapp/core/presentation/money_formatter.dart';
import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_button.dart';
import 'package:finanseapp/uikit/app_error_state.dart';
import 'package:finanseapp/uikit/app_icon.dart';
import 'package:finanseapp/uikit/app_list_view.dart';
import 'package:finanseapp/uikit/app_scaffold.dart';
import 'package:finanseapp/uikit/app_section.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:signals_flutter/signals_flutter.dart';

/// Аудит записи денежного потока (7.3).
class AuditCashflowScreen extends StatefulWidget {
  const AuditCashflowScreen({super.key, required this.viewModel});

  final AuditCashflowViewModel viewModel;

  @override
  State<AuditCashflowScreen> createState() => _AuditCashflowScreenState();
}

class _AuditCashflowScreenState extends State<AuditCashflowScreen> {
  late AuditCashflowViewModel _viewModel = widget.viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel.load();
  }

  @override
  void didUpdateWidget(covariant AuditCashflowScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      oldWidget.viewModel.dispose();
      _viewModel = widget.viewModel..load();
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
      title: l10n.cashflowAuditTitle,
      body: SignalBuilder(
        builder: (context) {
          final vm = _viewModel;
          if (vm.state.value is ViewError) {
            return AppErrorState(
              title: l10n.errorStateTitle,
              message: l10n.errorStateMessage,
              errorLabel: l10n.errorLabel,
              retryLabel: l10n.retry,
              onRetry: vm.load,
            );
          }
          if (vm.state.value is ViewLoading) {
            return Center(child: AppText(l10n.commonLoading));
          }
          return AppListView(
            children: [
              AppSection(
                header: l10n.cashflowAuditTitle,
                child: CashflowRevisionList(
                  revisions: vm.revisions.value,
                  formatMoney: _money,
                ),
              ),
              if (vm.canRestore) ...[
                const SizedBox(height: AppSpacing.md),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: AppButton(
                    label: l10n.auditRestore,
                    pending: vm.restoreBusy.value,
                    onPressed: vm.restoreBusy.value ? null : vm.restore,
                  ),
                ),
              ],
              if (vm.restoreFailed.value)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppIcon(
                        shadcn.LucideIcons.circleX,
                        size: 16,
                        color: AppTheme.of(context).colorScheme.error,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: AppText(
                          l10n.auditRestoreFailed,
                          style: AppTheme.of(context).textTheme.bodySmall
                              .copyWith(
                                color: AppTheme.of(context).colorScheme.error,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  static String _money(Money money) => const MoneyFormatter().format(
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
