import 'package:flutter/material.dart';

import '../../../../app/routes/route_names.dart';
import '../widgets/auth_style.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  String _otp = '';

  void _addDigit(String d) {
    if (_otp.length >= 4) return;
    setState(() => _otp = '$_otp$d');
    if (_otp.length == 4) {
      Future<void>.delayed(const Duration(milliseconds: 120), () {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(RouteNames.resetPassword);
      });
    }
  }

  void _backspace() {
    if (_otp.isEmpty) return;
    setState(() => _otp = _otp.substring(0, _otp.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AuthStyle.primary(context);

    return Scaffold(
      backgroundColor: AuthStyle.pageBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                            'Enter OTP Code',
                            style: AuthStyle.title(context),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Please enter the 4-digit code we sent to your email.',
                            style: AuthStyle.subtitle(context),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 22),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 320),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: List.generate(4, (i) {
                                  final filled = i < _otp.length;
                                  final char = filled ? _otp[i] : '';
                                  return _OtpBox(
                                    value: char,
                                    active: i == _otp.length && _otp.length < 4,
                                  );
                                }),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Center(
                            child: Text(
                              'You can resend the code in 56 seconds',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AuthStyle.mutedText,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                foregroundColor: primary,
                                textStyle: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              child: const Text('Resend code'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _Keypad(
                  onDigit: _addDigit,
                  onBackspace: _backspace,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  final String value;
  final bool active;
  const _OtpBox({required this.value, required this.active});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AuthStyle.primary(context);
    return Container(
      width: 66,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AuthStyle.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: active ? primary.withValues(alpha: 0.65) : AuthStyle.subtleBorder,
          width: active ? 1.4 : 1,
        ),
      ),
      child: Text(
        value,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 2,
          color: AuthStyle.darkText,
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onBackspace;

  const _Keypad({required this.onDigit, required this.onBackspace});

  @override
  Widget build(BuildContext context) {
    final keys = const [
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '',
      '0',
      '⌫',
    ];

    return GridView.builder(
      padding: const EdgeInsets.only(top: 6),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemCount: keys.length,
      itemBuilder: (context, i) {
        final k = keys[i];
        if (k.isEmpty) return const SizedBox.shrink();
        final isBack = k == '⌫';
        return _KeyButton(
          label: k,
          onPressed: () => isBack ? onBackspace() : onDigit(k),
        );
      },
    );
  }
}

class _KeyButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _KeyButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBack = label == '⌫';
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AuthStyle.surface,
        foregroundColor: AuthStyle.darkText,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        side: BorderSide(color: AuthStyle.subtleBorder),
      ),
      child: isBack
          ? const Icon(Icons.backspace_outlined)
          : Text(
              label,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: AuthStyle.darkText,
              ),
            ),
    );
  }
}

