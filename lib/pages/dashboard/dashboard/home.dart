import 'dart:developer';
import 'package:digimag/pages/dashboard/dashboard/news_detail.dart';
import 'package:digimag/utils/services/api_services.dart';
import 'package:digimag/utils/providers/bookmark_provider.dart';
import 'package:digimag/utils/providers/category_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<List<Article>>? _articlesFuture;

  @override
  void initState() {
    super.initState();
    Provider.of<BookmarkProvider>(context, listen: false).loadBookmarks();
  }

Future<List<Article>> _fetchArticles(List<String> categoryforHome) async {
  log("🟢 Favorite Categories in HomePage: $categoryforHome");

  // Check if categoryforHome is not empty
  if (categoryforHome.isNotEmpty) {
    try {
      // Fetch sectionIds from category names
      final sectionIds = await _getSectionIdsFromCategories(categoryforHome);

      // Fetch articles using the sectionIds
      final favoriteArticles = await ApiService().getArticlesByCategories(sectionIds);

      if (favoriteArticles.isNotEmpty) {
        log("✅ Found articles for favorite categories: ${favoriteArticles.length}");
        return favoriteArticles;
      } else {
        log("⚠️ No articles found for liked categories.");
        return [];
      }
    } catch (e) {
      log("❌ Error occurred while fetching articles: $e");
      return [];
    }
  } else {
    log("⚠️ No favorite categories selected. Fetching all articles.");
    return []; // Return empty list if no liked categories
  }
}

// Helper method to convert category names to sectionIds
Future<List<String>> _getSectionIdsFromCategories(List<String> categories) async {
  final sectionIds = <String>[];

  // Fetch all sections and their section IDs
  final sectionMapping = await ApiService().getSectionIds();

  // Map category names to section IDs
  for (var category in categories) {
    final sectionId = sectionMapping[category];
    if (sectionId != null) {
      sectionIds.add(sectionId); // Add the valid sectionId to the list
    } else {
      log("⚠️ No matching sectionId found for category: $category");
    }
  }

  return sectionIds;
}

  Future<void> _toggleBookmark(Article article) async {
    final bookmarkProvider =
        Provider.of<BookmarkProvider>(context, listen: false);
    final isBookmarked =
        bookmarkProvider.bookmarks.any((b) => b['title'] == article.title);

    if (isBookmarked) {
      final bookmark = bookmarkProvider.bookmarks
          .firstWhere((b) => b['title'] == article.title);
      await bookmarkProvider.removeBookmark(bookmark['id']);
      log("❌ Bookmark removed: ${article.title}");
    } else {
      await bookmarkProvider.addBookmark({
        'title': article.title,
        'description': article.description,
        'image': article.image,
        'url': article.url,
        'publishedDate': article.publishedDate,
        'category': article.category,
        'categoryforHome': article.categoryforHome,
      });
      log("✅ Bookmark added: ${article.title}");
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🔄 Listen for changes in favorite categories in real-time
    final favoriteCategories =
        context.watch<CategoryProvider>().likedCategories.toList();

    return Scaffold(
      body: FutureBuilder<List<Article>>(
        future:
            _fetchArticles(favoriteCategories), // 🟢 Fetch articles dynamically
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No articles found. Please try liking some categories!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            );
          }

          final articles = snapshot.data!
              .where((article) =>
                  article.image != null && article.image!.isNotEmpty)
              .toList();

          if (articles.isEmpty) {
            return const Center(
                child: Text('No articles with images available.'));
          }

          return Consumer<BookmarkProvider>(
            builder: (context, bookmarkProvider, child) {
              return ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: articles.length,
                itemBuilder: (context, index) {
                  final article =
                      articles[index]; // Get the article from the list
                  final isBookmarked = bookmarkProvider.bookmarks
                      .any((b) => b['title'] == article.title);

                  return GestureDetector(
                    onTap: () {
                      // 🟢 Navigate to NewsDetailPage with the selected article
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NewsDetailPage(
                            article: article,
                          ),
                        ),
                      );
                    },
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
                              article.image!,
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
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Text(
                                            article.category,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.blue,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(width: 5),
                                          const Text(
                                            '|',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            "The Guardian",
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      "${DateTime.parse(article.publishedDate).toLocal()}"
                                          .split(' ')[0],
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        isBookmarked
                                            ? Icons.bookmark
                                            : Icons.bookmark_border,
                                        color: isBookmarked
                                            ? Colors.blue
                                            : Colors.grey,
                                      ),
                                      onPressed: () => _toggleBookmark(article),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
