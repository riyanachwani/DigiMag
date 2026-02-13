import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;

/// Sends the contact and feedback forms through the EmailJS REST API.
class EmailService {
  EmailService({http.Client? client}) : _client = client;

  static const _endpoint = 'https://api.emailjs.com/api/v1.0/email/send';
  static const serviceId = 'service_n1l8wdg';
  static const publicKey = 'nPK05NiIdmRfWb5tF';
  static const contactTemplate = 'template_cujdsxg';
  static const feedbackTemplate = 'template_welayn5';
  static const recipient = 'riyanachwani220@gmail.com';

  final http.Client? _client;

  /// Returns null on success, or a message to show the reader.
  Future<String?> send(String templateId, Map<String, String> params) async {
    final body = json.encode({
      'service_id': serviceId,
      'template_id': templateId,
      'user_id': publicKey,
      'template_params': {...params, 'to_email': recipient},
    });
    try {
      final uri = Uri.parse(_endpoint);
      const headers = {'Content-Type': 'application/json'};
      final client = _client;
      final response = await (client != null
              ? client.post(uri, headers: headers, body: body)
              : http.post(uri, headers: headers, body: body))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) return null;
      log('EmailJS returned ${response.statusCode}');
      return 'Could not send your message. Please try again later.';
    } on TimeoutException {
      return 'Sending took too long. Please try again.';
    } catch (e) {
      log('EmailJS error: $e');
      return 'Could not send your message. Check your connection and try again.';
    }
  }
}
