import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/kurs_rate.dart';

/// Layanan REST API publik Frankfurter untuk mengambil kurs USD terbaru.
class KursService {
  static const String endpoint =
      'https://api.frankfurter.dev/v1/latest?base=USD&symbols=IDR,EUR,SGD,JPY,MYR';

  static Future<KursResponse> fetchLatestRates() async {
    final uri = Uri.parse(endpoint);
    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Server kurs merespons kode ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return KursResponse.fromJson(decoded);
  }
}
