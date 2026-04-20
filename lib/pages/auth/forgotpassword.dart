import 'package:flutter/material.dart';

import 'package:digimag/utils/services/auth_service.dart';
import 'package:digimag/utils/validators.dart';
import 'package:digimag/widgets/auth_widgets.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  bool _isBusy = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isBusy = true);
    try {
      await _authService.sendPasswordReset(_emailController.text);
      if (mounted) {
        _showAlertDialog(
            'If an account exists for ${_emailController.text.trim()}, '
            'a reset link is on its way. Check your inbox and spam folder.');
      }
    } on AuthFailure catch (e) {
      if (mounted) _showAlertDialog(e.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Check your email'),
        content: Text(
          message,
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      kicker: 'Account help',
      title: 'Reset your password',
      subtitle: 'Enter the email you signed up with and we\'ll send you a '
          'link to choose a new password.',
      children: [
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _emailController,
            validator: Validators.email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _sendReset(),
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
          ),
        ),
        const SizedBox(height: 24),
        BusyButton(
          label: 'Send reset link',
          busy: _isBusy,
          onPressed: _sendReset,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => Navigator.maybePop(context),
          child: const Text('Back to sign in'),
        ),
      ],
    );
  }
}
