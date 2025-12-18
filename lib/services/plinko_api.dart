import 'dart:convert';
import 'package:http/http.dart' as http;

// модели ответа
import '../features/plinko/plinko_models.dart';

// enum риска
import '../core/plinko/plinko_risk.dart';

class PlinkoApi {
  static const String _baseUrl = 'http://localhost:3000';

  static Future<PlinkoResponse> play({
    required int bet,
    required int balls,
    required PlinkoRisk risk,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/plinko/play'),
      headers: const {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'bet': bet,
        'balls': balls,

        /// 👇 ЕДИНСТВЕННОЕ место, где enum → string
        'risk': risk.api,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Plinko play failed: ${response.statusCode}',
      );
    }

    return PlinkoResponse.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
