import 'package:flutter/material.dart';

class ReportDeviceSummary {
  final String name;
  final String kwh;
  final String cost;
  final String countText;
  final String imagePath;

  const ReportDeviceSummary({
    required this.name,
    required this.kwh,
    required this.cost,
    required this.countText,
    required this.imagePath,
  });
}

class ReportDeviceDetailItem {
  final String name;
  final String room;
  final String kwh;
  final String cost;
  final String imagePath;

  const ReportDeviceDetailItem({
    required this.name,
    required this.room,
    required this.kwh,
    required this.cost,
    required this.imagePath,
  });
}

class ReportDeviceCard extends StatelessWidget {
  final ReportDeviceSummary item;
  final VoidCallback onTap;

  const ReportDeviceCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const dividerColor = Color(0xFFEAEAEA);
    const titleColor = Color(0xFF232323);
    const subColor = Color(0xFF8E8E93);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    child: Image.asset(
                      item.imagePath,
                      width: 28,
                      height: 28,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                      const SizedBox(width: 28, height: 28),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              item.kwh,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 1),
                              child: Text(
                                'kWh',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: subColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.cost,
                          style: const TextStyle(
                            fontSize: 12,
                            color: subColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(color: dividerColor, height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  item.countText,
                  style: const TextStyle(
                    fontSize: 12,
                    color: subColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}