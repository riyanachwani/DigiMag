import 'package:flutter/material.dart';

import 'package:digimag/utils/routes/routes.dart';
import 'package:digimag/utils/services/auth_service.dart';
import 'package:digimag/utils/validators.dart';
import 'package:digimag/widgets/auth_widgets.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final AuthService _authService = AuthService();
  bool _isBusy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _showAlertDialog(String message) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text("Couldn't create your account"),
              content: Text(message, style: const TextStyle(fontSize: 16)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("OK"))
              ],
            ));
  }

  Future<void> _run(Future<bool> Function() action) async {
    if (_isBusy) return;
    FocusScope.of(context).unfocus();
    setState(() => _isBusy = true);
    try {
      final ok = await action();
      if (ok && mounted) {
        Navigator.pushNamedAndRemoveUntil(
            context, MyRoutes.dashboardRoute, (route) => false);
      }
    } on AuthFailure catch (e) {
      if (mounted) _showAlertDialog(e.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void moveToDashboard(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    _run(() async {
      await _authService.register(_nameController.text, _emailController.text,
          _passwordController.text);
      return true;
    });
  }

  void googleRegister() {
    _run(() async => await _authService.signInWithGoogle() != null);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      kicker: 'Join DigiMag',
      title: 'Create your account',
      subtitle: 'Free, and it keeps your sections and saved stories in sync.',
      children: [
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  validator: Validators.name,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  textInputAction: TextInputAction.next,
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
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                PasswordField(
                  controller: _passwordController,
                  validator: Validators.newPassword,
                  isNewPassword: true,
                  helperText: 'At least 8 characters, with letters and numbers',
                  onSubmitted: (_) => moveToDashboard(context),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        BusyButton(
          label: 'Create account',
          busy: _isBusy,
          onPressed: () => moveToDashboard(context),
        ),
        const OrDivider(),
        GoogleButton(onPressed: googleRegister, enabled: !_isBusy),
        SwitchLine(
          text: 'Already a reader?',
          action: 'Sign in',
          onPressed: () =>
              Navigator.pushReplacementNamed(context, MyRoutes.signinRoute),
        ),
      ],
    );
  }
}
