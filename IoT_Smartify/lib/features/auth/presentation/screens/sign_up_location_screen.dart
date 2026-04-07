import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/routes/route_names.dart';
import '../models/auth_demo_state.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_progress_header.dart';
import '../widgets/auth_secondary_button.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_style.dart';

class SignUpLocationScreen extends StatefulWidget {
  const SignUpLocationScreen({super.key});

  @override
  State<SignUpLocationScreen> createState() => _SignUpLocationScreenState();
}

class _SignUpLocationScreenState extends State<SignUpLocationScreen> {
  late final TextEditingController _address;

  @override
  void initState() {
    super.initState();
    _address = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final incoming = (ModalRoute.of(context)?.settings.arguments is AuthDemoState)
        ? (ModalRoute.of(context)!.settings.arguments as AuthDemoState)
        : const AuthDemoState();
    _address.text = incoming.mockAddress;
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  void _goNext() {
    final incoming = (ModalRoute.of(context)?.settings.arguments is AuthDemoState)
        ? (ModalRoute.of(context)!.settings.arguments as AuthDemoState)
        : const AuthDemoState();
    final next = incoming.copyWith(mockAddress: _address.text);
    Navigator.of(context).pushReplacementNamed(RouteNames.signUpSuccess, arguments: next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AuthStyle.primary(context);

    return Scaffold(
      backgroundColor: AuthStyle.pageBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthProgressHeader(currentStep: 4, totalSteps: 4),
              const SizedBox(height: 18),
              RichText(
                text: TextSpan(
                  style: AuthStyle.title(context),
                  children: [
                    const TextSpan(text: 'Set Home '),
                    TextSpan(
                      text: 'Location',
                      style: AuthStyle.title(context).copyWith(color: primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose where your home is located to enable smart features.',
                style: AuthStyle.subtitle(context),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    color: AuthStyle.inputFill,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: FlutterMap(
                            options: const MapOptions(
                              initialCenter: LatLng(21.0285, 105.8542), // Default to Hanoi
                              initialZoom: 15.0,
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.smartify.app',
                              ),
                            ],
                          ),
                        ),
                        Center(
                          child: Icon(
                            Icons.location_on_rounded,
                            size: 46,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Address Details',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AuthStyle.mutedText,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              AuthTextField(
                controller: _address,
                label: 'Address',
                enabled: false,
                prefix: const Icon(Icons.location_on_outlined),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: AuthSecondaryButton(
                      label: 'Skip',
                      onPressed: _goNext,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AuthPrimaryButton(
                      label: 'Continue',
                      onPressed: _goNext,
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

