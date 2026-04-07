import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/routes/route_names.dart';
import '../models/auth_demo_state.dart';
import '../widgets/auth_loading_dialog.dart';

class SignUpLoadingScreen extends StatefulWidget {
  const SignUpLoadingScreen({super.key});

  @override
  State<SignUpLoadingScreen> createState() => _SignUpLoadingScreenState();
}

class _SignUpLoadingScreenState extends State<SignUpLoadingScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _timer = Timer(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        final state = (ModalRoute.of(context)?.settings.arguments is AuthDemoState)
            ? (ModalRoute.of(context)!.settings.arguments as AuthDemoState)
            : const AuthDemoState();
        Navigator.of(context).pushReplacementNamed(
          RouteNames.signUpCountry,
          arguments: state,
        );
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: AuthLoadingDialog(text: 'Sign up...'),
    );
  }
}

