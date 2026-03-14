import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class DocumentVerificationService {
  Future<Map<String, dynamic>> verifyDocument(String extractedText) async {
    final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
    final verifyEndpoint = dotenv.env['VERIFY_ENDPOINT'] ?? '';
    final url = Uri.parse(
      (baseUrl + verifyEndpoint),
    );

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"document_text": extractedText}),
    );

    print("RAW RESPONSE:");
    print(response.body);

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      try {
        return jsonDecode(response.body);
      } catch (e) {
        throw Exception("Invalid JSON returned from server");
      }
    } else {
      throw Exception("Verification failed");
    }
  }
}
