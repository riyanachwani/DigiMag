import 'dart:convert';

import 'package:digimag/main.dart';
import 'package:digimag/pages/dashboard/dashboard/categories.dart';
import 'package:digimag/pages/dashboard/dashboard/home.dart';
import 'package:digimag/pages/dashboard/dashboard/search.dart';
import 'package:digimag/utils/providers/bookmark_provider.dart';
import 'package:digimag/utils/providers/category_provider.dart';
import 'package:digimag/utils/services/api_services.dart';
import 'package:digimag/widgets/article_cards.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/state_message.dart';
import 'package:digimag/widgets/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_user_data.dart';

Map<String, dynamic> _story(int i, String section) => {
      'id': '$section/story-$i',
      'webUrl': 'https://example.com/$section/$i',
      'webPublicationDate': '2026-12-13T0$i:00:00Z',
      'sectionName': section,
      'fields': {'headline': 'Headline $i', 'trailText': 'Summary $i'},
    };

ApiService _api({int stories = 3, bool fail = false}) {
  return ApiService(
    client: MockClient((request) async {
      if (fail) return http.Response('oops', 500);
      if (request.url.path == '/sections') {
        return http.Response(
            jsonEncode({
              'response': {
                'status': 'ok',
                'results': [
                  {'id': 'world', 'webTitle': 'World news'},
                  {'id': 'technology', 'webTitle': 'Technology'},
                ]
              }
            }),
            200);
      }
      final section = request.url.queryParameters['section'] ?? 'search';
      return http.Response(
          jsonEncode({
            'response': {
              'status': 'ok',
              'results': [for (var i = 1; i <= stories; i++) _story(i, section)]
            }
          }),
          200);
    }),
  );
}

Future<FakeUserData> _pump(WidgetTester tester, Widget child,
    {Set<String>? following}) async {
  SharedPreferences.setMockInitialValues({});
  // A tall phone, so the whole feed is laid out.
  tester.view.physicalSize = const Size(1170, 6000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final data = FakeUserData(favorites: following);
  final categories = CategoryProvider(service: data, autoLoad: false);
  await categories.load();
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeModel(autoLoad: false)),
      ChangeNotifierProvider.value(value: categories),
      ChangeNotifierProvider(create: (_) => BookmarkProvider(service: data)),
    ],
    child: MaterialApp(
      theme: MyTheme.lightTheme(),
      home: Scaffold(body: child),
    ),
  ));
  await tester.pumpAndSettle();
  return data;
}

void main() {
  testWidgets('Today asks new readers to choose sections', (tester) async {
    var opened = false;
    await _pump(tester, HomePage(api: _api(), onBrowseSections: () {
      opened = true;
    }));
    expect(find.text('Build your front page'), findsOneWidget);
    await tester.tap(find.text('Choose sections'));
    expect(opened, isTrue);
  });

  testWidgets('Today shows a lead story and tiles', (tester) async {
    await _pump(tester, HomePage(api: _api()), following: {'world'});
    expect(find.text('Your briefing'), findsOneWidget);
    expect(find.byType(LeadStoryCard), findsOneWidget);
    expect(find.byType(StoryTile), findsNWidgets(2));
    expect(find.text('Headline 3'), findsOneWidget);
  });

  testWidgets('Today shows a retry when the news fails', (tester) async {
    await _pump(tester, HomePage(api: _api(fail: true)), following: {'world'});
    expect(find.byType(StateMessage), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('bookmarking a story saves it', (tester) async {
    final data =
        await _pump(tester, HomePage(api: _api()), following: {'world'});
    await tester.tap(find.byType(BookmarkButton).first);
    await tester.pumpAndSettle();
    expect(data.bookmarks, hasLength(1));
    expect(find.text('Saved to your bookmarks'), findsOneWidget);
  });

  testWidgets('search offers topics and shows results', (tester) async {
    await _pump(tester, SearchPage(api: _api(stories: 2)));
    expect(find.text('Popular topics'.toUpperCase()), findsOneWidget);
    await tester.tap(find.text('Climate'));
    await tester.pumpAndSettle();
    expect(find.byType(StoryTile), findsNWidgets(2));
    expect(find.textContaining('2 STORIES'), findsOneWidget);
  });

  testWidgets('sections can be followed', (tester) async {
    final data = await _pump(tester, CategoriesPage(api: _api()));
    expect(find.text('Technology'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Follow').first);
    await tester.pumpAndSettle();
    expect(data.favorites, hasLength(1));
    expect(find.textContaining('FOLLOWING'), findsOneWidget);
  });

  testWidgets('masthead and dark theme render', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: MyTheme.darkTheme(),
      home: const Scaffold(body: Masthead()),
    ));
    expect(find.bySemanticsLabel('DigiMag'), findsOneWidget);
    expect(NewsPalette.of(tester.element(find.byType(Masthead))).accent,
        AppColors.ember);
  });
}
