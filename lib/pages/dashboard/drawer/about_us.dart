import 'package:flutter/material.dart';

import 'package:digimag/utils/routes/routes.dart';
import 'package:digimag/widgets/reading_page.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ReadingPage(
      appBarTitle: 'About',
      kicker: 'About DigiMag',
      headline: 'Your daily dose of information',
      standfirst: 'DigiMag gathers the latest reporting from The Guardian '
          'into one calm front page, shaped by the sections you follow.',
      sections: const [
        ReadingSection(
          'Our mission',
          'To deliver accurate, engaging and timely news, and to help '
              'readers understand the stories that shape their everyday '
              'lives.',
        ),
        ReadingSection(
          'Our vision',
          'A trusted place to keep up with the world, connecting readers '
              'everywhere and helping build an informed community.',
        ),
        ReadingSection(
          'What we value',
          'Accuracy, integrity, transparency, new ideas, and putting '
              'readers first.',
        ),
        ReadingSection(
          'Where the news comes from',
          'Stories, photos and summaries come from The Guardian\'s Open '
              'Platform. Tap "Read the full story" on any article to read '
              'it on The Guardian\'s website.',
        ),
      ],
      footer: OutlinedButton.icon(
        onPressed: () => Navigator.pushNamed(context, MyRoutes.contactRoute),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        icon: const Icon(Icons.mail_outline_rounded),
        label: const Text('Get in touch'),
      ),
    );
  }
}
