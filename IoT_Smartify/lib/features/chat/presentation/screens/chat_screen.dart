import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../devices/data/device_api_service.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/demo_session.dart';
import '../../../../core/state/device_state.dart';

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final String time;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.time,
  });
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  final List<ChatMessage> _messages = [
    const ChatMessage(
      id: 'm1',
      text: 'Hi Bobo! 🤖',
      isUser: true,
      time: '09:41',
    ),
    const ChatMessage(
      id: 'm2',
      text: 'Hello there! 👋 How can I assist you today?',
      isUser: false,
      time: '09:41',
    ),
  ];

  String _currentTime() {
    return '09:41';
  }

  Future<String> _generateReply(String input) async {
    final text = input.toLowerCase();

    // Lamp Control Logic
    final bool isOnRequest = text.contains('bật') || text.contains('on') || text.contains('mở');
    final bool isOffRequest = text.contains('tắt') || text.contains('off') || text.contains('đóng');
    final bool mentionsLamp = text.contains('đèn') || text.contains('lamp') || text.contains('light') || text.contains('led');

    if (mentionsLamp && (isOnRequest || isOffRequest)) {
      final bool targetState = isOnRequest;
      
      // Smart discovery: Fetch all registered devices from Server
      final List<DeviceModel> devices = await DeviceApiService.getMyDevices();
      
      DeviceModel? lampDevice;
      
      // Try to find by type or name
      try {
        lampDevice = devices.firstWhere(
          (d) => d.controlType.toLowerCase().contains('lamp') || 
                 d.controlType.toLowerCase().contains('led') || 
                 d.controlType.toLowerCase().contains('light') ||
                 d.name.toLowerCase().contains('đèn') ||
                 d.name.toLowerCase().contains('lamp')
        );
      } catch (e) {
        // Fallback to active device if search fails
        lampDevice = DemoSession.currentDevice;
      }

      if (lampDevice != null) {
        final success = await DeviceApiService.toggleDevice(lampDevice.id, targetState);
        if (success) {
          DeviceState().toggleDevice(lampDevice.id, targetState);
          return targetState 
            ? 'Vâng ạ! Đã bật đèn ${lampDevice.name} cho bạn rồi nhé 💡' 
            : 'Đã xong! Tôi đã tắt đèn ${lampDevice.name} giúp bạn 😴';
        } else {
          return 'Rất tiếc, tôi không thể kết nối tới ${lampDevice.name} lúc này. Bạn hãy kiểm tra lại kết nối nhé!';
        }
      } else {
        return 'Tôi chưa thấy thiết bị đèn nào trong tài khoản của bạn. Bạn hãy quét mã QR để thêm thiết bị trước nhé!';
      }
    }

    if (text.contains('automation')) {
      return 'Awesome! 🎉 With automation, you can set lights to turn on at sunset, switch devices off at bedtime, or start the AC automatically when the room gets hot.';
    }

    if (text.contains('energy')) {
      return 'You can monitor energy usage by device, compare room consumption, and get simple suggestions to reduce power waste.';
    }

    if (text.contains('device')) {
      return 'You can connect lights, cameras, speakers, routers, air conditioners, and control them all from one dashboard.';
    }

    if (text.contains('setup')) {
      return 'Great start ✨ After setup, you can connect devices, create scenes, automate routines, monitor notifications, and chat with me for guidance.';
    }

    return 'Got it 👌 Smartify can help you manage devices, automations, scenes, and notifications. What would you like to explore next?';
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(
        ChatMessage(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: text,
          isUser: true,
          time: _currentTime(),
        ),
      );
    });

    _controller.clear();

    Future.delayed(const Duration(milliseconds: 500), () async {
      if (!mounted) return;
      
      final reply = await _generateReply(text);

      if (mounted) {
        setState(() {
          _messages.add(
            ChatMessage(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              text: reply,
              isUser: false,
              time: _currentTime(),
            ),
          );
        });
      }
    });
  }

  Widget _boboAvatar({double size = 72}) {
    return Image.asset(
      'assets/images/bobo.jpg',
      height: size,
      width: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) {
        return Icon(
          Icons.smart_toy_rounded,
          size: size,
          color: AppColors.primary,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Chat with Bobo',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + 1,
              itemBuilder: (context, index) {
                if (index == 1) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _boboAvatar(size: 72),
                    ),
                  );
                }

                final adjustedIndex = index > 1 ? index - 1 : index;
                final message = _messages[adjustedIndex];
                return _messageBubble(message);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Ask me anything ...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageBubble(ChatMessage message) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        constraints: const BoxConstraints(maxWidth: 270),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Align(
              alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
              child: Text(
                message.text,
                style: TextStyle(
                  color: isUser ? Colors.white : AppColors.textPrimary,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message.time,
              style: TextStyle(
                color: isUser ? Colors.white70 : AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}