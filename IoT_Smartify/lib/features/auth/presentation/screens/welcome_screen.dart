import 'package:flutter/material.dart';

import '../../../../app/routes/route_names.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_secondary_button.dart';
import '../widgets/auth_social_button.dart';
import '../widgets/auth_style.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _mockSocialSignIn(BuildContext context) async {
    await Navigator.of(context).pushNamed(RouteNames.signInLoading);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AuthStyle.pageBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 18),
                          // Clip to reduce any boxed background in the logo.
                          ClipOval(
                            child: Image.asset(
                              'assets/images/logo/smartify_logo.png',
                              width: 110,
                              height: 110,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (context, error, stackTrace) => Icon(
                                Icons.bolt,
                                color: theme.colorScheme.primary,
                                size: 80,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            "Let’s Get Started!",
                            style: AuthStyle.title(context),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Let’s dive in into your account",
                            style: AuthStyle.subtitle(context),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 22),
                          AuthSocialButton(
                            label: 'Continue with Google',
                            assetPath: 'assets/images/social/google.png',
                            onPressed: () => _mockSocialSignIn(context),
                          ),
                          const SizedBox(height: 12),
                          AuthSocialButton(
                            label: 'Continue with Apple',
                            assetPath: 'assets/images/social/apple.png',
                            onPressed: () => _mockSocialSignIn(context),
                          ),
                          const SizedBox(height: 12),
                          AuthSocialButton(
                            label: 'Continue with Facebook',
                            assetPath: 'assets/images/social/facebook.jpg',
                            onPressed: () => _mockSocialSignIn(context),
                          ),
                          const SizedBox(height: 12),
                          AuthSocialButton(
                            label: 'Continue with Twitter',
                            assetPath: 'assets/images/social/twitter.png',
                            onPressed: () => _mockSocialSignIn(context),
                          ),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                  AuthPrimaryButton(
                    label: 'Sign up',
                    onPressed: () => Navigator.of(context).pushNamed(RouteNames.signUp),
                  ),
                  const SizedBox(height: 12),
                  AuthSecondaryButton(
                    label: 'Sign in',
                    onPressed: () => Navigator.of(context).pushNamed(RouteNames.signIn),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    children: [
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          foregroundColor: AuthStyle.mutedText,
                          textStyle: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Privacy Policy'),
                      ),
                      Text('•',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: AuthStyle.mutedText)),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          foregroundColor: AuthStyle.mutedText,
                          textStyle: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Terms of Service'),
                      ),
                    ],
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

