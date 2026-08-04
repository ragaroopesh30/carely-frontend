import 'package:flutter/material.dart';

import 'package:carely/features/auth/login/login_screen.dart';
import 'package:carely/features/auth/onboarding/onboarding_screen.dart';
import 'package:carely/features/auth/register/register_screen.dart';
import 'package:carely/features/checkin/checkin_screen.dart';
import 'package:carely/features/chat/chat_screen.dart';
import 'package:carely/features/home/home_screen.dart';
import 'package:carely/features/insights/insights_screen.dart';
import 'package:carely/features/journal/journal_screen.dart';
import 'package:carely/features/mood/mood_screen.dart';
import 'package:carely/features/relationships/relationship_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());

      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case '/register':
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case '/home':
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case '/chat':
        return MaterialPageRoute(builder: (_) => const ChatScreen());

      case '/mood':
        return MaterialPageRoute(builder: (_) => const MoodScreen());

      case '/check-in':
        return MaterialPageRoute(builder: (_) => const CheckInScreen());

      case '/journal':
        return MaterialPageRoute(builder: (_) => const JournalScreen());

      case '/insights':
        return MaterialPageRoute(builder: (_) => const InsightsScreen());

      case '/relationships':
        return MaterialPageRoute(builder: (_) => const RelationshipScreen());

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text("Page Not Found"))),
        );
    }
  }
}
