import 'package:flutter/material.dart';

import '../widgets/settings_card.dart';
import 'assistant_link_screen.dart';

class VoiceAssistantsScreen extends StatefulWidget {
  const VoiceAssistantsScreen({super.key});

  @override
  State<VoiceAssistantsScreen> createState() => _VoiceAssistantsScreenState();
}

class _VoiceAssistantsScreenState extends State<VoiceAssistantsScreen> {
  bool _googleLinked = false;

  @override
  Widget build(BuildContext context) {
    final assistants = <_AssistantCardData>[
      _AssistantCardData(
        name: 'Google Assistant',
        linked: _googleLinked,
        icon: Icons.assistant_outlined,
        onTap: () => _onGoogleTap(context),
      ),
      const _AssistantCardData(
        name: 'Amazon Alexa',
        linked: true,
        icon: Icons.waves_outlined,
      ),
      const _AssistantCardData(
        name: 'Microsoft Cortana',
        linked: true,
        icon: Icons.hearing_outlined,
      ),
      const _AssistantCardData(
        name: 'Samsung Bixby',
        linked: false,
        icon: Icons.graphic_eq_rounded,
      ),
      const _AssistantCardData(
        name: 'Naver Clova',
        linked: false,
        icon: Icons.voice_chat_outlined,
      ),
    ];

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
          'Voice Assistants',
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
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.05,
            ),
            itemCount: assistants.length,
            itemBuilder: (context, index) {
              return _AssistantCard(data: assistants[index]);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _onGoogleTap(BuildContext context) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const AssistantLinkScreen(),
      ),
    );
    if (result == true) {
      setState(() {
        _googleLinked = true;
      });
    }
  }
}

class _AssistantCardData {
  final String name;
  final bool linked;
  final IconData icon;
  final VoidCallback? onTap;

  const _AssistantCardData({
    required this.name,
    required this.linked,
    required this.icon,
    this.onTap,
  });
}

class _AssistantCard extends StatelessWidget {
  final _AssistantCardData data;

  const _AssistantCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final pillColor = data.linked ? const Color(0xFFE8F5E9) : const Color(0xFFF3F4F6);
    final pillText = data.linked ? 'Linked' : 'Unlinked';
    final pillTextColor = data.linked ? const Color(0xFF2E7D32) : Colors.black54;

    return InkWell(
      onTap: data.onTap,
      borderRadius: BorderRadius.circular(24),
      child: SettingsCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFE9EEF9),
                shape: BoxShape.circle,
              ),
              child: Icon(
                data.icon,
                color: const Color(0xFF246BFD),
              ),
            ),
            const Spacer(),
            Text(
              data.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: pillColor,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Text(
                pillText,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: pillTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

