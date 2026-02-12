import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:digimag/utils/providers/category_provider.dart';
import 'package:digimag/utils/services/api_services.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key, this.api});

  final ApiService? api;

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  late final ApiService _api = widget.api ?? ApiService();
  List<NewsSection> _sections = [];
  bool _isLoading = false;
  String? _error;
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _loadSections();
  }

  Future<void> _loadSections() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final sections = await _api.getSections();
      if (mounted) setState(() => _sections = sections);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      log('Error loading sections: $e');
      if (mounted) setState(() => _error = 'Could not load the sections.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggle(NewsSection section) async {
    final saved =
        await context.read<CategoryProvider>().toggleCategory(section.id);
    if (!saved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not save your change. Please try again.')));
    }
  }

  List<NewsSection> _matching() {
    final q = _filter.trim().toLowerCase();
    if (q.isEmpty) return _sections;
    return _sections
        .where((s) =>
            s.title.toLowerCase().contains(q) || s.id.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();
    final matching = _matching();
    final liked = matching.where((s) => provider.isLiked(s.id)).toList();
    final others = matching.where((s) => !provider.isLiked(s.id)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Categories",
          style: TextStyle(fontFamily: "RosebayRegular", fontSize: 20),
        ),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!),
                      const SizedBox(height: 12),
                      OutlinedButton(
                          onPressed: _loadSections,
                          child: const Text('Try again')),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search categories',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) => setState(() => _filter = value),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          _buildSection('Following', liked),
                          _buildSection('More sections', others),
                          if (matching.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(
                                  child:
                                      Text('No sections match your search.')),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildSection(String title, List<NewsSection> sections) {
    if (sections.isEmpty) return const SizedBox.shrink();
    final provider = context.watch<CategoryProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Text(title,
              style:
                  const TextStyle(fontFamily: "RosebayRegular", fontSize: 18)),
        ),
        ...sections.map((section) {
          final isFavorite = provider.isLiked(section.id);
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 15.0),
            child: ListTile(
              title: Text(section.title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: IconButton(
                tooltip: isFavorite ? 'Unfollow' : 'Follow',
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.grey,
                ),
                onPressed: () => _toggle(section),
              ),
            ),
          );
        }),
      ],
    );
  }
}
