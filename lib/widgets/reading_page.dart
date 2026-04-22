import 'package:flutter/material.dart';

import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/themes.dart';

/// One titled block of a long-form page.
class ReadingSection {
  const ReadingSection(this.title, this.body);

  final String title;
  final String body;
}

/// A long-form page (About, Privacy) set like a magazine feature.
class ReadingPage extends StatelessWidget {
  const ReadingPage({
    super.key,
    required this.appBarTitle,
    required this.kicker,
    required this.headline,
    required this.standfirst,
    required this.sections,
    this.numbered = false,
    this.footer,
  });

  final String appBarTitle;
  final String kicker;
  final String headline;
  final String standfirst;
  final List<ReadingSection> sections;
  final bool numbered;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NewsPalette.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Kicker(kicker, showRule: true),
                const SizedBox(height: 12),
                Text(headline,
                    style: theme.textTheme.displaySmall
                        ?.copyWith(fontSize: 34, height: 1.12)),
                const SizedBox(height: 12),
                Text(
                  standfirst,
                  style: TextStyle(
                    fontFamily: AppFonts.serif,
                    fontStyle: FontStyle.italic,
                    fontSize: 17,
                    height: 1.5,
                    color: palette.muted,
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(),
                for (var i = 0; i < sections.length; i++) ...[
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      if (numbered)
                        SizedBox(
                          width: 34,
                          child: Text(
                            '${i + 1}'.padLeft(2, '0'),
                            style: TextStyle(
                              fontFamily: AppFonts.masthead,
                              fontSize: 20,
                              color: palette.accent,
                            ),
                          ),
                        ),
                      Expanded(
                        child: Text(sections[i].title,
                            style: theme.textTheme.titleLarge),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    sections[i].body,
                    style: TextStyle(
                      fontFamily: AppFonts.serif,
                      fontSize: 16,
                      height: 1.6,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
                if (footer != null) ...[
                  const SizedBox(height: 30),
                  footer!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
