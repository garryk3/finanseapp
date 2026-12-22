import 'dart:async';
import 'dart:developer' as developer;

import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/database/app_database.dart';
import 'package:finanseapp/core/database/daos/cashflow_dao.dart';
import 'package:finanseapp/core/domain/common/currency.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/money.dart';
import 'package:finanseapp/core/domain/common/money_math.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/cashflow/logic/cashflow_commands.dart';
import 'package:finanseapp/core/features/cashflow/logic/linked_cashflow_writer.dart';
import 'package:finanseapp/core/features/categories/domain/category.dart';
import 'package:finanseapp/core/features/currencies/domain/currency_repository.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/features/recurring/domain/recurring_rule.dart';
import 'package:finanseapp/core/features/recurring/logic/recurring_schedule.dart';
import 'package:rational/rational.dart';

/// Итог одного прогона генерации (BR-RC-11).
final class RecurringGenerationReport {
  const RecurringGenerationReport({
    required this.generated,
    required this.pending,
    this.generatedOperations = const [],
  });

  const RecurringGenerationReport.empty()
    : generated = 0,
      pending = const [],
      generatedOperations = const [];

  final int generated;
  final List<RecurringPending> pending;

  /// Созданные за прогон автооперации (23.11): для ленты уведомлений.
  final List<RecurringGeneratedOperation> generatedOperations;
}

/// Созданная генератором автооперация (не ручная запись пользователя).
final class RecurringGeneratedOperation {
  const RecurringGeneratedOperation({
    required this.ruleId,
    required this.cashflowEntryId,
    required this.occurredOn,
    required this.strategy,
    required this.amountMinor,
    required this.currencyCode,
    required this.kind,
    this.transactionId,
  });

  final int ruleId;
  final int cashflowEntryId;
  final int? transactionId;
  final LocalDate occurredOn;
  final RecurringStrategy strategy;
  final int amountMinor;
  final String currencyCode;
  final CashflowKind kind;
}

/// Период, который правило не смогло сгенерировать.
final class RecurringPending {
  const RecurringPending({
    required this.ruleId,
    required this.date,
    required this.reason,
  });

  final int ruleId;
  final LocalDate date;
  final RecurringPendingReason reason;
}

/// Причина отложенного периода; UI показывает её без сети (D5).
enum RecurringPendingReason {
  rateUnavailable,
  negativeBalance,
  categoryUnavailable,
  assetArchived,
  validation,
}

/// Комментарий операций капитализации; data-строка, не UI-строка.
const depositInterestComment = 'Капитализация процентов';

/// Генератор операций по активным правилам (BR-RC-3…6, BR-RC-9…11).
///
/// Никогда не ходит в сеть: курс берётся только из кэша на точную дату;
/// без курса период откладывается. Ошибка одного правила не мешает остальным,
/// [run] не бросает исключения.
final class RecurringGenerator {
  RecurringGenerator({
    required this.db,
    required this.rateRepository,
    required this.currencyRepository,
  });

  final AppDatabase db;
  final ExchangeRateRepository rateRepository;
  final CurrencyRepository currencyRepository;

