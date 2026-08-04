import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_backdrop.dart';
import '../../../core/widgets/brand_mark.dart';
import 'login_provider.dart';
import 'widgets/login_form.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  Future<void> _login(
    BuildContext context,
    WidgetRef ref, {
    required String email,
    required String password,
  }) async {
    final response = await ref
        .read(loginControllerProvider.notifier)
        .login(email: email, password: password);

    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    if (response != null) {
      messenger.showSnackBar(
        SnackBar(content: Text('Welcome back, ${response.user.displayName}.')),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      return;
    }

    final error = ref.read(loginControllerProvider).error;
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
    if (raw.contains('401') || raw.contains('unauthorized')) {
      return 'That email and password did not match. Want to try again?';
    }
    if (raw.contains('timeout') || raw.contains('socket')) {
      return 'We could not reach Carely. Check your connection and try again.';
    }
    return 'Something went wrong signing you in. Please try again.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(
      loginControllerProvider.select((state) => state.isLoading),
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
                                  'Welcome back',
                                  style: context.texts.headlineLarge,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Pick up wherever you left off. Carely '
                                  'still remembers.',
                                  style: context.texts.bodyLarge,
                                ),
                                const SizedBox(height: AppSpacing.xxxl),
                                // AutofillGroup lets password managers fill
                                // both fields.
                                AutofillGroup(
                                  child: LoginForm(
                                    isLoading: isLoading,
                                    onSubmit:
                                        ({required email, required password}) =>
                                            _login(
                                              context,
                                              ref,
                                              email: email,
                                              password: password,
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
                                            '/register',
                                          ),
                                    child: const Text(
                                      'New here? Create an account',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Center(
                                  child: Text(
                                    'Your conversations stay yours.',
                                    style: context.texts.bodySmall,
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
