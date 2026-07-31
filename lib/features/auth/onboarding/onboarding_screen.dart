import 'package:flutter/material.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(),

              const Icon(
                Icons.favorite_rounded,
                size: 90,
                color: Color(0xFF6C9E82),
              ),

              const SizedBox(height: 24),

              const Text(
                "Welcome to Carely",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                "Your AI companion that remembers you, understands you, and grows with you.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {},
                  child: const Text(
                    "Get Started",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextButton(
                onPressed: () {Navigator.pushNamed(context, '/login');},
                child: const Text("I already have an account"),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}