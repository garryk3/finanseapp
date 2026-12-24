import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/key_rate_refresh_service.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:signals/signals.dart';

/// Экран ключевых ставок ЦБ РФ (26.7): список сохранённых ставок,
/// ручное добавление/редактирование и загрузка при отсутствии данных.
class KeyRatesViewModel {
  KeyRatesViewModel({required this.repository, required this.refreshService});

  final CbrKeyRateRepository repository;
  final KeyRateRefreshService refreshService;

  final Signal<ViewState<List<CbrKeyRate>>> state = signal(const ViewLoading());

  StreamSubscription<List<CbrKeyRate>>? _subscription;
  bool _disposed = false;
  bool _started = false;

  void init() {
    if (_started) return;
    _started = true;
    state.value = const ViewLoading();
    _subscription?.cancel();
    _subscription = repository.watchAll().listen(
      (rates) {
        if (_disposed) return;
        state.value = ViewData(rates);
      },
      onError: (Object _) {
        if (_disposed) return;
        state.value = const ViewError(DomainErrorCode.storageFailure);
      },
    );
    // Автозагрузка — только при отсутствии данных за текущий месяц/год;
    // явный повтор из ошибки передаёт force: true.
    unawaited(refresh());
  }

  Future<void> refresh({bool force = false}) async {
    await refreshService.refreshIfNeeded(force: force);
  }

  Future<Result<void>> saveManual(LocalDate date, Decimal ratePercent) async {
    try {
      await repository.saveManual(date, ratePercent);
      return const Success(null);
    } on DomainException catch (error) {
      return Failure(error);
    } on Exception {
      return const Failure(DomainException(DomainErrorCode.storageFailure));
    }
  }

  void dispose() {
    _disposed = true;
    _subscription?.cancel();
  }
}
