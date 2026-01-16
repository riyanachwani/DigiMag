import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:digimag/utils/services/api_services.dart';
import 'package:digimag/pages/dashboard/dashboard/news_detail.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _debounce = Duration(milliseconds: 450);
  static const _minLength = 2;

  final ApiService _api = ApiService();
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

  Widget _status() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(),
      );
    }
    final text = _error ??
        (query.trim().length < _minLength
            ? 'Type at least $_minLength letters to search.'
            : 'No stories match "${query.trim()}".');
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(text, textAlign: TextAlign.center),
          if (_error != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => searchArticles(query),
              child: const Text('Try again'),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Search Articles",
          style: TextStyle(fontFamily: "RosebayRegular", fontSize: 20),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                _timer?.cancel();
                if (value.trim().length >= _minLength) searchArticles(value);
              },
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search Articles',
                border: OutlineInputBorder(),
              ),
              onChanged: _onChanged,
            ),
            const SizedBox(height: 10),
            isLoading || _error != null || articles.isEmpty
                ? _status()
                : Expanded(
                    child: ListView.builder(
                      itemCount: articles.length,
                      itemBuilder: (context, index) {
                        final article = articles[index];
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          child: Builder(
                            builder: (context) {
                              // 🔄 Ensures latest theme is applied
                              return ListTile(
                                title: Text(
                                  article.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontFamily: "RosebayRegular",
                                        fontSize: 16.0,
                                      ),
                                ),
                                subtitle: Text(
                                  article.description,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 14.0),
                                ),
                                onTap: () {
                                  // ✅ Navigate to News Detail Page
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => NewsDetailPage(
                                        article: article,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
