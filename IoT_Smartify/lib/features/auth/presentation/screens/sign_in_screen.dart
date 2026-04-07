import 'package:flutter/material.dart';

import '../../data/auth_api_service.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../core/state/session_manager.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_social_button.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_style.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController(text: 'tandung29022004@gmail.com');
  final _password = TextEditingController(text: '123456789');
  bool _remember = true;
  bool _hidePassword = true;

  @override
  void initState() {
    super.initState();
    _email.addListener(_rebuild);
    _password.addListener(_rebuild);
  }

  void _rebuild() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _email.removeListener(_rebuild);
    _password.removeListener(_rebuild);
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final pass = _password.text;
    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password.')),
      );
      return;
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    
    final res = await AuthApiService.login(email, pass);
    
    if (mounted) Navigator.of(context).pop();
    
    if (res['success']) {
      SessionManager.currentUserId = res['data']['id'];
      Navigator.of(context).pushNamed(RouteNames.signInLoading);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'])),
        );
      }
    }
  }

  void _social() {
    Navigator.of(context).pushNamed(RouteNames.signInLoading);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AuthStyle.pageBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                    splashRadius: 22,
                  ),
                  const Spacer(),
                ],
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 6),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome Back!',
                            style: AuthStyle.title(context),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your Smart Home, Your Rules.',
                            style: AuthStyle.subtitle(context),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 18),
                          AuthTextField(
                            controller: _email,
                            label: 'Email',
                            keyboardType: TextInputType.emailAddress,
                            prefix: const Icon(Icons.mail_outline_rounded),
                          ),
                          const SizedBox(height: 12),
                          AuthTextField(
                            controller: _password,
                            label: 'Password',
                            obscureText: _hidePassword,
                            prefix: const Icon(Icons.lock_outline_rounded),
                            suffix: IconButton(
                              onPressed: () => setState(() => _hidePassword = !_hidePassword),
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Checkbox(
                                value: _remember,
                                onChanged: (v) => setState(() => _remember = v ?? false),
                                activeColor: AuthStyle.primary(context),
                              ),
                              Expanded(
                                child: Text(
                                  'Remember me',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AuthStyle.darkText.withValues(alpha: 0.82),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pushNamed(RouteNames.forgotPassword),
                                child: const Text('Forgot Password?'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(child: Divider(color: AuthStyle.subtleBorder)),
                              const SizedBox(width: 12),
                              Text(
                                'or',
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(color: AuthStyle.mutedText),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Divider(color: AuthStyle.subtleBorder)),
                            ],
                          ),
                          const SizedBox(height: 14),
                          AuthSocialButton(
                            label: 'Continue with Google',
                            assetPath: 'assets/images/social/google.png',
                            onPressed: _social,
                          ),
                          const SizedBox(height: 12),
                          AuthSocialButton(
                            label: 'Continue with Apple',
                            assetPath: 'assets/images/social/apple.png',
                            onPressed: _social,
                          ),
                          const SizedBox(height: 12),
                          AuthSocialButton(
                            label: 'Continue with Facebook',
                            assetPath: 'assets/images/social/facebook.jpg',
                            onPressed: _social,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AuthPrimaryButton(
                label: 'Sign in',
                onPressed: (_email.text.trim().isNotEmpty && _password.text.isNotEmpty)
                    ? _submit
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

