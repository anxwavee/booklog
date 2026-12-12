import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/app/routes.dart';
import '../../../core/widgets/api_error_message.dart';
import '../../../core/widgets/progress_button.dart';
import '../state/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final error = auth.error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._header(context),
                    ..._fields(),
                    if (error != null) _errorText(context, error),
                    const SizedBox(height: 20),
                    ProgressButton(
                      label: 'Sign in',
                      isBusy: auth.isSubmitting,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _header(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return [
      Text('BookLog', style: text.headlineMedium),
      const Text('Your reading diary.'),
      const SizedBox(height: 8),
      Text('Demo account: emilys / emilyspass', style: text.bodySmall),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _fields() {
    return [
      TextFormField(
        controller: _username,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.username],
        validator: (value) =>
            (value?.trim().isEmpty ?? true) ? 'Enter your username' : null,
        decoration: const InputDecoration(
          labelText: 'Username',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _password,
        obscureText: true,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _submit(),
        validator: (value) =>
            (value?.isEmpty ?? true) ? 'Enter your password' : null,
        decoration: const InputDecoration(
          labelText: 'Password',
          border: OutlineInputBorder(),
        ),
      ),
    ];
  }

  Widget _errorText(BuildContext context, ApiException error) {
    final message = error is ClientErrorException && error.statusCode == 400
        ? 'Wrong username or password.'
        : apiErrorMessage(error);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }

  Future<void> _submit() async {
    final auth = context.read<AuthController>();
    if (auth.isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final signedIn = await auth.signIn(_username.text.trim(), _password.text);
    if (!signedIn || !mounted) return;
    unawaited(Navigator.of(context).pushReplacementNamed(Routes.home));
  }
}
