import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class NotificationService {
  Future<void> sendDeadlineSMS(String scheme) async {
    final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
    final sendSms = dotenv.env['SMS_ENDPOINT'] ?? '';
    final myPhone = dotenv.env['MY_PHONE'] ?? '';
    final url = Uri.parse(
      (baseUrl + sendSms),
    );

    try {
      await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"phone": myPhone, "scheme": scheme}),
      );
    } catch (e) {
      print("SMS failed: $e");
    }
  }
}
