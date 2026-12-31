import 'package:glfuikit/glfuikit.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/revision.dart';
import 'package:finanseapp/core/features/cashflow/domain/cashflow_entry_revision.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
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
    return AppRevisionList(
      emptyText: l10n.revisionEmpty,
      items: [
        for (final revision in revisions)
          AppRevisionItem(
            title:
                '${l10n.revisionLabel(revision.revisionNo)} · '
                '${_actionLabel(l10n, revision.action)}',
            subtitle:
                '${const DateFormatter().format(LocalDate.fromDateTime(revision.changedAt.toLocal()))} · '
                '${formatMoney(revision.snapshot.amountRub)}',
          ),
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
