import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/authentication_service.dart';

class AuthDialog extends StatefulWidget {
  const AuthDialog({
    super.key,
    required this.isRegistration,
    required this.authenticationRepository,
  });

  final bool isRegistration;
  final AuthenticationRepository authenticationRepository;

  @override
  State<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<AuthDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim().toLowerCase();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final user = widget.isRegistration
          ? await widget.authenticationRepository.register(
              name: _nameController.text.trim(),
              email: email,
              password: _passwordController.text,
            )
          : await widget.authenticationRepository.signIn(
              email: email,
              password: _passwordController.text,
            );
      if (mounted) Navigator.of(context).pop(user);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = switch (error.code) {
          'email-already-in-use' =>
            'An account with this email already exists.',
          'invalid-email' => 'Enter a valid email address.',
          'weak-password' =>
            'Use a stronger password with at least 6 characters.',
          'user-not-found' ||
          'wrong-password' ||
          'invalid-credential' => 'Email or password is incorrect.',
          'too-many-requests' => 'Too many attempts. Please try again later.',
          'network-request-failed' =>
            'Check your internet connection and try again.',
          _ => error.message ?? 'Could not complete sign-in. Please try again.',
        };
      });
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.code == 'permission-denied'
            ? 'Your profile could not be saved. Check the Firestore security rules.'
            : 'Could not save your profile. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isRegistration
        ? 'Create your account'
        : 'Welcome back';
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isRegistration) ...[
                TextFormField(
                  key: const Key('auth-name'),
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your name.'
                      : null,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                key: const Key('auth-email'),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty) return 'Enter your email.';
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                    return 'Enter a valid email address.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('auth-password'),
                controller: _passwordController,
                obscureText: true,
                autofillHints: widget.isRegistration
                    ? const [AutofillHints.newPassword]
                    : const [AutofillHints.password],
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (value) {
                  final password = value ?? '';
                  if (password.isEmpty) return 'Enter your password.';
                  if (widget.isRegistration && password.length < 6) {
                    return 'Use at least 6 characters.';
                  }
                  return null;
                },
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.isRegistration ? 'Register' : 'Login'),
        ),
      ],
    );
  }
}
