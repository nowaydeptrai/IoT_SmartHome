import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class HomeSelectorScreen extends StatefulWidget {
  const HomeSelectorScreen({super.key});

  @override
  State<HomeSelectorScreen> createState() => _HomeSelectorScreenState();
}

class _HomeSelectorScreenState extends State<HomeSelectorScreen> {
  int selectedIndex = 0;

  final List<String> homes = const [
    'My Home',
    'My Apartment',
    'My Office',
    "My Parents' House",
    'My Garden',
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 320,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...List.generate(homes.length, (index) {
                  final isSelected = selectedIndex == index;

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });

                      Future.delayed(const Duration(milliseconds: 120), () {
                        if (!mounted) return;
                        Navigator.pop(context, homes[index]);
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 22,
                            child: isSelected
                                ? const Icon(
                              Icons.check,
                              size: 18,
                              color: AppColors.primary,
                            )
                                : const SizedBox.shrink(),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              homes[index],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const Divider(height: 1),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.pop(context, 'Home Management');
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.settings_outlined,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Home Management',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}