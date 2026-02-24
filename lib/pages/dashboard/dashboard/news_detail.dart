import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:digimag/utils/date_utils.dart';
import 'package:digimag/utils/providers/bookmark_provider.dart';
import 'package:digimag/utils/services/api_services.dart';
import 'package:digimag/widgets/article_cards.dart';
import 'package:digimag/widgets/article_image.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/themes.dart';

class NewsDetailPage extends StatefulWidget {
  const NewsDetailPage({super.key, required this.article});

  final Article article;

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Opens the full story in the browser, and tells the reader if it can't.
  Future<void> _launchURL() async {
    final url = Uri.tryParse(widget.article.url);
    if (url == null || !url.hasScheme) {
      _showMessage('This story has no link to open.');
      return;
    }
    try {
      final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!opened) _showMessage('Could not open the story.');
    } catch (_) {
      _showMessage('Could not open the story.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final theme = Theme.of(context);
    final palette = NewsPalette.of(context);
    final saved = context.watch<BookmarkProvider>().isBookmarked(article);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            leading: const _RoundAction(child: BackButton()),
            actions: [
              _RoundAction(
                child: IconButton(
                  tooltip: saved ? 'Remove bookmark' : 'Save for later',
                  onPressed: () => toggleSaved(context, article),
                  icon: Icon(saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded),
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: ArticleImage(url: article.image, monogramSize: 96),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (article.section.isNotEmpty)
                    Kicker(article.section, showRule: true),
                  const SizedBox(height: 12),
                  Text(
                    article.title,
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontSize: 30, height: 1.18),
                  ),
                  if (article.description.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      article.description,
                      style: TextStyle(
                        fontFamily: AppFonts.serif,
                        fontStyle: FontStyle.italic,
                        fontSize: 18,
                        height: 1.5,
                        color: palette.muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: palette.sunken,
                        child: Text('G',
                            style: TextStyle(
                                fontFamily: AppFonts.masthead,
                                fontSize: 18,
                                color: theme.colorScheme.onSurface)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('The Guardian',
                                style: theme.textTheme.titleSmall),
                            Text(
                              article.published == null
                                  ? 'Date not given'
                                  : DateText.long(article.published!),
                              style:
                                  TextStyle(fontSize: 13, color: palette.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 22),
                  Text(
                    'This is a summary. The full story, with photos and '
                    'updates, is on The Guardian\'s website.',
                    style: TextStyle(color: palette.muted, height: 1.5),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _launchURL,
                    icon: const Icon(Icons.open_in_new_rounded, size: 20),
                    label: const Text('Read the full story'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => toggleSaved(context, article),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50)),
                    icon: Icon(saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_add_outlined),
                    label: Text(saved ? 'Saved' : 'Save for later'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps the app bar buttons readable on top of a photo.
class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
          shape: BoxShape.circle,
        ),
        child: child,
      ),
    );
  }
}
