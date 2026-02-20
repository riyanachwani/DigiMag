import 'package:flutter/material.dart';

import 'package:digimag/widgets/themes.dart';

/// A story photo that never shows a broken image: while loading, and when
/// there is no photo or it fails, it shows a quiet placeholder with the
/// DigiMag initial instead.
class ArticleImage extends StatelessWidget {
  const ArticleImage({
    super.key,
    required this.url,
    this.borderRadius = BorderRadius.zero,
    this.monogramSize = 40,
  });

  final String? url;
  final BorderRadius borderRadius;
  final double monogramSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = _Placeholder(size: monogramSize);
    final source = url;
    return ClipRRect(
      borderRadius: borderRadius,
      child: (source == null || source.isEmpty)
          ? placeholder
          : Image.network(
              source,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (context, error, stack) => placeholder,
            ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = NewsPalette.of(context);
    return Container(
      color: palette.sunken,
      alignment: Alignment.center,
      child: Text(
        'D',
        style: TextStyle(
          fontFamily: AppFonts.masthead,
          fontSize: size,
          color: palette.muted.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}
