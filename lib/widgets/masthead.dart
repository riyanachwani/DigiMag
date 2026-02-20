import 'package:flutter/material.dart';

import 'package:digimag/widgets/themes.dart';

/// The DigiMag wordmark: the name in Gloock with a vermilion full stop.
class Masthead extends StatelessWidget {
  const Masthead({super.key, this.size = 26});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'DigiMag',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(children: [
          const TextSpan(text: 'DigiMag'),
          TextSpan(text: '.', style: TextStyle(color: scheme.primary)),
        ]),
        style: TextStyle(
          fontFamily: AppFonts.masthead,
          fontSize: size,
          height: 1.1,
          color: scheme.onSurface,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

/// A small uppercase label with a short red rule, used above story groups
/// and as the section name on cards ("WORLD NEWS").
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, this.showRule = false});

  final String text;
  final bool showRule;

  @override
  Widget build(BuildContext context) {
    final palette = NewsPalette.of(context);
    final label = Text(
      text.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: AppFonts.sans,
        fontWeight: FontWeight.w700,
        fontSize: 11.5,
        letterSpacing: 1.3,
        color: palette.accent,
      ),
    );
    if (!showRule) return label;
    return Row(
      children: [
        Container(width: 18, height: 3, color: palette.accent),
        const SizedBox(width: 8),
        Flexible(child: label),
      ],
    );
  }
}

/// A heading for a block of the page, with a hairline under it.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Kicker(title, showRule: true)),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
        ],
      ),
    );
  }
}
