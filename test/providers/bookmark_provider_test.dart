import 'package:digimag/models/article.dart';
import 'package:digimag/utils/providers/bookmark_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_user_data.dart';

Article story(String id) => Article(
      id: 'world/$id',
      title: 'Story $id',
      description: '',
      url: 'https://example.com/$id',
      publishedDate: '2026-12-13T09:00:00Z',
    );

void main() {
  test('toggle adds then removes a bookmark', () async {
    final data = FakeUserData();
    final provider = BookmarkProvider(service: data);

    expect(await provider.toggleBookmark(story('a')), isTrue);
    expect(provider.isBookmarked(story('a')), isTrue);
    expect(data.bookmarks.keys, ['world__a']);

    expect(await provider.toggleBookmark(story('a')), isFalse);
    expect(provider.isBookmarked(story('a')), isFalse);
    expect(data.bookmarks, isEmpty);
  });

  test('saving the same story twice does not duplicate it', () async {
    final data = FakeUserData();
    final provider = BookmarkProvider(service: data);
    await provider.toggleBookmark(story('a'));
    await data.addBookmark(story('a'));
    await provider.loadBookmarks();
    expect(provider.bookmarks, hasLength(1));
  });

  test('matches older bookmarks by link', () async {
    final data = FakeUserData(bookmarks: {'random-doc-id': story('old')});
    final provider = BookmarkProvider(service: data);
    await provider.loadBookmarks();
    expect(provider.isBookmarked(story('old')), isTrue);
    expect(await provider.toggleBookmark(story('old')), isFalse);
    expect(data.bookmarks, isEmpty);
  });

  test('a failed save rolls back', () async {
    final data = FakeUserData()..failWrites = true;
    final provider = BookmarkProvider(service: data);
    expect(await provider.toggleBookmark(story('a')), isNull);
    expect(provider.isBookmarked(story('a')), isFalse);
    expect(provider.error, isNotNull);
  });

  test('a failed load reports an error', () async {
    final data = FakeUserData()..failReads = true;
    final provider = BookmarkProvider(service: data);
    await provider.loadBookmarks();
    expect(provider.error, isNotNull);
    expect(provider.isLoading, isFalse);
  });

  test('clear empties the list', () async {
    final provider =
        BookmarkProvider(service: FakeUserData(bookmarks: {'x': story('x')}));
    await provider.loadBookmarks();
    provider.clear();
    expect(provider.bookmarks, isEmpty);
  });
}
