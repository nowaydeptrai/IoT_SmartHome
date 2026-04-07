import 'package:flutter/material.dart';

import '../../../../app/routes/route_names.dart';
import '../models/auth_demo_state.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_progress_header.dart';
import '../widgets/auth_secondary_button.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_style.dart';

class SignUpHomeNameScreen extends StatefulWidget {
  const SignUpHomeNameScreen({super.key});

  @override
  State<SignUpHomeNameScreen> createState() => _SignUpHomeNameScreenState();
}

class _SignUpHomeNameScreenState extends State<SignUpHomeNameScreen> {
  TextEditingController? _homeName;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final incoming = (ModalRoute.of(context)?.settings.arguments is AuthDemoState)
        ? (ModalRoute.of(context)!.settings.arguments as AuthDemoState)
        : const AuthDemoState();
    _homeName = TextEditingController(text: incoming.homeName);
  }

  @override
  void dispose() {
    _homeName?.dispose();
    super.dispose();
  }

  void _goNext({required bool skipped}) {
    final incoming = (ModalRoute.of(context)?.settings.arguments is AuthDemoState)
        ? (ModalRoute.of(context)!.settings.arguments as AuthDemoState)
        : const AuthDemoState();
    final next = skipped
        ? incoming
        : incoming.copyWith(
            homeName: (_homeName?.text.trim().isEmpty ?? true)
                ? 'My Home'
                : _homeName!.text.trim(),
          );
    Navigator.of(context).pushReplacementNamed(RouteNames.signUpRooms, arguments: next);
  }

  @override
  Widget build(BuildContext context) {
    final primary = AuthStyle.primary(context);
    final controller = _homeName;

    return Scaffold(
      backgroundColor: AuthStyle.pageBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthProgressHeader(currentStep: 2, totalSteps: 4),
              const SizedBox(height: 18),
              RichText(
                text: TextSpan(
                  style: AuthStyle.title(context),
                  children: [
                    const TextSpan(text: 'Add '),
                    TextSpan(
                      text: 'Home',
                      style: AuthStyle.title(context).copyWith(color: primary),
                    ),
                    const TextSpan(text: ' Name'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Give your home a name so it’s easy to recognize.',
                style: AuthStyle.subtitle(context),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              if (controller == null)
                const Center(child: CircularProgressIndicator())
              else
                AuthTextField(
                  controller: controller,
                  label: 'Home Name',
                  prefix: const Icon(Icons.home_outlined),
                ),
              const Spacer(),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: AuthSecondaryButton(
                      label: 'Skip',
                      onPressed: () => _goNext(skipped: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AuthPrimaryButton(
                      label: 'Continue',
                      onPressed: () => _goNext(skipped: false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

