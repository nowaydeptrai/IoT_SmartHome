import 'package:flutter/material.dart';

import '../../../../app/routes/route_names.dart';
import '../models/auth_demo_state.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_secondary_button.dart';
import '../widgets/auth_style.dart';

class SignUpLocationPermissionScreen extends StatelessWidget {
  const SignUpLocationPermissionScreen({super.key});

  void _go(BuildContext context, {required bool enabled}) {
    final incoming = (ModalRoute.of(context)?.settings.arguments is AuthDemoState)
        ? (ModalRoute.of(context)!.settings.arguments as AuthDemoState)
        : const AuthDemoState();
    final next = incoming.copyWith(locationEnabled: enabled);
    Navigator.of(context).pushReplacementNamed(RouteNames.signUpLocation, arguments: next);
  }

  @override
  Widget build(BuildContext context) {
    final primary = AuthStyle.primary(context);
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.22),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Card(
              color: AuthStyle.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.location_on_rounded,
                          size: 38, color: primary),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Enable Location',
                      style: AuthStyle.title(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Allow location access to set your home location and enable location-based automations.',
                      style: AuthStyle.subtitle(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    AuthPrimaryButton(
                      label: 'Enable Location',
                      onPressed: () => _go(context, enabled: true),
                    ),
                    const SizedBox(height: 10),
                    AuthSecondaryButton(
                      label: 'Not Now',
                      onPressed: () => _go(context, enabled: false),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

