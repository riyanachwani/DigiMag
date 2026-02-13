import 'dart:convert';

import 'package:digimag/utils/services/email_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('sends the template and parameters to EmailJS', () async {
    late Map<String, dynamic> sent;
    final service = EmailService(
        client: MockClient((request) async {
      sent = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response('OK', 200);
    }));
    final error = await service
        .send(EmailService.contactTemplate, {'user_message': 'Hello there'});
    expect(error, isNull);
    expect(sent['template_id'], EmailService.contactTemplate);
    expect(sent['template_params']['user_message'], 'Hello there');
    expect(sent['template_params']['to_email'], EmailService.recipient);
  });

  test('returns a readable message when sending fails', () async {
    final failing =
        EmailService(client: MockClient((_) async => http.Response('', 400)));
    expect(await failing.send('t', {}), contains('Could not send'));

    final offline = EmailService(
        client: MockClient((_) async => throw http.ClientException('down')));
    expect(await offline.send('t', {}), contains('connection'));
  });
}
