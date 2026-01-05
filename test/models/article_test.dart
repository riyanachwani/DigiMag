import 'package:digimag/models/article.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Article.fromJson', () {
    test('reads a full API item and strips HTML from the trail text', () {
      final article = Article.fromJson({
        'id': 'world/2026/dec/13/story',
        'sectionName': 'World news',
        'webUrl': 'https://example.com/story',
        'webPublicationDate': '2026-12-13T09:00:00Z',
        'fields': {
          'headline': 'Leaders agree a deal',
          'trailText': 'A <strong>late</strong> deal &amp; a vote',
          'thumbnail': 'https://example.com/a.jpg',
        },
      });

      expect(article.title, 'Leaders agree a deal');
      expect(article.description, 'A late deal & a vote');
      expect(article.section, 'World news');
      expect(article.hasImage, isTrue);
      expect(article.published, isNotNull);
    });

    test('does not crash when fields are missing', () {
      final article = Article.fromJson({
        'id': 'live/1',
        'webTitle': 'Live: results',
      });

      expect(article.title, 'Live: results');
      expect(article.description, isEmpty);
      expect(article.image, isNull);
      expect(article.hasImage, isFalse);
      expect(article.url, isEmpty);
      expect(article.published, isNull);
    });

    test('treats an empty thumbnail as no image', () {
      final article = Article.fromJson({
        'id': 'a',
        'fields': {'headline': 'x', 'thumbnail': ''},
      });
      expect(article.image, isNull);
    });

    test('falls back to a placeholder title', () {
      final article = Article.fromJson({'id': 'a'});
      expect(article.title, 'Untitled story');
    });
  });

  group('bookmark mapping', () {
    const article = Article(
      id: 'world/2026/dec/13/story',
      title: 'T',
      description: 'D',
      url: 'https://example.com/story',
      image: 'https://example.com/a.jpg',
      publishedDate: '2026-12-13T09:00:00Z',
      section: 'World',
    );

    test('round-trips through toMap and fromMap', () {
      final copy = Article.fromMap(article.toMap());
      expect(copy, article);
      expect(copy.title, 'T');
      expect(copy.image, article.image);
      expect(copy.section, 'World');
    });

    test('bookmark key has no slashes', () {
      expect(article.bookmarkKey, 'world__2026__dec__13__story');
      expect(article.bookmarkKey.contains('/'), isFalse);
    });

    test('reads older bookmarks that only stored the document id', () {
      final old = Article.fromMap({'id': 'abc', 'title': 'Old', 'image': ''});
      expect(old.id, 'abc');
      expect(old.image, isNull);
    });
  });
}
