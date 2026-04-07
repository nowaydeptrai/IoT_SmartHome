import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w900,
          color: Colors.black87,
        );
    final sectionTitleStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: Colors.black87,
        );
    final bodyStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.black54,
          height: 1.45,
        );

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F6),
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        centerTitle: true,
        title: const Text(
          'Terms of Service',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Last Updated: December 20, 2024', style: titleStyle),
                const SizedBox(height: 12),
                Text(
                  'These Terms of Service govern your use of Smartify. This is dummy text intended to resemble a real terms page for UI purposes.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('1. Acceptance of Terms', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'By accessing or using the app, you agree to these Terms. If you do not agree, do not use the app.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('2. Account Responsibilities', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'You are responsible for maintaining the confidentiality of your account and for all activities that occur under your account.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('3. Acceptable Use', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'You agree not to misuse the service, interfere with normal operation, attempt unauthorized access, or violate applicable laws.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('4. Smart Home Data', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'The app may display and process device and home data to provide functionality. You control what devices and homes you connect.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('5. Termination', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'We may suspend or terminate access to the service if you violate these Terms or if required for security or legal reasons.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('6. Disclaimers', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'The service is provided "as is" without warranties of any kind. We do not guarantee uninterrupted or error-free operation.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('7. Contact', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'For questions about these Terms, contact support through the in-app Help & Support section.',
                  style: bodyStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

