import 'package:flutter/material.dart';

import '../../../../app/routes/route_names.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_style.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _newPass = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide1 = true;
  bool _hide2 = true;

  @override
  void dispose() {
    _newPass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    if (_newPass.text.isEmpty || _confirm.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill both password fields.')),
      );
      return;
    }
    if (_newPass.text != _confirm.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match.')),
      );
      return;
    }
    Navigator.of(context).pushReplacementNamed(RouteNames.resetPasswordSuccess);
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
                            'Secure Your Account',
                            style: AuthStyle.title(context),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Create a new password to keep your account safe.',
                            style: AuthStyle.subtitle(context),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'New Password',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AuthStyle.mutedText,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          AuthTextField(
                            controller: _newPass,
                            label: 'Password',
                            obscureText: _hide1,
                            prefix: const Icon(Icons.lock_outline_rounded),
                            suffix: IconButton(
                              onPressed: () => setState(() => _hide1 = !_hide1),
                              icon: Icon(
                                _hide1
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Confirm New Password',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AuthStyle.mutedText,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          AuthTextField(
                            controller: _confirm,
                            label: 'Password',
                            obscureText: _hide2,
                            prefix: const Icon(Icons.lock_outline_rounded),
                            suffix: IconButton(
                              onPressed: () => setState(() => _hide2 = !_hide2),
                              icon: Icon(
                                _hide2
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AuthPrimaryButton(
                label: 'Save New Password',
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

