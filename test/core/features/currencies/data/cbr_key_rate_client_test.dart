import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/exchange_rate.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_client.dart';
import 'package:finanseapp/core/features/currencies/data/cbr_key_rate_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../database/database_fixtures.dart';

String fixture(String name) => File('test/fixtures/$name').readAsStringSync();

void main() {
  test('парсер KeyRate: даты и ставки, сортировка по возрастанию', () {
    final quotes = const CbrKeyRateParser().parse(fixture('cbr_key_rate.xml'));
    expect(quotes, hasLength(2));
    expect(quotes[0].date, LocalDate(2026, 1, 1));
    expect(quotes[0].ratePercent, Decimal.parse('16.5'));
    expect(quotes[1].date, LocalDate(2026, 2, 1));
    expect(quotes[1].ratePercent, Decimal.fromInt(16));
  });

  test('парсер KeyRate: реальный ISO-ответ ЦБ (yyyy-MM-ddTHH:mm:ss+03:00)', () {
    final quotes = const CbrKeyRateParser().parse(
      fixture('cbr_key_rate_iso.xml'),
    );
    expect(quotes, hasLength(2));
    expect(quotes[0].date, LocalDate(2026, 3, 1));
    expect(quotes[0].ratePercent, Decimal.parse('16'));
    expect(quotes[1].date, LocalDate(2026, 12, 24));
    expect(quotes[1].ratePercent, Decimal.parse('14'));
  });

  test('парсер KeyRate: пустой/битый ответ → rateUnavailable', () {
    for (final xml in [
      '<broken',
      '<root><KR><DT>bad</DT><Rate>16</Rate></KR></root>',
      '<root><KR><DT>01.01.2026</DT><Rate>0</Rate></KR></root>',
      '<root></root>',
    ]) {
      expect(
        () => const CbrKeyRateParser().parse(xml),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.rateUnavailable,
          ),
        ),
      );
    }
  });

  test('клиент отправляет SOAP KeyRate и парсит ответ', () async {
    http.BaseRequest? captured;
    final client = CbrKeyRateClient(
      client: MockClient((request) async {
        captured = request;
        return http.Response.bytes(
          utf8.encode(fixture('cbr_key_rate.xml')),
          200,
        );
      }),
    );

    final quotes = await client.fetch(
      LocalDate(2025, 12, 1),
      LocalDate(2026, 2, 1),
    );

    expect(quotes, hasLength(2));
    expect(captured!.method, 'POST');
    expect(captured!.headers['SOAPAction'], '"http://web.cbr.ru/KeyRate"');
    final body = utf8.decode((captured as http.Request).bodyBytes);
    expect(body, contains('<KeyRate xmlns="http://web.cbr.ru/">'));
    expect(body, contains('<fromDate>2025-12-01</fromDate>'));
    expect(body, contains('<ToDate>2026-02-01</ToDate>'));
  });

  test('HTTP-ошибка → networkUnavailable', () async {
    final client = CbrKeyRateClient(
      client: MockClient((_) async => http.Response('', 500)),
    );
    await expectLater(
      client.fetch(LocalDate(2026, 1, 1), LocalDate(2026, 1, 2)),
      throwsA(
        isA<DomainException>().having(
          (e) => e.code,
          'code',
          DomainErrorCode.networkUnavailable,
        ),
      ),
    );
  });

  test('репозиторий: загрузка ЦБ, ручная правка и защита ручной', () async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final client = CbrKeyRateClient(
      client: MockClient(
        (_) async =>
            http.Response.bytes(utf8.encode(fixture('cbr_key_rate.xml')), 200),
      ),
    );
    final repository = CbrKeyRateRepositoryImpl(db.cbrKeyRatesDao, client);

    final saved = await repository.refreshFromCbr(
      from: LocalDate(2025, 12, 1),
      to: LocalDate(2026, 2, 1),
    );
    expect(saved, hasLength(2));
    expect(await repository.hasRateInMonth(LocalDate(2026, 1, 15)), isTrue);
    expect(await repository.hasRateInMonth(LocalDate(2026, 3, 1)), isFalse);

    var all = await repository.getAll();
    expect(all.map((r) => r.date), [
      LocalDate(2026, 2, 1),
      LocalDate(2026, 1, 1),
    ]);
    expect(all.first.source, ExchangeRateSource.cbr);

    await repository.saveManual(LocalDate(2026, 1, 1), Decimal.fromInt(15));
    // Повторная загрузка ЦБ не перетирает ручную ставку.
    await repository.refreshFromCbr(
      from: LocalDate(2025, 12, 1),
      to: LocalDate(2026, 2, 1),
    );
    all = await repository.getAll();
    final jan = all.firstWhere((r) => r.date == LocalDate(2026, 1, 1));
    expect(jan.ratePercent, Decimal.fromInt(15));
    expect(jan.source, ExchangeRateSource.manual);
    expect(
      await repository.findLatestOnOrBefore(LocalDate(2026, 1, 1)),
      isNotNull,
    );
  });
}
