import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate.dart';
import 'package:finanseapp/core/features/currencies/domain/cbr_key_rate_repository.dart';
import 'package:finanseapp/core/features/currencies/logic/key_rate_refresh_service.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:signals/signals.dart';

/// Экран ключевых ставок ЦБ РФ (26.7, этап 29): постраничный список ставок
/// по месяцам (по [pageSize] строк), ручное добавление/редактирование и
/// автозагрузка при отсутствии данных.
class KeyRatesViewModel {
  KeyRatesViewModel({required this.repository, required this.refreshService});

  final CbrKeyRateRepository repository;
  final KeyRateRefreshService refreshService;

  static const pageSize = 10;

  final Signal<ViewState<List<CbrKeyRate>>> state = signal(const ViewLoading());

  /// Есть ещё страница после текущей выборки.
  final Signal<bool> hasMore = signal(false);

  /// Идёт догрузка следующей страницы.
  final Signal<bool> loadingMore = signal(false);

  bool _disposed = false;
  bool _started = false;
  int _loadToken = 0;
  int _visibleLimit = pageSize;
  StreamSubscription<List<CbrKeyRate>>? _watchSubscription;

  Future<void> init() async {
    if (_started || _disposed) return;
    _started = true;
    // Изменения из фоновой предзагрузки/возврата в приложение обновляют
    // загруженное окно страниц без переоткрытия экрана (29.9).
    _watchSubscription?.cancel();
    _watchSubscription = repository.watchAll().listen((_) {
      if (_disposed) return;
      final current = state.value;
      if (current is ViewData<List<CbrKeyRate>>) {
        unawaited(_reloadCurrent());
      }
    }, onError: (Object _) {});
    await _loadFirst(showLoading: true);
    if (_disposed) return;
    await refresh();
  }

  /// Принудительное/фоновое обновление ставок и перечитывание первой
  /// страницы (явный повтор из ошибки передаёт `force: true`).
  Future<void> refresh({bool force = false}) async {
    await refreshService.refreshIfNeeded(force: force);
    if (_disposed) return;
    await _loadFirst(showLoading: false);
  }

  /// Догружает следующую страницу; повторные вызовы в полёте и после
  /// последней страницы игнорируются.
  Future<void> loadMore() async {
    if (_disposed) return;
    final current = state.value;
    if (current is! ViewData<List<CbrKeyRate>>) return;
    if (loadingMore.value || !hasMore.value) return;
    loadingMore.value = true;
    final token = _loadToken;
    try {
      final cursor = current.value.last;
      final page = await repository.page(
        limit: pageSize + 1,
        beforeDate: cursor.date,
        beforeId: cursor.id,
      );
      if (_disposed || token != _loadToken) return;
      final hasNext = page.length > pageSize;
      hasMore.value = hasNext;
      final added = hasNext ? pageSize : page.length;
      _visibleLimit = current.value.length + added;
      state.value = ViewData([
        ...current.value,
        ...(hasNext ? page.sublist(0, pageSize) : page),
      ]);
    } finally {
      // Ошибка догрузки пробрасывается вызывающему (экран покажет тост):
      // выборка и hasMore не тронуты, кнопка повторит курсор.
      loadingMore.value = false;
    }
  }

  Future<Result<void>> saveManual(LocalDate date, Decimal ratePercent) async {
    try {
      final saved = await repository.saveManual(date, ratePercent);
      if (!_disposed) {
        final current = state.value;
        if (current is ViewData<List<CbrKeyRate>>) {
          final index = current.value.indexWhere((rate) => rate.id == saved.id);
          if (index >= 0) {
            final updated = [...current.value]..[index] = saved;
            state.value = ViewData(updated);
          } else {
            await _loadFirst(showLoading: false);
          }
        } else {
          await _loadFirst(showLoading: false);
        }
      }
      return const Success(null);
    } on DomainException catch (error) {
      return Failure(error);
    } on Exception {
      return const Failure(DomainException(DomainErrorCode.storageFailure));
    }
  }

  Future<void> _loadFirst({required bool showLoading}) async {
    final token = ++_loadToken;
    _visibleLimit = pageSize;
    if (showLoading) state.value = const ViewLoading();
    try {
      final page = await repository.page(limit: _visibleLimit + 1);
      if (_disposed || token != _loadToken) return;
      final hasNext = page.length > _visibleLimit;
      hasMore.value = hasNext;
      state.value = ViewData(hasNext ? page.sublist(0, _visibleLimit) : page);
    } on DomainException catch (error) {
      if (_disposed || token != _loadToken) return;
      state.value = ViewError(error.code);
    } on Exception {
      if (_disposed || token != _loadToken) return;
      state.value = const ViewError(DomainErrorCode.storageFailure);
    }
  }

  /// Тихо перечитывает уже загруженное окно строк при изменении БД извне
  /// (фон/возврат в приложение), не сбрасывая экран в loading.
  Future<void> _reloadCurrent() async {
    if (state.value is! ViewData<List<CbrKeyRate>>) return;
    final token = ++_loadToken;
    try {
      final page = await repository.page(limit: _visibleLimit + 1);
      if (_disposed || token != _loadToken) return;
      final hasNext = page.length > _visibleLimit;
      hasMore.value = hasNext;
      state.value = ViewData(hasNext ? page.sublist(0, _visibleLimit) : page);
    } on Exception {
      // Фоновое обновление не должно сбрасывать показанный список в ошибку.
    }
  }

  void dispose() {
    _disposed = true;
    unawaited(_watchSubscription?.cancel());
  }
}
