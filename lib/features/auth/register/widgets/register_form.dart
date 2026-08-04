import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/widgets/gradient_button.dart';

/// Name + email + password fields with validation and keyboard-driven submit.
///
/// Purely presentational: it validates shape, not whether the email is
/// already taken, and hands the trimmed values back to the caller.
class RegisterForm extends StatefulWidget {
  const RegisterForm({
    super.key,
    required this.isLoading,
    required this.onSubmit,
  });

  final bool isLoading;
  final void Function({
    required String email,
    required String password,
    String? displayName,
  })
  onSubmit;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.isLoading) return;
    // Surface validation errors inline rather than waiting on a round trip.
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    widget.onSubmit(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      displayName: _nameController.text.trim(),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'We need an email to create your account.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'That does not look like an email address.';
    }
    return null;
  }

  // Mirrors the backend's password policy so a mismatch is caught before the
  // round trip: 12+ characters, one lowercase, one uppercase, one digit.
  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Please choose a password.';
    if (password.length < 12) {
      return 'Use at least 12 characters.';
    }
    if (!password.contains(RegExp(r'[a-z]'))) {
      return 'Add a lowercase letter.';
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Add an uppercase letter.';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Add a number.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            enabled: !widget.isLoading,
            onFieldSubmitted: (_) => _emailFocus.requestFocus(),
            decoration: InputDecoration(
              labelText: 'Name (optional)',
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                size: 20,
                color: palette.accent,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _emailController,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            enabled: !widget.isLoading,
            validator: _validateEmail,
            onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            decoration: InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(
                Icons.alternate_email_rounded,
                size: 20,
                color: palette.accent,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _passwordController,
            focusNode: _passwordFocus,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            enabled: !widget.isLoading,
            validator: _validatePassword,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Password',
              helperText: '12+ characters, with upper, lower, and a number.',
              helperMaxLines: 2,
              prefixIcon: Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: palette.accent,
              ),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: palette.muted,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          GradientButton(
            onPressed: widget.isLoading ? null : _submit,
            child: widget.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Create account'),
          ),
        ],
      ),
    );
  }
}
