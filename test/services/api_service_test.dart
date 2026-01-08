import 'dart:convert';

import 'package:digimag/utils/services/api_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> item(String id, String date, {String? section}) => {
      'id': id,
      'webUrl': 'https://example.com/$id',
      'webPublicationDate': date,
      'sectionName': section ?? 'World',
      'fields': {'headline': 'Story $id', 'trailText': 'About $id'},
    };

http.Response ok(List<Map<String, dynamic>> results) => http.Response(
    jsonEncode({
      'response': {'status': 'ok', 'results': results}
    }),
    200);

void main() {
  group('ApiService', () {
    test('sends the key and query parameters', () async {
      late Uri seen;
      final api = ApiService(
        apiKey: 'k',
        client: MockClient((request) async {
          seen = request.url;
          return ok([]);
        }),
      );
      await api.searchArticles('  climate & energy ');
      expect(seen.host, 'content.guardianapis.com');
      expect(seen.path, '/search');
      expect(seen.queryParameters['q'], 'climate & energy');
      expect(seen.queryParameters['api-key'], 'k');
    });

    test('blank search makes no request', () async {
      var calls = 0;
      final api = ApiService(
          client: MockClient((_) async {
        calls++;
        return ok([]);
      }));
      expect(await api.searchArticles('   '), isEmpty);
      expect(calls, 0);
    });

    test('lowercases section ids', () async {
      late Uri seen;
      final api = ApiService(
          client: MockClient((request) async {
        seen = request.url;
        return ok([]);
      }));
      await api.getArticlesByCategory('World');
      expect(seen.queryParameters['section'], 'world');
    });

    test('merges sections without duplicates, newest first', () async {
      final api = ApiService(
          client: MockClient((request) async {
        final section = request.url.queryParameters['section'];
        if (section == 'world') {
          return ok([
            item('a', '2026-12-13T08:00:00Z'),
            item('shared', '2026-12-13T10:00:00Z'),
          ]);
        }
        return ok([
          item('shared', '2026-12-13T10:00:00Z'),
          item('b', '2026-12-13T09:00:00Z'),
        ]);
      }));
      final articles = await api.getArticlesByCategories(['world', 'sport']);
      expect(articles.map((a) => a.id), ['shared', 'b', 'a']);
    });

    test('one failing section does not hide the others', () async {
      final api = ApiService(
          client: MockClient((request) async {
        if (request.url.queryParameters['section'] == 'bad') {
          return http.Response('oops', 500);
        }
        return ok([item('a', '2026-12-13T08:00:00Z')]);
      }));
      final articles = await api.getArticlesByCategories(['bad', 'world']);
      expect(articles, hasLength(1));
    });

    test('throws a readable error when every section fails', () async {
      final api = ApiService(
          client: MockClient((_) async => http.Response('oops', 500)));
      expect(api.getArticlesByCategories(['world']),
          throwsA(isA<ApiException>()));
    });

    test('maps status codes to readable errors', () async {
      Future<ApiException> errorFor(int code) async {
        final api = ApiService(
            client: MockClient((_) async => http.Response('', code)));
        try {
          await api.getLatestNews();
        } on ApiException catch (e) {
          return e;
        }
        fail('expected an ApiException');
      }

      expect((await errorFor(401)).message, contains('key'));
      expect((await errorFor(429)).message, contains('Too many'));
      expect((await errorFor(500)).statusCode, 500);
    });

    test('rejects a malformed body', () async {
      final api = ApiService(
          client: MockClient((_) async => http.Response('not json', 200)));
      expect(api.getLatestNews(), throwsA(isA<ApiException>()));
    });

    test('network failures become ApiException', () async {
      final api = ApiService(
          client: MockClient((_) async => throw http.ClientException('down')));
      expect(api.getLatestNews(), throwsA(isA<ApiException>()));
    });

    test('sections are parsed and sorted by title', () async {
      final api = ApiService(
          client: MockClient((_) async => http.Response(
              jsonEncode({
                'response': {
                  'results': [
                    {'id': 'world', 'webTitle': 'World news'},
                    {'id': 'books', 'webTitle': 'Books'},
                    {'id': '', 'webTitle': 'Broken'},
                  ]
                }
              }),
              200)));
      final sections = await api.getSections();
      expect(sections.map((s) => s.title), ['Books', 'World news']);
      expect(await api.getAvailableCategories(), ['books', 'world']);
    });
  });
}