  /// Генерирует все непогашенные периоды в хронологическом порядке.
  Future<RecurringGenerationReport> run({int chunkSize = 200}) async {
    var generated = 0;
    final pending = <RecurringPending>[];
    final generatedOperations = <RecurringGeneratedOperation>[];
    try {
      final assets = await _assetsById();
      final accountDetails = await _accountDetailsById();
      final currencies = await _currenciesByCode();
      await _reconcileDepositInterest(assets, accountDetails, pending);

      final rules = await db.recurringDao.activeRules();
      if (rules.isEmpty) {
        return RecurringGenerationReport(
          generated: generated,
          pending: pending,
          generatedOperations: generatedOperations,
        );
      }
      final today = db.today();
      final tasks = <_PeriodTask>[];

      for (final rule in rules) {
        if (rule.strategy == RecurringStrategy.fixed &&
            rule.amountMinor == null) {
          continue;
        }
        if (rule.strategy == RecurringStrategy.depositInterest &&
            (rule.accountId == null ||
                !accountDetails.containsKey(rule.accountId))) {
          continue;
        }

        final archived = _isArchived(rule, assets);
        if (archived) {
          final start = RecurringSchedule.nextPayment(
            startDate: rule.startDate,
            endDate: rule.endDate,
            lastGeneratedPeriod: rule.lastGeneratedPeriod,
            firstPeriodOffset: _offsetFor(rule.strategy),
          );
          if (start != null) {
            pending.add(
              RecurringPending(
                ruleId: rule.id,
                date: start,
                reason: RecurringPendingReason.assetArchived,
              ),
            );
          }
          continue;
        }

        final dates = RecurringSchedule.dueDates(
          startDate: rule.startDate,
          endDate: rule.endDate,
          today: today,
          lastGeneratedPeriod: rule.lastGeneratedPeriod,
          firstPeriodOffset: _offsetFor(rule.strategy),
        );
        for (final date in dates) {
          tasks.add(_PeriodTask(rule: rule, date: date));
        }
      }

      tasks.sort(_compareTasks);
      var processed = 0;
      final stoppedRules = <int>{};
      for (final task in tasks) {
        if (stoppedRules.contains(task.rule.id)) continue;
        processed++;
        final result = await _generatePeriod(
          task: task,
          currencies: currencies,
          accountDetails: accountDetails,
          generatedOperations: generatedOperations,
        );
        if (result == _PeriodResult.created) {
          generated++;
        } else if (result != _PeriodResult.skipped) {
          pending.add(
            RecurringPending(
              ruleId: task.rule.id,
              date: task.date,
              reason: _reasonFor(result),
            ),
          );
          // Остальные периоды правила ждут следующего прогона (D5).
          stoppedRules.add(task.rule.id);
        }
        if (processed % chunkSize == 0) {
          await Future<void>.delayed(Duration.zero);
        }
      }
    } catch (error, stackTrace) {
      developer.log(
        'Recurring generation stopped',
        name: 'recurring.generator',
        error: error,
        stackTrace: stackTrace,
      );
    }
    return RecurringGenerationReport(
      generated: generated,
      pending: pending,
      generatedOperations: generatedOperations,
    );
  }

  /// Создаёт/восстанавливает автоправило процентов для каждого активного
  /// вклада со ставкой > 0 и останавливает его при ставке 0/архиве (BR-RC-9).
  Future<void> _reconcileDepositInterest(
    Map<int, AssetRow> assets,
    Map<int, AccountDetailRow> details,
    List<RecurringPending> pending,
  ) async {
    // Категория находится по системному флагу (22.10), а не по имени:
    // переименование пользователем автоначисления не останавливает.
    final categoryId = await db.referencesDao
        .findActiveDepositInterestCategoryId();
    for (final detail in details.values) {
      final asset = assets[detail.assetId];
      if (asset == null) continue;
      final active = asset.archivedAt == null;
      if (!active || detail.annualRate <= Decimal.zero) {
        try {
          await db.recurringDao.softDeleteDepositInterestRule(detail.assetId);
        } catch (error, stackTrace) {
          developer.log(
            'Не удалось остановить начисление процентов',
            name: 'recurring.generator',
            error: error,
            stackTrace: stackTrace,
          );
        }
        continue;
      }
      if (categoryId == null) {
        // Категория архивирована или отсутствует: останавливаем существующее
        // правило, чтобы оно не начисляло по устаревшим зеркальным полям
        // (например, после endDate). Маркер сохраняется для восстановления.
        try {
          await db.recurringDao.softDeleteDepositInterestRule(detail.assetId);
        } catch (error, stackTrace) {
          developer.log(
            'Не удалось приостановить проценты без категории',
            name: 'recurring.generator',
            error: error,
            stackTrace: stackTrace,
          );
        }
        final existing = await db.recurringDao.findDepositInterestRule(
          detail.assetId,
          includeDeleted: true,
        );
        pending.add(
          RecurringPending(
            ruleId: existing?.id ?? 0,
            date: db.today(),
            reason: RecurringPendingReason.categoryUnavailable,
          ),
        );
        continue;
      }
      try {
        await db.recurringDao.upsertDepositInterestRule(
          accountId: detail.assetId,
          categoryId: categoryId,
          currencyCode: asset.currencyCode,
          startDate: detail.startDate,
          endDate: detail.endDate,
        );
      } catch (error, stackTrace) {
        developer.log(
          'Не удалось обновить автоправило процентов',
          name: 'recurring.generator',
          error: error,
          stackTrace: stackTrace,
        );
        pending.add(
          RecurringPending(
            ruleId: 0,
            date: db.today(),
            reason: RecurringPendingReason.validation,
          ),
        );
      }
    }
  }

