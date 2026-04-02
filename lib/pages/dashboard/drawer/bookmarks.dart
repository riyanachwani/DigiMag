import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:digimag/utils/providers/bookmark_provider.dart';
import 'package:digimag/utils/services/api_services.dart';
import 'package:digimag/widgets/article_cards.dart';
import 'package:digimag/widgets/state_message.dart';
import 'package:digimag/widgets/themes.dart';

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<BookmarkProvider>().loadBookmarks();
    });
  }

  Future<bool> _remove(Article article) async {
    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<BookmarkProvider>();
    final saved = await provider.toggleBookmark(article);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(saved == null
            ? 'Could not remove the bookmark. Please try again.'
            : 'Removed from your bookmarks'),
        action: saved == false
            ? SnackBarAction(
                label: 'Undo',
                onPressed: () => provider.toggleBookmark(article),
              )
            : null,
      ));
    return saved == false;
  }

  @override
  Widget build(BuildContext context) {
    final bookmarks = context.watch<BookmarkProvider>().bookmarks;
    final palette = NewsPalette.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved stories')),
      body: bookmarks.isEmpty
          ? const StateMessage(
              icon: Icons.bookmark_border_rounded,
              title: 'Nothing saved yet',
              message: 'Tap the bookmark on any story to keep it here '
                  'for later.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: bookmarks.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Text(
                      '${bookmarks.length} saved  ·  swipe left to remove',
                      style: TextStyle(fontSize: 13, color: palette.muted),
                    ),
                  );
                }
                final article = bookmarks[index - 1];
                return Dismissible(
                  key: ValueKey(article.bookmarkKey),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) => _remove(article),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Icon(Icons.delete_outline_rounded,
                        color: Theme.of(context).colorScheme.onErrorContainer),
                  ),
                  child: StoryTile(
                    article: article,
                    showDivider: index < bookmarks.length,
                  ),
                );
              },
            ),
    );
  }
}
