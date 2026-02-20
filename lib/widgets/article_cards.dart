import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:digimag/models/article.dart';
import 'package:digimag/pages/dashboard/dashboard/news_detail.dart';
import 'package:digimag/utils/date_utils.dart';
import 'package:digimag/utils/providers/bookmark_provider.dart';
import 'package:digimag/widgets/article_image.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/themes.dart';

void openArticle(BuildContext context, Article article) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => NewsDetailPage(article: article)),
  );
}

/// Saves or removes a story and tells the reader if that failed.
Future<void> toggleSaved(BuildContext context, Article article) async {
  final messenger = ScaffoldMessenger.of(context);
  final saved = await context.read<BookmarkProvider>().toggleBookmark(article);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(switch (saved) {
        true => 'Saved to your bookmarks',
        false => 'Removed from your bookmarks',
        null => 'Could not update your bookmarks. Please try again.',
      }),
      duration: const Duration(seconds: 2),
    ));
}

class BookmarkButton extends StatelessWidget {
  const BookmarkButton({super.key, required this.article, this.size = 22});

  final Article article;
  final double size;

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<BookmarkProvider>().isBookmarked(article);
    final palette = NewsPalette.of(context);
    return IconButton(
      tooltip: saved ? 'Remove bookmark' : 'Save for later',
      visualDensity: VisualDensity.compact,
      iconSize: size,
      onPressed: () => toggleSaved(context, article),
      icon: Icon(
        saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        color: saved ? palette.accent : palette.muted,
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final palette = NewsPalette.of(context);
    final when = DateText.relative(article.published);
    return Row(
      children: [
        Icon(Icons.schedule_rounded, size: 14, color: palette.muted),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            when.isEmpty ? 'The Guardian' : '$when  ·  The Guardian',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: palette.muted),
          ),
        ),
        BookmarkButton(article: article),
      ],
    );
  }
}

/// The large card at the top of a feed: photo, section, headline, summary.
class LeadStoryCard extends StatelessWidget {
  const LeadStoryCard({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NewsPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openArticle(context, article),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ArticleImage(url: article.image, monogramSize: 72),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 10, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (article.section.isNotEmpty) Kicker(article.section),
                    const SizedBox(height: 8),
                    Text(
                      article.title,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontSize: 24),
                    ),
                    if (article.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          article.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppFonts.serif,
                            fontSize: 15.5,
                            height: 1.45,
                            color: palette.muted,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    _Meta(article: article),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A compact row for the rest of a list: text on the left, photo on the right.
class StoryTile extends StatelessWidget {
  const StoryTile({super.key, required this.article, this.showDivider = true});

  final Article article;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => openArticle(context, article),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (article.section.isNotEmpty) ...[
                          Kicker(article.section),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          article.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontSize: 17),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 92,
                    height: 92,
                    child: ArticleImage(
                      url: article.image,
                      borderRadius: BorderRadius.circular(12),
                      monogramSize: 34,
                    ),
                  ),
                ],
              ),
            ),
            _Meta(article: article),
            if (showDivider) const Divider(),
          ],
        ),
      ),
    );
  }
}
