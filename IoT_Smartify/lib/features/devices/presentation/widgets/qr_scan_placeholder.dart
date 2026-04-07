import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class QrScanPlaceholder extends StatelessWidget {
  const QrScanPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Center scanning box
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            // Simulated scanning line
            Positioned(
              top: 100,
              child: Container(
                width: 240,
                height: 2,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    )
                  ],
                ),
              ),
            ),
            // Camera icon to represent live view
            const Positioned(
              bottom: 24,
              child: Icon(
                Icons.camera_alt_outlined,
                color: Colors.white54,
                size: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
