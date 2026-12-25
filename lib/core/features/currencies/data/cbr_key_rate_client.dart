import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:finanseapp/core/domain/common/local_date.dart';
import 'package:finanseapp/core/domain/common/result.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

/// Ставка ЦБ из SOAP `DailyInfo.KeyRate`.
final class CbrKeyRateQuote {
  const CbrKeyRateQuote({required this.date, required this.ratePercent});

  final LocalDate date;
  final Decimal ratePercent;
}

/// Парсер ответа SOAP `DailyInfo.asmx` (`<KR><DT>dd.MM.yyyy</DT><Rate>…</Rate></KR>`).
final class CbrKeyRateParser {
  const CbrKeyRateParser();

  List<CbrKeyRateQuote> parse(String xml) {
    final XmlDocument document;
    try {
      document = XmlDocument.parse(xml);
    } on Exception {
      throw const DomainException(
        DomainErrorCode.rateUnavailable,
        fieldErrors: {'rate': 'validationRateUnavailable'},
      );
    }
    final quotes = <CbrKeyRateQuote>[];
    for (final element in document.descendants.whereType<XmlElement>()) {
      if (element.name.local != 'KR') continue;
      final date = _parseDate(_childText(element, 'DT'));
      final rate = _parseDecimal(_childText(element, 'Rate'));
      if (date == null || rate == null || rate <= Decimal.zero) {
        throw const DomainException(
          DomainErrorCode.rateUnavailable,
          fieldErrors: {'rate': 'validationRateUnavailable'},
        );
      }
      quotes.add(CbrKeyRateQuote(date: date, ratePercent: rate));
    }
    if (quotes.isEmpty) {
      throw const DomainException(
        DomainErrorCode.rateUnavailable,
        fieldErrors: {'rate': 'validationRateUnavailable'},
      );
    }
    quotes.sort((a, b) => a.date.compareTo(b.date));
    return quotes;
  }

  static String? _childText(XmlElement element, String localName) {
    for (final child in element.childElements) {
      if (child.name.local == localName) return child.innerText.trim();
    }
    return null;
  }

  static Decimal? _parseDecimal(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return Decimal.tryParse(raw.replaceAll(',', '.'));
  }

  static LocalDate? _parseDate(String? raw) {
    if (raw == null) return null;
    final value = raw.trim();
    if (value.isEmpty) return null;
    // Реальный SOAP-ответ ЦБ отдаёт дату-время в ISO
    // (`2026-12-24T00:00:00+03:00`); старый формат — `dd.MM.yyyy`; также
    // поддерживаем ISO-дату без времени `yyyy-MM-dd` (29.9).
    if (value.contains('T') || value.contains('-')) {
      final datePart = value.split('T').first.split('-');
      if (datePart.length != 3) return null;
      final year = int.tryParse(datePart[0]);
      final month = int.tryParse(datePart[1]);
      final day = int.tryParse(datePart[2]);
      if (year == null || month == null || day == null) return null;
      try {
        return LocalDate(year, month, day);
      } on DomainException {
        return null;
      }
    }
    final parts = value.split('.');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    try {
      return LocalDate(year, month, day);
    } on DomainException {
      return null;
    }
  }
}

/// Клиент ключевой ставки ЦБ РФ (SOAP `DailyInfo.asmx`, KeyRate).
final class CbrKeyRateClient {
  CbrKeyRateClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) {
    _client = client;
  }

  http.Client? _client;

  http.Client get _httpClient {
    final existing = _client;
    if (existing != null) return existing;
    return _client = http.Client();
  }

  final Duration timeout;
  static const _endpoint = 'https://www.cbr.ru/DailyInfoWebServ/DailyInfo.asmx';

  Future<List<CbrKeyRateQuote>> fetch(LocalDate from, LocalDate to) async {
    final http.Response response;
    try {
      response = await _httpClient
          .post(
            Uri.parse(_endpoint),
            headers: const {
              'Content-Type': 'text/xml; charset=utf-8',
              'SOAPAction': '"http://web.cbr.ru/KeyRate"',
            },
            body: _envelope(from, to),
          )
          .timeout(timeout);
    } on Exception {
      throw const DomainException(
        DomainErrorCode.networkUnavailable,
        fieldErrors: {'network': 'validationNetworkUnavailable'},
      );
    }
    if (response.statusCode != 200) {
      throw const DomainException(
        DomainErrorCode.networkUnavailable,
        fieldErrors: {'network': 'validationNetworkUnavailable'},
      );
    }
    try {
      // Ответ ЦБ в UTF-8 (windows-1251 встречается в старых методах);
      // ключевая ставка и даты — ASCII, поэтому latin1 безопасен.
      return const CbrKeyRateParser().parse(utf8.decode(response.bodyBytes));
    } on DomainException {
      rethrow;
    } on Exception {
      throw const DomainException(
        DomainErrorCode.rateUnavailable,
        fieldErrors: {'rate': 'validationRateUnavailable'},
      );
    }
  }

  String _envelope(LocalDate from, LocalDate to) =>
      '<?xml version="1.0" encoding="utf-8"?>'
      '<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">'
      '<soap:Body><KeyRate xmlns="http://web.cbr.ru/">'
      '<fromDate>${_formatDate(from)}</fromDate>'
      '<ToDate>${_formatDate(to)}</ToDate>'
      '</KeyRate></soap:Body></soap:Envelope>';

  void close() => _client?.close();

  static String _formatDate(LocalDate date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
