import 'dart:developer';

import 'package:flutter/material.dart';

import 'package:digimag/utils/services/email_service.dart';
import 'package:digimag/utils/services/user_services.dart';
import 'package:digimag/utils/validators.dart';
import 'package:digimag/widgets/auth_widgets.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/themes.dart';

class ContactUsPage extends StatefulWidget {
  const ContactUsPage({super.key});

  @override
  State<ContactUsPage> createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  final UserService _userService = UserService(); // Instance of UserService

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  /// **Load user info from Firestore**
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

  Future<void> _sendEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final error = await EmailService().send(EmailService.contactTemplate, {
      'user_name': _nameController.text.trim(),
      'user_email': _emailController.text.trim(),
      'user_message': _messageController.text.trim(),
    });
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (error == null) {
      _showSnackBar('Thanks! Your message has been sent.');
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
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NewsPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Contact us')),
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
                  const Kicker('Contact us', showRule: true),
                  const SizedBox(height: 12),
                  Text('Get in touch',
                      style: theme.textTheme.displaySmall
                          ?.copyWith(fontSize: 32, height: 1.12)),
                  const SizedBox(height: 10),
                  Text(
                    'Questions, ideas or a story you think we missed? We read every message.',
                    style: TextStyle(
                      fontFamily: AppFonts.serif,
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      height: 1.5,
                      color: palette.muted,
                    ),
                  ),
                  const SizedBox(height: 24),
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
                    controller: _messageController,
                    validator: (value) => Validators.message(value),
                    minLines: 5,
                    maxLines: 8,
                    maxLength: 1000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Your message',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  BusyButton(
                    label: 'Send message',
                    busy: _isLoading,
                    onPressed: _sendEmail,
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
