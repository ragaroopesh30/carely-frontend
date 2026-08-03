import 'package:flutter/material.dart';

import '../core/services/auth_service.dart';
import 'router.dart';
import 'theme.dart';

class CarelyApp extends StatelessWidget {
  const CarelyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carely',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      // "Calm Dusk" is Carely's signature look — always on, rather than left
      // to whatever the device's system brightness happens to be set to.
      themeMode: ThemeMode.dark,
      onGenerateRoute: AppRouter.generateRoute,
      // Returning users skip the onboarding pitch and land in their space.
      initialRoute: AuthService().isSignedIn ? '/home' : '/',
      builder: (context, child) {
        // Honour the user's font-size setting, but cap it so the layouts do
        // not break at the extreme end of the accessibility slider.
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.4,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
