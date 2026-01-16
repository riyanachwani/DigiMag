import 'dart:developer';

import 'package:digimag/utils/services/api_services.dart';
import 'package:digimag/utils/providers/bookmark_provider.dart';
import 'package:digimag/utils/providers/category_provider.dart'; // Import CategoryProvider
import 'package:digimag/utils/date_utils.dart';
import 'package:digimag/pages/dashboard/dashboard/news_detail.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<List<Article>>? _articlesFuture;
  List<String> _loadedFor = const [];

  /// Only refetch when the followed sections actually change, not on
  /// every rebuild (theme toggle, bookmark tap and so on).
  void _syncFeed(List<String> favorites) {
    final sorted = [...favorites]..sort();
    if (_articlesFuture != null && listEquals(sorted, _loadedFor)) return;
    _loadedFor = sorted;
    _articlesFuture = _fetchFavoriteCategoryArticles(sorted);
  }

  Future<void> _refresh() async {
    final future = _fetchFavoriteCategoryArticles(_loadedFor);
    setState(() => _articlesFuture = future);
    try {
      await future;
    } catch (_) {
      // The FutureBuilder shows the error.
    }
  }

  Future<List<Article>> _fetchFavoriteCategoryArticles(
      List<String> favoriteCategories) async {
    if (favoriteCategories.isEmpty) return [];
    log('Loading feed for ${favoriteCategories.length} sections');
    return ApiService().getArticlesByCategories(favoriteCategories);
  }

  Future<void> _toggleBookmark(Article article) async {
    final saved =
        await context.read<BookmarkProvider>().toggleBookmark(article);
    if (!mounted || saved != null) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Could not update your bookmarks. Please try again.')));
  }

  @override
  Widget build(BuildContext context) {
    // 🔄 Listen for changes in favorite categories in real-time
    final categories = context.watch<CategoryProvider>();
    if (!categories.hasLoaded && categories.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    _syncFeed(categories.likedCategories.toList());

    return Scaffold(
      body: FutureBuilder<List<Article>>(
        future: _articlesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? snapshot.error.toString()
                : 'Something went wrong while loading the news.';
            return _message(message, action: 'Try again', onPressed: _refresh);
          } else if (_loadedFor.isEmpty) {
            return _message(
                'Follow a few sections in Categories to build your feed.');
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _message('No new stories in your sections right now.',
                action: 'Refresh', onPressed: _refresh);
          }

          // Stories without a photo used to be hidden; they now show with a
          // placeholder so the feed doesn't silently drop news.
          final articles = snapshot.data!;

          return Consumer<BookmarkProvider>(
            builder: (context, bookmarkProvider, child) {
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(10),
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    final article = articles[index];
                    final isBookmarked = bookmarkProvider.isBookmarked(article);

                    return InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NewsDetailPage(article: article),
                        ),
                      ),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12)),
                              child: Image.network(
                                article.image ?? '',
                                width: double.infinity,
                                height: 200,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset('assets/images/news.png',
                                      height: 200, fit: BoxFit.cover);
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    article.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontFamily: "RosebayRegular",
                                          fontSize: 20.0,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.color,
                                        ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    article.description,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontSize: 14.0,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.color,
                                        ),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "The Guardian",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            DateText.short(article.published),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                          ),
                                          const SizedBox(width: 8),
                                          GestureDetector(
                                            onTap: () =>
                                                _toggleBookmark(article),
                                            child: Icon(
                                              isBookmarked
                                                  ? Icons.bookmark
                                                  : Icons.bookmark_border,
                                              color: isBookmarked
                                                  ? Colors.blue
                                                  : Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _message(String text, {String? action, VoidCallback? onPressed}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onPressed, child: Text(action)),
            ],
          ],
        ),
      ),
    );
  }
}
