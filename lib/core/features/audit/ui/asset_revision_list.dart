import 'package:glfuikit/glfuikit.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/revision.dart';
import 'package:finanseapp/core/features/transactions/domain/asset_transaction_revision.dart';
import 'package:finanseapp/core/features/transactions/logic/revision_diff.dart';
import 'package:finanseapp/core/presentation/date_formatter.dart';
import 'package:finanseapp/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// Append-only список ревизий операции с diff к предыдущей (6.3).
class AssetRevisionList extends StatelessWidget {
  const AssetRevisionList({super.key, required this.revisions});

  final List<AssetTransactionRevision> revisions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppRevisionList(
      emptyText: l10n.revisionEmpty,
      items: [
        for (var i = 0; i < revisions.length; i++)
          AppRevisionItem(
            title:
                '${l10n.revisionLabel(revisions[i].revisionNo)} · '
                '${_actionLabel(l10n, revisions[i])}',
            subtitle: _changedAt(revisions[i]),
            lines: _diffLines(l10n, i),
          ),
      ],
    );
  }

  String _changedAt(AssetTransactionRevision revision) => const DateFormatter()
      .format(LocalDate.fromDateTime(revision.changedAt.toLocal()));

  List<String> _diffLines(AppLocalizations l10n, int index) {
    if (index == 0) return const [];
    final diff = diffAssetTransactions(
      revisions[index - 1].snapshot,
      revisions[index].snapshot,
    );
    return [
      for (final change in diff)
        l10n.revisionDiffLine(
          _fieldLabel(l10n, change.field),
          _value(l10n, change.field, change.oldValue),
          _value(l10n, change.field, change.newValue),
        ),
    ];
  }

  static String _value(AppLocalizations l10n, String field, String raw) {
    if (field == 'kind') {
      return switch (raw) {
        'deposit' => l10n.transactionKindDeposit,
        'withdrawal' => l10n.transactionKindWithdrawal,
        'transferOut' => l10n.transactionKindTransferOut,
        'transferIn' => l10n.transactionKindTransferIn,
        _ => raw,
      };
    }
    return raw.isEmpty ? '—' : raw;
  }

  static String _actionLabel(
    AppLocalizations l10n,
    AssetTransactionRevision revision,
  ) => switch (revision.action) {
    RevisionAction.create => l10n.revisionActionCreate,
    RevisionAction.edit => l10n.revisionActionEdit,
    RevisionAction.delete => l10n.revisionActionDelete,
    RevisionAction.restore => l10n.revisionActionRestore,
  };

  static String _fieldLabel(AppLocalizations l10n, String field) =>
      switch (field) {
        'amount' => l10n.revisionFieldAmount,
        'date' => l10n.revisionFieldDate,
        'kind' => l10n.revisionFieldKind,
        'rate' => l10n.revisionFieldRate,
        'comment' => l10n.revisionFieldComment,
        _ => field,
      };
}
