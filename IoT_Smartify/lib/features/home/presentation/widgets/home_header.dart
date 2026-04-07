import 'package:flutter/material.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/routes/route_names.dart';

class HomeHeader extends StatelessWidget {
  final String title;

  const HomeHeader({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              title,
              style: AppTextStyles.heading2.copyWith(fontSize: 22),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 24),
          ],
        ),
        Row(
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
              icon: Image.asset(
                'assets/images/bobo.jpg',
                height: 34,
                width: 34,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) {
                  return const Icon(
                    Icons.smart_toy_rounded,
                    size: 30,
                  );
                },
              ),
              onPressed: () => Navigator.pushNamed(context, RouteNames.chat),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded),
              iconSize: 26,
              onPressed: () =>
                  Navigator.pushNamed(context, RouteNames.notifications),
            ),
          ],
        ),
      ],
    );
  }
}