import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:digimag/utils/providers/category_provider.dart';
import 'package:digimag/utils/services/api_services.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/state_message.dart';
import 'package:digimag/widgets/themes.dart';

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
    final palette = NewsPalette.of(context);

    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return StateMessage(
        icon: Icons.wifi_off_rounded,
        title: 'Sections didn\'t load',
        message: _error,
        actionLabel: 'Try again',
        onAction: _loadSections,
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Text('Sections',
              style: Theme.of(context).textTheme.headlineMedium),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Follow the sections you want on your front page.',
            style: TextStyle(color: palette.muted),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.filter_list_rounded),
              hintText: 'Find a section',
            ),
            onChanged: (value) => setState(() => _filter = value),
          ),
        ),
        if (liked.isNotEmpty) ...[
          SectionHeading('Following  ·  ${liked.length}'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final section in liked)
                  InputChip(
                    label: Text(section.title),
                    selected: true,
                    showCheckmark: false,
                    avatar: Icon(Icons.check_rounded,
                        size: 16,
                        color: Theme.of(context).colorScheme.onPrimary),
                    selectedColor: palette.accent,
                    labelStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    deleteIcon: Icon(Icons.close_rounded,
                        size: 16,
                        color: Theme.of(context).colorScheme.onPrimary),
                    deleteButtonTooltipMessage: 'Unfollow',
                    onDeleted: () => _toggle(section),
                    onPressed: () => _toggle(section),
                  ),
              ],
            ),
          ),
        ],
        if (others.isNotEmpty) ...[
          SectionHeading(liked.isEmpty ? 'All sections' : 'More sections'),
          for (final section in others)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              title: Text(section.title,
                  style: Theme.of(context).textTheme.titleMedium),
              trailing: OutlinedButton.icon(
                onPressed: () => _toggle(section),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Follow'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
        ],
        if (matching.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: StateMessage(
              icon: Icons.search_off_rounded,
              title: 'No sections match',
              message: 'Try a shorter word.',
            ),
          ),
      ],
    );
  }
}
