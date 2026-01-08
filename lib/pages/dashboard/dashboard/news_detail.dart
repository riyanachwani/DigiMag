import 'package:digimag/utils/date_utils.dart';
import 'package:flutter/material.dart';
import 'package:digimag/utils/services/api_services.dart';
import 'package:digimag/utils/providers/bookmark_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class NewsDetailPage extends StatefulWidget {
  final Article article;

  const NewsDetailPage({Key? key, required this.article}) : super(key: key);

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  Future<void> _toggleBookmark() async {
    final saved =
        await context.read<BookmarkProvider>().toggleBookmark(widget.article);
    if (!mounted || saved == null) {
      _showMessage('Could not update your bookmarks. Please try again.');
      return;
    }
    _showMessage(saved ? 'Saved to bookmarks' : 'Removed from bookmarks');
  }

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
      final opened =
          await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!opened) _showMessage('Could not open the story.');
    } catch (_) {
      _showMessage('Could not open the story.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBookmarked =
        context.watch<BookmarkProvider>().isBookmarked(widget.article);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.article.title,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            onPressed: _toggleBookmark,
            tooltip: isBookmarked ? 'Remove bookmark' : 'Save bookmark',
            icon: Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_border,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            widget.article.hasImage
                ? Image.network(
                    widget.article.image!,
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/news.png',
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                    ),
                  )
                : Image.asset(
                    'assets/images/news.png',
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                  ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.article.title,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "The Guardian",
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        DateText.short(widget.article.published),
                        style:
                            const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.article.description,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: _launchURL,
                      child: const Text("Read Full Article"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
