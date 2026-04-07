import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class ScanRingsWidget extends StatefulWidget {
  final Widget? centerChild;
  final bool animate;

  const ScanRingsWidget({
    super.key,
    this.centerChild,
    this.animate = true,
  });

  @override
  State<ScanRingsWidget> createState() => _ScanRingsWidgetState();
}

class _ScanRingsWidgetState extends State<ScanRingsWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
       vsync: this,
       duration: const Duration(seconds: 4),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ScanRingsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate != oldWidget.animate) {
      if (widget.animate) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale1 = 1.0 + (_controller.value * 0.04);
        final scale2 = 1.0 + (_controller.value * 0.08);
        final scale3 = 1.0 + (_controller.value * 0.12);

        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer Ring
            Transform.scale(
              scale: scale3,
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryLight.withValues(alpha: 0.15),
                    width: 1.2,
                  ),
                ),
              ),
            ),
            // Middle Ring
            Transform.scale(
              scale: scale2,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryLight.withValues(alpha: 0.3),
                    width: 1.2,
                  ),
                ),
              ),
            ),
            // Inner Ring
            Transform.scale(
              scale: scale1,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryLight.withValues(alpha: 0.05),
                  border: Border.all(
                    color: AppColors.primaryLight.withValues(alpha: 0.5),
                    width: 1.2,
                  ),
                ),
              ),
            ),
            // Center Child
            if (widget.centerChild != null) widget.centerChild!,
          ],
        );
      },
    );
  }
}
