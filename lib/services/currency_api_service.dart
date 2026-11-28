import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class CurrencyResult {
  const CurrencyResult({required this.rate, required this.updated});

  final double rate;
  final bool updated;
}

class CurrencyApiService {
  CurrencyApiService({required this.cachedRates});

  Map<String, double> cachedRates;

  Future<CurrencyResult> fetchRate({
    required String from,
    required String to,
  }) async {
    if (from == to) {
      return const CurrencyResult(rate: 1, updated: true);
    }

    final key = '${from}_$to';
    final apiKey = dotenv.env['FASTFOREX_API_KEY']?.trim() ?? '';
    if (apiKey.isEmpty) {
      final cached = cachedRates[key];
      if (cached != null) {
        return CurrencyResult(rate: cached, updated: false);
      }
      throw Exception('No API key configured and no cached rate is available.');
    }

    final uri = Uri.parse('https://api.fastforex.io/fetch-one')
        .replace(queryParameters: {'from': from, 'to': to, 'api_key': apiKey});

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw Exception('FastFOREX returned HTTP ${response.statusCode}.');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final result = body['result'] as Map<String, dynamic>;
      final rate = (result[to] as num).toDouble();
      cachedRates[key] = rate;
      return CurrencyResult(rate: rate, updated: true);
    } catch (_) {
      final cached = cachedRates[key];
      if (cached != null) {
        return CurrencyResult(rate: cached, updated: false);
      }
      rethrow;
    }
  }
}