  /// Возвращает причину отложенного периода или null, если он создан/пропущен.
  Future<_PeriodResult> _generatePeriod({
    required _PeriodTask task,
    required Map<String, Currency> currencies,
    required Map<int, AccountDetailRow> accountDetails,
    required List<RecurringGeneratedOperation> generatedOperations,
  }) async {
    final rule = task.rule;
    final date = task.date;
    try {
      final existing = await db.recurringDao.findGeneratedEntry(rule.id, date);
      if (existing != null) {
        // Пользователь мог удалить операцию: повторно не создаём (BR-RC-4).
        await _moveMarker(rule.id, date);
        return _PeriodResult.skipped;
      }

      final currency = currencies[rule.currencyCode] ?? _fallbackCurrency(rule);
      final int amountMinor;
      final String? comment;
      if (rule.strategy == RecurringStrategy.depositInterest) {
        final detail = accountDetails[rule.accountId!];
        if (detail == null || detail.annualRate <= Decimal.zero) {
          return _PeriodResult.skipped;
        }
        final balanceMinor = await db.transactionsDao.balanceAsOfMinor(
          rule.accountId!,
          date,
        );
        if (balanceMinor <= 0) {
          await _moveMarker(rule.id, date);
          return _PeriodResult.skipped;
        }
        final balance = Money(
          minorUnits: balanceMinor,
          currencyCode: rule.currencyCode,
        );
        final interest = MoneyMath.fromRational(
          MoneyMath.toDecimal(balance, currency).toRational() *
              detail.annualRate.toRational() /
              Rational.fromInt(1200),
          currency,
        );
        if (interest.minorUnits <= 0) {
          await _moveMarker(rule.id, date);
          return _PeriodResult.skipped;
        }
        amountMinor = interest.minorUnits;
        comment = depositInterestComment;
      } else {
        amountMinor = rule.amountMinor!;
        comment = rule.comment;
      }

      final rate = await _rateFor(rule.currencyCode, date);
      if (rate == null) return _PeriodResult.rateUnavailable;

      final amount = Money(
        minorUnits: amountMinor,
        currencyCode: rule.currencyCode,
      );
      final rubMinor = CashflowCommands.rubAmount(
        amount,
        currency,
        rate,
      ).minorUnits;

      late int cashflowEntryId;
      int? transactionId;
      await db.transaction(() async {
        if (rule.affectsBalance && rule.accountId != null) {
          cashflowEntryId = await LinkedCashflowWriter(db).create(
            kind: rule.kind,
            categoryId: rule.categoryId,
            amount: amount,
            occurredOn: date,
            rateToRub: rate,
            amountRubMinor: rubMinor,
            accountId: rule.accountId!,
            propertyId: rule.propertyId,
            recurringRuleId: rule.id,
            comment: comment,
          );
          final entry = await (db.select(
            db.cashflowEntries,
          )..where((e) => e.id.equals(cashflowEntryId))).getSingleOrNull();
          transactionId = entry?.assetTransactionId;
        } else {
          cashflowEntryId = await db.cashflowDao.create(
            CashflowEntryInput(
              kind: rule.kind,
              categoryId: rule.categoryId,
              amountMinor: amount.minorUnits,
              currencyCode: rule.currencyCode,
              occurredOn: date,
              rateToRub: rate,
              amountRubMinor: rubMinor,
              affectsBalance: false,
              comment: comment,
              propertyId: rule.propertyId,
              accountId: rule.accountId,
              recurringRuleId: rule.id,
            ),
          );
        }
        await db.recurringDao.updateLastGeneratedPeriod(
          rule.id,
          RecurringSchedule.periodKey(date),
        );
      });
      generatedOperations.add(
        RecurringGeneratedOperation(
          ruleId: rule.id,
          cashflowEntryId: cashflowEntryId,
          transactionId: transactionId,
          occurredOn: date,
          strategy: rule.strategy,
          amountMinor: amountMinor,
          currencyCode: rule.currencyCode,
          kind: rule.kind,
        ),
      );
      return _PeriodResult.created;
    } on DomainException catch (error) {
      developer.log(
        'Recurring period rejected',
        name: 'recurring.generator',
        error: error,
      );
      return _mapError(error);
    } catch (error, stackTrace) {
      developer.log(
        'Recurring period failed',
        name: 'recurring.generator',
        error: error,
        stackTrace: stackTrace,
      );
      return _PeriodResult.validation;
    }
  }

