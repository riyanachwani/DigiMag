import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:digimag/models/article.dart';
import 'package:digimag/models/news_section.dart';

export 'package:digimag/models/article.dart';
export 'package:digimag/models/news_section.dart';

/// Raised when the news API cannot be reached or returns an error.
/// [message] is written for readers and is safe to show on screen.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Talks to The Guardian Open Platform.
class ApiService {
  ApiService({http.Client? client, String? apiKey, Duration? timeout})
      : _client = client,
        _apiKey = apiKey ?? defaultApiKey,
        _timeout = timeout ?? const Duration(seconds: 15);

  /// Pass your own key with `--dart-define=GUARDIAN_API_KEY=...`.
  /// The Guardian's shared `test` key works for development.
  static const String defaultApiKey =
      String.fromEnvironment('GUARDIAN_API_KEY', defaultValue: 'test');

  static const String _host = 'content.guardianapis.com';
  static const String _fields = 'headline,thumbnail,trailText';
  static const int pageSize = 20;

  final http.Client? _client;
  final String _apiKey;
  final Duration _timeout;

  Uri _uri(String path, Map<String, String> query) => Uri.https(
        _host,
        path,
        {...query, 'api-key': _apiKey},
      );

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final http.Response response;
    try {
      final client = _client;
      final request = client != null ? client.get(uri) : http.get(uri);
      response = await request.timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
          'The news service is taking too long. Please try again.');
    } on SocketException {
      throw const ApiException(
          'You seem to be offline. Check your connection and try again.');
    } on http.ClientException {
      throw const ApiException(
          'Could not reach the news service. Please try again.');
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw ApiException('The news API key was rejected.',
          statusCode: response.statusCode);
    }
    if (response.statusCode == 429) {
      throw const ApiException(
          'Too many requests right now. Please wait a moment.',
          statusCode: 429);
    }
    if (response.statusCode != 200) {
      throw ApiException('The news service returned an error.',
          statusCode: response.statusCode);
    }

    try {
      final data = jsonDecode(response.body);
      final body = (data as Map<String, dynamic>)['response'];
      return Map<String, dynamic>.from(body as Map);
    } catch (_) {
      throw const ApiException('The news service sent an unexpected reply.');
    }
  }

  List<Article> _articles(Map<String, dynamic> body) {
    final results = body['results'];
    if (results is! List) return [];
    return results
        .whereType<Map>()
        .map((json) => Article.fromJson(Map<String, dynamic>.from(json)))
        .where((article) => article.url.isNotEmpty)
        .toList();
  }

  /// All sections readers can follow, sorted by title.
  Future<List<NewsSection>> getSections() async {
    final body = await _get(_uri('/sections', const {}));
    final results = body['results'];
    if (results is! List) return [];
    final sections = results
        .whereType<Map>()
        .map((json) => NewsSection.fromJson(Map<String, dynamic>.from(json)))
        .where((section) => section.id.isNotEmpty)
        .toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    log('Fetched ${sections.length} sections');
    return sections;
  }

  /// Section ids only, kept for callers that store plain ids.
  Future<List<String>> getAvailableCategories() async =>
      (await getSections()).map((s) => s.id).toList();

  /// The newest stories across all sections.
  Future<List<Article>> getLatestNews() async {
    final body = await _get(_uri('/search', {
      'order-by': 'newest',
      'show-fields': _fields,
      'page-size': '$pageSize',
    }));
    return _articles(body);
  }

  /// The newest stories in one section.
  Future<List<Article>> getArticlesByCategory(String category) async {
    final body = await _get(_uri('/search', {
      'section': category.toLowerCase(),
      'order-by': 'newest',
      'show-fields': _fields,
      'page-size': '$pageSize',
    }));
    return _articles(body);
  }

  /// Stories from several sections, fetched in parallel, without duplicates
  /// and newest first. One failing section does not hide the others; the
  /// call only fails when every section fails.
  Future<List<Article>> getArticlesByCategories(List<String> categories) async {
    if (categories.isEmpty) return [];
    ApiException? lastError;
    final batches = await Future.wait(categories.map((category) async {
      try {
        return await getArticlesByCategory(category);
      } on ApiException catch (e) {
        log('Section $category failed: ${e.message}');
        lastError = e;
        return <Article>[];
      }
    }));

    final seen = <String>{};
    final merged = <Article>[];
    for (final article in batches.expand((batch) => batch)) {
      if (seen.add(article.id.isNotEmpty ? article.id : article.url)) {
        merged.add(article);
      }
    }
    if (merged.isEmpty && lastError != null) throw lastError!;
    merged.sort((a, b) {
      final da = a.published, db = b.published;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return db.compareTo(da);
    });
    return merged;
  }

  /// Full-text search. Blank queries return no results without a request.
  Future<List<Article>> searchArticles(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];
    final body = await _get(_uri('/search', {
      'q': trimmed,
      'order-by': 'relevance',
      'show-fields': _fields,
      'page-size': '$pageSize',
    }));
    return _articles(body);
  }
}
