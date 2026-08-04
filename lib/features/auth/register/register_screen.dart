import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_backdrop.dart';
import '../../../core/widgets/brand_mark.dart';
import 'register_provider.dart';
import 'widgets/register_form.dart';

class RegisterScreen extends ConsumerWidget {
  const RegisterScreen({super.key});

  Future<void> _register(
    BuildContext context,
    WidgetRef ref, {
    required String email,
    required String password,
    String? displayName,
  }) async {
    final response = await ref
        .read(registerControllerProvider.notifier)
        .register(email: email, password: password, displayName: displayName);

    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    if (response != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Glad you are here, ${response.user.displayName}.'),
        ),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      return;
    }

    final error = ref.read(registerControllerProvider).error;
    messenger.showSnackBar(
      SnackBar(
        content: Text(_friendlyError(error)),
        backgroundColor: AppColors.danger,
      ),
    );
  }

  /// Raw `DioException.toString()` is not something to show a person who is
  /// already having a hard day.
  String _friendlyError(String? error) {
    final raw = error?.toLowerCase() ?? '';
    if (raw.contains('409')) {
      return 'That email already has an account. Want to sign in instead?';
    }
    if (raw.contains('422')) {
      return 'That password does not quite meet our requirements yet.';
    }
    if (raw.contains('timeout') || raw.contains('socket')) {
      return 'We could not reach Carely. Check your connection and try again.';
    }
    return 'Something went wrong creating your account. Please try again.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(
      registerControllerProvider.select((state) => state.isLoading),
    );
    final palette = context.palette;

    return Scaffold(
      body: AppBackdrop(
        child: SafeArea(
          child: PageWidth(
            maxWidth: 440,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Column(
                children: [
                  SizedBox(
                    height: kToolbarHeight,
                    child: Navigator.canPop(context)
                        ? Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              onPressed: isLoading
                                  ? null
                                  : () => Navigator.pop(context),
                              tooltip: 'Back',
                              icon: const Icon(Icons.arrow_back_rounded),
                              color: palette.heading,
                            ),
                          )
                        : null,
                  ),
                  // Centers the form in the remaining space on tall screens
                  // instead of pinning it to the top and leaving a void below.
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.lg,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Center(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const BrandMark(size: 56),
                                const SizedBox(height: AppSpacing.xxl),
                                Text(
                                  'Create your space',
                                  style: context.texts.headlineLarge,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'A few details, and Carely will start '
                                  'remembering.',
                                  style: context.texts.bodyLarge,
                                ),
                                const SizedBox(height: AppSpacing.xxxl),
                                // AutofillGroup lets password managers offer
                                // to save this.
                                AutofillGroup(
                                  child: RegisterForm(
                                    isLoading: isLoading,
                                    onSubmit:
                                        ({
                                          required email,
                                          required password,
                                          displayName,
                                        }) => _register(
                                          context,
                                          ref,
                                          email: email,
                                          password: password,
                                          displayName: displayName,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxl),
                                Center(
                                  child: TextButton(
                                    onPressed: isLoading
                                        ? null
                                        : () => Navigator.pushReplacementNamed(
                                            context,
                                            '/login',
                                          ),
                                    child: const Text(
                                      'Already have an account? Sign in',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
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
