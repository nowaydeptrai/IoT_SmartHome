import 'package:flutter/material.dart';

Future<bool> showLogoutSheet(BuildContext context) async {
  const dangerRed = Color(0xFFE53935);
  const brandBlue = Color(0xFF246BFD);
  const cancelBg = Color(0xFFEFF4FF);

  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: false,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Logout',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: dangerRed,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              'Are you sure you want to log out?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: ButtonStyle(
                        foregroundColor: WidgetStateProperty.resolveWith<Color?>(
                          (states) => brandBlue,
                        ),
                        backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                          (states) => states.contains(WidgetState.pressed)
                              ? cancelBg.withOpacity(0.72)
                              : cancelBg,
                        ),
                        side: WidgetStateProperty.resolveWith<BorderSide?>(
                          (states) => BorderSide(
                            color: states.contains(WidgetState.pressed)
                                ? brandBlue.withOpacity(0.18)
                                : brandBlue.withOpacity(0.14),
                            width: 1,
                          ),
                        ),
                        shape: WidgetStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        overlayColor: WidgetStateProperty.resolveWith<Color?>(
                          (states) => states.contains(WidgetState.pressed)
                              ? brandBlue.withOpacity(0.08)
                              : null,
                        ),
                        textStyle: WidgetStateProperty.all(
                          Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brandBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        overlayColor: Colors.white.withOpacity(0.14),
                        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Yes, Logout',
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  return result ?? false;
}

class LogoutSheet extends StatelessWidget {
  const LogoutSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

