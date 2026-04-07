
import 'package:flutter/material.dart';
import 'splash_screen.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Keep the legacy `/auth` route stable, but start the new demo flow.
    return const SplashScreen();
  }
}
