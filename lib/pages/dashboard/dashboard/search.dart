import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';

import 'package:digimag/utils/services/api_services.dart';
import 'package:digimag/widgets/article_cards.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/state_message.dart';
import 'package:digimag/widgets/themes.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.api});

  final ApiService? api;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _debounce = Duration(milliseconds: 450);
  static const _minLength = 2;

  static const suggestions = [
    'Climate',
    'Elections',
    'Artificial intelligence',
    'Football',
    'Space',
    'Markets',
  ];

  late final ApiService _api = widget.api ?? ApiService();
  final TextEditingController _controller = TextEditingController();
  Timer? _timer;
  int _requestId = 0;

  String query = '';
  List<Article> articles = [];
  bool isLoading = false;
  String? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Waits for the reader to stop typing before searching, instead of
  /// sending one request per key press.
  void _onChanged(String value) {
    query = value;
    _timer?.cancel();
    if (value.trim().length < _minLength) {
      _requestId++;
      setState(() {
        articles = [];
        isLoading = false;
        _error = null;
      });
      return;
    }
    _timer = Timer(_debounce, () => searchArticles(value));
  }

  Future<void> searchArticles(String value) async {
    final id = ++_requestId;
    setState(() {
      isLoading = true;
      _error = null;
    });
    try {
      final results = await _api.searchArticles(value);
      // A slower, older request must not overwrite newer results.
      if (!mounted || id != _requestId) return;
      setState(() => articles = results);
    } on ApiException catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() => _error = e.message);
    } catch (e) {
      log('Error searching articles: $e');
      if (!mounted || id != _requestId) return;
      setState(() => _error = 'Search failed. Please try again.');
    } finally {
      if (mounted && id == _requestId) setState(() => isLoading = false);
    }
  }

  void _searchFor(String text) {
    _timer?.cancel();
    _controller.text = text;
    _controller.selection =
        TextSelection.collapsed(offset: _controller.text.length);
    query = text;
    FocusScope.of(context).unfocus();
    searchArticles(text);
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  Widget _body() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return StateMessage(
        icon: Icons.wifi_off_rounded,
        title: 'Search didn\'t work',
        message: _error,
        actionLabel: 'Try again',
        onAction: () => searchArticles(query),
      );
    }
    if (query.trim().length < _minLength) return _suggestions();
    if (articles.isEmpty) {
      return StateMessage(
        icon: Icons.search_off_rounded,
        title: 'No stories found',
        message: 'Nothing matches "${query.trim()}". Try other words.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: articles.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Kicker(
              '${articles.length} ${articles.length == 1 ? 'story' : 'stories'} for "${query.trim()}"',
              showRule: true,
            ),
          );
        }
        return StoryTile(
          article: articles[index - 1],
          showDivider: index < articles.length,
        );
      },
    );
  }

  Widget _suggestions() {
    final palette = NewsPalette.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const Kicker('Popular topics', showRule: true),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final topic in suggestions)
              ActionChip(
                avatar: Icon(Icons.trending_up_rounded,
                    size: 16, color: palette.accent),
                label: Text(topic),
                onPressed: () => _searchFor(topic),
              ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          'Search every story The Guardian has published, from today\'s '
          'headlines back through the archive.',
          style: TextStyle(color: palette.muted, height: 1.5),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Text('Search',
              style: Theme.of(context).textTheme.headlineMedium),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: (value) {
                _timer?.cancel();
                if (value.trim().length >= _minLength) searchArticles(value);
              },
              decoration: InputDecoration(
                hintText: 'Search stories, people, places',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _clear,
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: NewsPalette.of(context).rule),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary, width: 1.6),
                ),
              ),
            ),
          ),
        ),
        Expanded(child: _body()),
      ],
    );
  }
}
