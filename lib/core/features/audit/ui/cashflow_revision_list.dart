import 'package:finanseapp/app/theme/app_spacing.dart';
import 'package:finanseapp/app/theme/app_theme.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/revision.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_entry_revision.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:finanseapp/uikit/app_divider.dart';
import 'package:finanseapp/uikit/app_text.dart';
import 'package:flutter/widgets.dart';

/// Append-only список ревизий дохода/расхода (7.1/7.3): строки выровнены
/// по левому краю, с вертикальным padding и разделителями — как
/// [AssetRevisionList] (24.15).
class CashflowRevisionList extends StatelessWidget {
  const CashflowRevisionList({
    super.key,
    required this.revisions,
    required this.formatMoney,
  });

  final List<CashflowEntryRevision> revisions;
  final String Function(Money) formatMoney;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (revisions.isEmpty) {
      return AppText(l10n.revisionEmpty);
    }
    final theme = AppTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < revisions.length; i++) ...[
          if (i > 0) const AppDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  '${l10n.revisionLabel(revisions[i].revisionNo)} · '
                  '${_actionLabel(l10n, revisions[i].action)}',
                  style: theme.textTheme.titleSmall,
                ),
                AppText(
                  '${const DateFormatter().format(LocalDate.fromDateTime(revisions[i].changedAt.toLocal()))} · '
                  '${formatMoney(revisions[i].snapshot.amountRub)}',
                  style: theme.textTheme.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String _actionLabel(AppLocalizations l10n, RevisionAction action) =>
      switch (action) {
        RevisionAction.create => l10n.revisionActionCreate,
        RevisionAction.edit => l10n.revisionActionEdit,
        RevisionAction.delete => l10n.revisionActionDelete,
        RevisionAction.restore => l10n.revisionActionRestore,
      };
}
