import 'package:flutter/material.dart';

import 'package:digimag/utils/routes/routes.dart';
import 'package:digimag/widgets/reading_page.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ReadingPage(
      appBarTitle: 'Privacy',
      kicker: 'Privacy policy',
      headline: 'How we look after your information',
      standfirst: 'At DigiMag we value your privacy. This page explains '
          'what we collect, how we use it and how we keep it safe.',
      numbered: true,
      sections: const [
        ReadingSection(
          'Information we collect',
          'Your name and email address when you create an account, the '
              'sections you follow and the stories you save.',
        ),
        ReadingSection(
          'How we use it',
          'To build your front page, keep your saved stories in sync, '
              'answer your messages and improve the app.',
        ),
        ReadingSection(
          'Keeping it safe',
          'Your account and reading data are stored with Firebase and are '
              'tied to your account.',
        ),
        ReadingSection(
          'Changes to this policy',
          'We may update this policy from time to time and will let you '
              'know about any important changes.',
        ),
      ],
      footer: OutlinedButton.icon(
        onPressed: () => Navigator.pushNamed(context, MyRoutes.contactRoute),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        icon: const Icon(Icons.mail_outline_rounded),
        label: const Text('Questions? Contact us'),
      ),
    );
  }
}
