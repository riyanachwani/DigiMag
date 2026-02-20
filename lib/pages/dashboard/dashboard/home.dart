import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:digimag/utils/date_utils.dart';
import 'package:digimag/utils/providers/category_provider.dart';
import 'package:digimag/utils/services/api_services.dart';
import 'package:digimag/widgets/article_cards.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/state_message.dart';
import 'package:digimag/widgets/themes.dart';

/// "Today": the reader's front page, built from the sections they follow.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.api, this.onBrowseSections});

  final ApiService? api;

  /// Opens the Sections tab from the empty state.
  final VoidCallback? onBrowseSections;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ApiService _api = widget.api ?? ApiService();
  Future<List<Article>>? _articlesFuture;
  List<String> _loadedFor = const [];

  /// Only refetch when the followed sections actually change, not on
  /// every rebuild (theme toggle, bookmark tap and so on).
  void _syncFeed(List<String> favorites) {
    final sorted = [...favorites]..sort();
    if (_articlesFuture != null && listEquals(sorted, _loadedFor)) return;
    _loadedFor = sorted;
    _articlesFuture = _fetch(sorted);
  }

  Future<void> _refresh() async {
    final future = _fetch(_loadedFor);
    setState(() => _articlesFuture = future);
    try {
      await future;
    } catch (_) {
      // The FutureBuilder shows the error.
    }
  }

  Future<List<Article>> _fetch(List<String> sections) async {
    if (sections.isEmpty) return [];
    log('Loading feed for ${sections.length} sections');
    return _api.getArticlesByCategories(sections);
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryProvider>();
    if (!categories.hasLoaded && categories.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    _syncFeed(categories.likedCategories.toList());

    return FutureBuilder<List<Article>>(
      future: _articlesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return StateMessage(
            icon: Icons.wifi_off_rounded,
            title: 'The news didn\'t load',
            message: snapshot.error is ApiException
                ? snapshot.error.toString()
                : 'Something went wrong while loading the news.',
            actionLabel: 'Try again',
            onAction: _refresh,
          );
        }
        if (_loadedFor.isEmpty) {
          return StateMessage(
            icon: Icons.auto_stories_outlined,
            title: 'Build your front page',
            message: 'Follow a few sections and their latest stories '
                'will appear here.',
            actionLabel: 'Choose sections',
            onAction: widget.onBrowseSections,
          );
        }
        final articles = snapshot.data ?? const <Article>[];
        if (articles.isEmpty) {
          return StateMessage(
            icon: Icons.inbox_outlined,
            title: 'All caught up',
            message: 'No new stories in your sections right now.',
            actionLabel: 'Refresh',
            onAction: _refresh,
          );
        }

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: articles.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _DateLine(sections: _loadedFor.length);
              }
              if (index == 1) return LeadStoryCard(article: articles.first);
              final i = index - 1;
              if (i == 1) {
                return Column(
                  children: [
                    const SectionHeading('Latest from your sections'),
                    StoryTile(article: articles[i]),
                  ],
                );
              }
              return StoryTile(
                article: articles[i],
                showDivider: i < articles.length - 1,
              );
            },
          ),
        );
      },
    );
  }
}

class _DateLine extends StatelessWidget {
  const _DateLine({required this.sections});

  final int sections;

  @override
  Widget build(BuildContext context) {
    final palette = NewsPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateText.long(DateTime.now()),
            style: TextStyle(fontSize: 13, color: palette.muted),
          ),
          const SizedBox(height: 4),
          Text(
            'Your briefing',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Kicker(
            'From ${sections == 1 ? '1 section' : '$sections sections'} you follow',
            showRule: true,
          ),
        ],
      ),
    );
  }
}