  Future<void> _moveMarker(int ruleId, LocalDate date) => db.transaction(
    () => db.recurringDao.updateLastGeneratedPeriod(
      ruleId,
      RecurringSchedule.periodKey(date),
    ),
  );

  Future<Decimal?> _rateFor(String currencyCode, LocalDate date) async {
    if (currencyCode == 'RUB') return Decimal.one;
    final rate = await rateRepository.find(currencyCode, date);
    return rate?.rateToRub;
  }

  Future<Map<int, AssetRow>> _assetsById() async {
    final rows = await db.select(db.assets).get();
    return {for (final row in rows) row.id: row};
  }

  Future<Map<int, AccountDetailRow>> _accountDetailsById() async {
    final rows = await db.assetsDao.allAccountDetails();
    return {for (final row in rows) row.assetId: row};
  }

  Future<Map<String, Currency>> _currenciesByCode() async {
    final rows = await currencyRepository.watchAll().first;
    return {for (final row in rows) row.code: row};
  }

  static int _offsetFor(RecurringStrategy strategy) =>
      strategy == RecurringStrategy.fixed ? 0 : 1;

  static bool _isArchived(
    RecurringCashflowRuleRow rule,
    Map<int, AssetRow> assets,
  ) {
    final targetId = rule.accountId ?? rule.propertyId;
    if (targetId == null) return false;
    final asset = assets[targetId];
    return asset == null || asset.archivedAt != null;
  }

  static Currency _fallbackCurrency(RecurringCashflowRuleRow rule) => Currency(
    code: rule.currencyCode,
    name: rule.currencyCode,
    fractionDigits: 2,
    isPreset: true,
    isEnabled: true,
  );

  static int _compareTasks(_PeriodTask left, _PeriodTask right) {
    final byDate = left.date.compareTo(right.date);
    if (byDate != 0) return byDate;
    final byStrategy = left.rule.strategy.index.compareTo(
      right.rule.strategy.index,
    );
    if (byStrategy != 0) return byStrategy;
    return left.rule.id.compareTo(right.rule.id);
  }

  static _PeriodResult _mapError(DomainException error) {
    if (error.code == DomainErrorCode.negativeBalance) {
      return _PeriodResult.negativeBalance;
    }
    final keys = error.fieldErrors.values;
    if (keys.any(_categoryErrorKeys.contains)) {
      return _PeriodResult.categoryUnavailable;
    }
    return _PeriodResult.validation;
  }

  static RecurringPendingReason _reasonFor(_PeriodResult result) =>
      switch (result) {
        _PeriodResult.rateUnavailable => RecurringPendingReason.rateUnavailable,
        _PeriodResult.negativeBalance => RecurringPendingReason.negativeBalance,
        _PeriodResult.categoryUnavailable =>
          RecurringPendingReason.categoryUnavailable,
        _ => RecurringPendingReason.validation,
      };

  static const _categoryErrorKeys = {
    'validationCategoryArchived',
    'validationCategoryNotFound',
    'validationCategoryKindMismatch',
  };
}

final class _PeriodTask {
  const _PeriodTask({required this.rule, required this.date});

  final RecurringCashflowRuleRow rule;
  final LocalDate date;
}

enum _PeriodResult {
  created,
  skipped,
  rateUnavailable,
  negativeBalance,
  categoryUnavailable,
  validation,
}
