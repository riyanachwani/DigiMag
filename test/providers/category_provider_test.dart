import 'package:digimag/utils/providers/category_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_user_data.dart';

void main() {
  test('loads saved sections and normalises old capitalised ids', () async {
    final data = FakeUserData(favorites: {'World', 'sport'});
    final provider = CategoryProvider(service: data, autoLoad: false);
    await provider.load();
    expect(provider.likedCategories, {'world', 'sport'});
    expect(provider.isLiked('WORLD'), isTrue);
    expect(provider.hasLoaded, isTrue);
  });

  test('toggling saves the change', () async {
    final data = FakeUserData();
    final provider = CategoryProvider(service: data, autoLoad: false);
    expect(await provider.toggleCategory('Technology'), isTrue);
    expect(data.favorites, {'technology'});
    expect(await provider.toggleCategory('technology'), isTrue);
    expect(data.favorites, isEmpty);
  });

  test('a failed save rolls back and reports an error', () async {
    final data = FakeUserData(favorites: {'world'})..failWrites = true;
    final provider = CategoryProvider(service: data, autoLoad: false);
    await provider.load();
    expect(await provider.toggleCategory('sport'), isFalse);
    expect(provider.likedCategories, {'world'});
    expect(provider.error, isNotNull);
  });

  test('a failed load reports an error', () async {
    final data = FakeUserData()..failReads = true;
    final provider = CategoryProvider(service: data, autoLoad: false);
    await provider.load();
    expect(provider.error, isNotNull);
    expect(provider.isLoading, isFalse);
  });

  test('clear forgets the sections', () async {
    final provider = CategoryProvider(
        service: FakeUserData(favorites: {'world'}), autoLoad: false);
    await provider.load();
    provider.clear();
    expect(provider.likedCategories, isEmpty);
    expect(provider.hasLoaded, isFalse);
  });

  test('ignores blank ids', () async {
    final data = FakeUserData();
    final provider = CategoryProvider(service: data, autoLoad: false);
    expect(await provider.toggleCategory('  '), isFalse);
    expect(data.writes, 0);
  });
}
