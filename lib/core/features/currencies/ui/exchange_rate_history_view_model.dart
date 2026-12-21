import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/domain/exchange_rate_repository.dart';
import 'package:finanseapp/core/presentation/view_state.dart';
import 'package:signals/signals.dart';

/// История загруженных курсов (22.27): постранично по [pageSize]
/// курсорной выборкой репозитория (дата/id по убыванию).
class ExchangeRateHistoryViewModel {
  ExchangeRateHistoryViewModel({required this.repository});

  final ExchangeRateRepository repository;

  static const pageSize = 20;

  final Signal<ViewState<List<ExchangeRate>>> state = signal(
    const ViewLoading(),
  );

  /// Есть ещё страница после текущей выборки.
  final Signal<bool> hasMore = signal(false);

  /// Идёт догрузка следующей страницы.
  final Signal<bool> loadingMore = signal(false);

  bool _disposed = false;

  Future<void> init() async {
    if (_disposed) return;
    state.value = const ViewLoading();
    hasMore.value = false;
    await _loadFirst();
  }

  /// Догружает следующую страницу; повторные вызовы в полёте и после
  /// последней страницы игнорируются.
  Future<void> loadMore() async {
    if (_disposed) return;
    final current = state.value;
    if (current is! ViewData<List<ExchangeRate>>) return;
    if (loadingMore.value || !hasMore.value) return;
    loadingMore.value = true;
    try {
      final cursor = current.value.last;
      final page = await repository.historyPage(
        limit: pageSize,
        beforeDate: cursor.date,
        beforeId: cursor.id,
      );
      if (_disposed) return;
      hasMore.value = page.length == pageSize;
      state.value = ViewData([...current.value, ...page]);
    } finally {
      // Ошибка догрузки пробрасывается вызывающему (экран покажет
      // тост): выборка и hasMore не тронуты, кнопка повторит курсор.
      loadingMore.value = false;
    }
  }

  /// Исправление неверно загруженного курса (22.53): сохраняет ручной
  /// курс на дату строки и заменяет строку в выборке на месте.
  /// Конфликт «курс используется операциями» пробрасывается вызывающему.
  Future<void> editRate(ExchangeRate rate, Decimal newRate) async {
    final saved = await repository.saveManual(
      rate.currencyCode,
      rate.date,
      newRate,
    );
    if (_disposed) return;
    final current = state.value;
    if (current is! ViewData<List<ExchangeRate>>) return;
    state.value = ViewData([
      for (final item in current.value) item.id == saved.id ? saved : item,
    ]);
  }

  Future<void> _loadFirst() async {
    try {
      final page = await repository.historyPage(limit: pageSize);
      if (_disposed) return;
      hasMore.value = page.length == pageSize;
      state.value = ViewData(page);
    } on DomainException catch (error) {
      if (_disposed) return;
      state.value = ViewError(error.code);
    } on Exception {
      if (_disposed) return;
      state.value = const ViewError(DomainErrorCode.storageFailure);
    }
  }

  void dispose() {
    _disposed = true;
  }
}
