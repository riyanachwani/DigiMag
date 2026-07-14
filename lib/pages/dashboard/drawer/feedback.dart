import 'dart:developer';

import 'package:flutter/material.dart';

import 'package:digimag/utils/services/email_service.dart';
import 'package:digimag/utils/services/user_services.dart';
import 'package:digimag/utils/validators.dart';
import 'package:digimag/widgets/auth_widgets.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/themes.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _feedbackController = TextEditingController();
  final UserService _userService = UserService(); // Instance of UserService
  int _rating = 0; // To store star rating
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadUserInfo(); // Fetch user info when the page loads
  }

  /// **Fetch user name and email from Firestore and auto-fill fields**
  Future<void> _loadUserInfo() async {
    try {
      Map<String, String?> userInfo = await _userService.getUserInfo();
      if (!mounted) return;
      setState(() {
        _nameController.text = userInfo['Name'] ?? '';
        _emailController.text = userInfo['Email'] ?? '';
      });
    } catch (e) {
      log('Failed to load user info: $e');
    }
  }

  /// **Send Feedback via EmailJS Gmail API**
  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;
    if (_rating == 0) {
      _showSnackBar('Please tap a star to rate the app.');
      return;
    }

    setState(() => _isLoading = true);

    // EmailJS API details
    final error = await EmailService().send(EmailService.feedbackTemplate, {
      'user_name': _nameController.text.trim(),
      'user_email': _emailController.text.trim(),
      'user_feedback': _feedbackController.text.trim(),
      'user_rating': '$_rating/5 ${'⭐' * _rating}',
    });
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (error == null) {
      _showSnackBar('Thanks for your feedback!');
      _clearForm();
    } else {
      _showSnackBar(error);
    }
  }

  /// **Show SnackBar message**
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// **Clear Form Fields**
  void _clearForm() {
    _feedbackController.clear();
    setState(() => _rating = 0);
  }

  static const _ratingLabels = [
    'Tap a star to rate',
    'Poor',
    'Fair',
    'Good',
    'Very good',
    'Excellent',
  ];

  Widget _buildStarRating() {
    final palette = NewsPalette.of(context);
    return Row(
      children: [
        for (var i = 0; i < 5; i++)
          IconButton(
            tooltip: '${i + 1} of 5',
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() => _rating = i + 1),
            icon: Icon(
              i < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
              color: i < _rating ? palette.accent : palette.muted,
              size: 32,
            ),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(_ratingLabels[_rating],
              style: TextStyle(color: palette.muted)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NewsPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Kicker('Feedback', showRule: true),
                  const SizedBox(height: 12),
                  Text('Tell us what you think',
                      style: theme.textTheme.displaySmall
                          ?.copyWith(fontSize: 32, height: 1.12)),
                  const SizedBox(height: 10),
                  Text(
                    'Your rating and comments help decide what we improve next.',
                    style: TextStyle(
                      fontFamily: AppFonts.serif,
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      height: 1.5,
                      color: palette.muted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('How are you finding DigiMag?',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  _buildStarRating(),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    validator: Validators.name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Your name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _emailController,
                    validator: Validators.email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Your email',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _feedbackController,
                    validator: (value) => Validators.message(value),
                    minLines: 5,
                    maxLines: 8,
                    maxLength: 1000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'What should we keep or change?',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  BusyButton(
                    label: 'Send feedback',
                    busy: _isLoading,
                    onPressed: _submitFeedback,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
