import 'package:flutter/material.dart';

import 'package:digimag/utils/routes/routes.dart';
import 'package:digimag/utils/services/auth_service.dart';
import 'package:digimag/utils/validators.dart';
import 'package:digimag/widgets/auth_widgets.dart';

class SigninPage extends StatefulWidget {
  const SigninPage({super.key});

  @override
  State<SigninPage> createState() => _SigninPageState();
}

class _SigninPageState extends State<SigninPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final AuthService _authService = AuthService();
  bool _isBusy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showAlertDialog(String message) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text("Couldn't sign in"),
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
      await _authService.signIn(
          _emailController.text, _passwordController.text);
      return true;
    });
  }

  void googleSignIn() {
    _run(() async => await _authService.signInWithGoogle() != null);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      kicker: 'Welcome back',
      title: 'Sign in',
      subtitle:
          'Pick up your front page and saved stories where you left them.',
      children: [
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                  validator: Validators.requiredPassword,
                  onSubmitted: (_) => moveToDashboard(context),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () =>
                Navigator.pushNamed(context, MyRoutes.forgotpasswordRoute),
            child: const Text('Forgot password?'),
          ),
        ),
        const SizedBox(height: 8),
        BusyButton(
          label: 'Sign in',
          busy: _isBusy,
          onPressed: () => moveToDashboard(context),
        ),
        const OrDivider(),
        GoogleButton(onPressed: googleSignIn, enabled: !_isBusy),
        SwitchLine(
          text: 'New to DigiMag?',
          action: 'Create an account',
          onPressed: () =>
              Navigator.pushReplacementNamed(context, MyRoutes.registerRoute),
        ),
      ],
    );
  }
}
