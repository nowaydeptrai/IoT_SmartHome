import 'package:flutter/material.dart';

class ReportChartData {
  final String label;
  final double value;
  final bool isSelected;

  const ReportChartData({
    required this.label,
    required this.value,
    required this.isSelected,
  });
}

class ReportBarChartItem extends StatelessWidget {
  final String label;
  final double value;
  final bool isSelected;
  final Color primaryBlue;
  final Color lightBlue;

  const ReportBarChartItem({
    super.key,
    required this.label,
    required this.value,
    required this.isSelected,
    required this.primaryBlue,
    required this.lightBlue,
  });

  @override
  Widget build(BuildContext context) {
    final double barHeight = value;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isSelected)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: primaryBlue, width: 2),
              shape: BoxShape.circle,
            ),
            child: const Column(
              children: [
                Text(
                  '785.48',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF232323),
                  ),
                ),
                Text(
                  'kWh',
                  style: TextStyle(
                    fontSize: 7,
                    color: Color(0xFF8E8E93),
                  ),
                ),
              ],
            ),
          )
        else
          const SizedBox(height: 40),
        Container(
          width: 38,
          height: barHeight + 20,
          decoration: BoxDecoration(
            color: isSelected ? primaryBlue : lightBlue,
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF6E6E73),
          ),
        ),
      ],
    );
  }
}