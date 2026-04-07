import 'package:flutter/material.dart';

import '../widgets/primary_button.dart';
import '../widgets/settings_card.dart';

class JoinHomeCodeScreen extends StatefulWidget {
  const JoinHomeCodeScreen({super.key});

  @override
  State<JoinHomeCodeScreen> createState() => _JoinHomeCodeScreenState();
}

class _JoinHomeCodeScreenState extends State<JoinHomeCodeScreen> {
  final TextEditingController _codeController = TextEditingController(text: 'G2V5BOX9');

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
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
        centerTitle: true,
        title: const Text(
          'Join a Home',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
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
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                      child: Column(
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE9EEF9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.home_rounded,
                              color: Color(0xFF246BFD),
                              size: 38,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Enter the Invitation Code',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black87,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ask your home owner for the invitation code to join.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.black54,
                                  height: 1.35,
                                ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _codeController,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFFF3F4F6),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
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
                text: 'Join',
                onTap: () => _onJoinTap(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showJoiningDialog(BuildContext context) {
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
                  'Joining the Home...',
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

extension on _JoinHomeCodeScreenState {
  Future<void> _onJoinTap(BuildContext context) async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;

    _showJoiningDialog(context);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    // Close the blocking dialog first (it's on the root navigator).
    Navigator.of(context, rootNavigator: true).pop();

    if (!mounted) return;
    Navigator.pop<Map<String, dynamic>>(context, <String, dynamic>{
      'name': "William's House",
    });
  }
}

