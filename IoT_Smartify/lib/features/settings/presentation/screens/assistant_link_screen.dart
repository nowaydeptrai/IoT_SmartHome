import 'package:flutter/material.dart';

import '../widgets/primary_button.dart';
import '../widgets/settings_card.dart';
import 'assistant_link_success_screen.dart';

class AssistantLinkScreen extends StatefulWidget {
  const AssistantLinkScreen({super.key});

  @override
  State<AssistantLinkScreen> createState() => _AssistantLinkScreenState();
}

class _AssistantLinkScreenState extends State<AssistantLinkScreen> {
  Future<void> _onLinkTap() async {
    _showLinkingDialog(context);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    // Dismiss the blocking dialog before continuing.
    Navigator.of(context, rootNavigator: true).pop();

    if (!mounted) return;
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const AssistantLinkSuccessScreen(),
      ),
    );
    if (!mounted) return;
    if (ok == true) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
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
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    SettingsCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Container(
                            height: 220,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9EEF9),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Center(
                              child: Stack(
                                alignment: Alignment.center,
                                children: const [
                                  _Dot(color: Color(0xFF246BFD), dx: -44, dy: -18, r: 10),
                                  _Dot(color: Color(0xFF34A853), dx: 34, dy: -10, r: 9),
                                  _Dot(color: Color(0xFFFBBC05), dx: -10, dy: 26, r: 8),
                                  _Dot(color: Color(0xFFEA4335), dx: 18, dy: 30, r: 7),
                                  Icon(
                                    Icons.assistant_rounded,
                                    size: 70,
                                    color: Color(0xFF246BFD),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Google Assistant',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black87,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Link your Smartify account to Google Assistant to control your smart home with voice commands.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.black54,
                                  height: 1.35,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                text: 'Link to Google Assistant',
                onTap: _onLinkTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showLinkingDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Row(
            children: [
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Linking your Smartify account to Google Assistant...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Dot extends StatelessWidget {
  final Color color;
  final double dx;
  final double dy;
  final double r;

  const _Dot({
    required this.color,
    required this.dx,
    required this.dy,
    required this.r,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(dx, dy),
      child: Container(
        width: r * 2,
        height: r * 2,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

