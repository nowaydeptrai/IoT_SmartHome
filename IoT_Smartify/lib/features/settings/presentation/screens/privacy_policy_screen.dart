import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          'Privacy Policy',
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
                Text('Last Updated: December 19, 2024', style: titleStyle),
                const SizedBox(height: 12),
                Text(
                  'This Privacy Policy describes how Smartify collects, uses, and shares information when you use our app and services. This is a dummy policy for UI purposes.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('1. Information We Collect', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  '- Account information (such as name, email)\n'
                  '- Home and device data you choose to add\n'
                  '- Usage data (such as feature interactions)\n'
                  '- Diagnostics data (such as crash reports)',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('2. How We Use Information', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'We use information to provide and improve the service, personalize your experience, maintain security, and communicate with you about updates or support.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('3. Sharing and Disclosure', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'We may share information with service providers that help us operate the app. We may also disclose information if required by law, or to protect our users and the integrity of the service.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('4. Data Retention', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'We retain information for as long as needed to provide the service and comply with legal obligations. You can request deletion of certain data through support.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('5. Security', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'We use reasonable administrative and technical safeguards designed to protect your information. No method of transmission or storage is 100% secure.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('6. Your Choices', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'You can update your profile details, manage home members, and control certain permissions through your device settings. Some features may not work if required permissions are disabled.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 16),
                Text('7. Contact Us', style: sectionTitleStyle),
                const SizedBox(height: 8),
                Text(
                  'If you have questions about this Privacy Policy, please contact support through the in-app Help & Support section.',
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

