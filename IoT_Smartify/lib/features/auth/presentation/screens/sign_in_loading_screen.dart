import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/routes/route_names.dart';
import '../widgets/auth_loading_dialog.dart';

class SignInLoadingScreen extends StatefulWidget {
  const SignInLoadingScreen({super.key});

  @override
  State<SignInLoadingScreen> createState() => _SignInLoadingScreenState();
}

class _SignInLoadingScreenState extends State<SignInLoadingScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _timer = Timer(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil(
          RouteNames.mainShell,
          (route) => false,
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
      body: AuthLoadingDialog(text: 'Sign in...'),
    );
  }
}

