import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:digimag/main.dart';
import 'package:digimag/utils/date_utils.dart';
import 'package:digimag/utils/responsive.dart';
import 'package:digimag/utils/routes/routes.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/themes.dart';

/// The first screen a new reader sees, laid out like a newspaper's front page.
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeModel = context.watch<ThemeModel>();
    final isDark = themeModel.isDark(context);
    final wide = !Responsive.isMobile(context);

    final cover = _FrontPage(wide: wide);
    final actions = const _Actions();

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: () => themeModel.toggleTheme(context),
            icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: wide
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Row(
                    children: [
                      Expanded(flex: 3, child: cover),
                      const SizedBox(width: 48),
                      Expanded(flex: 2, child: actions),
                    ],
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [cover, const SizedBox(height: 32), actions],
                ),
              ),
      ),
    );
  }
}

class _FrontPage extends StatelessWidget {
  const _FrontPage({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NewsPalette.of(context);
    final ink = theme.colorScheme.onSurface;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Masthead(size: wide ? 72 : 54)),
          const SizedBox(height: 10),
          Container(height: 3, color: ink),
          const SizedBox(height: 3),
          Container(height: 1, color: ink),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    DateText.long(DateTime.now()),
                    style: TextStyle(fontSize: 12.5, color: palette.muted),
                  ),
                ),
                Text('Powered by The Guardian',
                    style: TextStyle(fontSize: 12.5, color: palette.muted)),
              ],
            ),
          ),
          Container(height: 1, color: ink),
          const SizedBox(height: 28),
          Text(
            'The world\'s news,\nedited for you.',
            style: theme.textTheme.displaySmall?.copyWith(
              fontSize: wide ? 52 : 40,
              height: 1.08,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Follow the sections you care about and get one calm, '
            'up-to-date front page. Save stories to read later, on any '
            'device, in light or dark.',
            style: TextStyle(
              fontFamily: AppFonts.serif,
              fontStyle: FontStyle.italic,
              fontSize: 17,
              height: 1.5,
              color: palette.muted,
            ),
          ),
          const SizedBox(height: 28),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Column(
                  kicker: 'Your sections',
                  text: 'World, tech, sport, culture and dozens more.',
                ),
              ),
              _ColumnRule(),
              Expanded(
                child: _Column(
                  kicker: 'Search',
                  text:
                      'Every story, from this morning back through the archive.',
                ),
              ),
              _ColumnRule(),
              Expanded(
                child: _Column(
                  kicker: 'Saved',
                  text: 'Bookmarks that follow your account.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({required this.kicker, required this.text});

  final String kicker;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Kicker(kicker),
        const SizedBox(height: 6),
        Text(
          text,
          style: TextStyle(
            fontFamily: AppFonts.serif,
            fontSize: 14,
            height: 1.4,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _ColumnRule extends StatelessWidget {
  const _ColumnRule();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 78,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: NewsPalette.of(context).rule,
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    final palette = NewsPalette.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: () => Navigator.pushNamed(context, MyRoutes.registerRoute),
          child: const Text('Create a free account'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => Navigator.pushNamed(context, MyRoutes.signinRoute),
          style:
              OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          child: const Text('I already have an account'),
        ),
        const SizedBox(height: 16),
        Text(
          'Free to read. No ads, no paywall.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: palette.muted),
        ),
      ],
    );
  }
}
