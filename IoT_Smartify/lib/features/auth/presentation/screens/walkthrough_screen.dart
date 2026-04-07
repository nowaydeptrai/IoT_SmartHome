import 'package:flutter/material.dart';

import '../../../../app/routes/route_names.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_secondary_button.dart';
import '../widgets/auth_style.dart';

class WalkthroughScreen extends StatefulWidget {
  const WalkthroughScreen({super.key});

  @override
  State<WalkthroughScreen> createState() => _WalkthroughScreenState();
}

class _WalkthroughScreenState extends State<WalkthroughScreen> {
  final _controller = PageController();
  int _index = 0;

  final _images = const [
    'assets/images/onboarding/walkthrough_1.jpg',
    'assets/images/onboarding/walkthrough_2.jpg',
    'assets/images/onboarding/walkthrough_3.jpg',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    Navigator.of(context).pushReplacementNamed(RouteNames.welcome);
  }

  Future<void> _next() async {
    if (_index >= _images.length - 1) {
      _finish();
      return;
    }
    await _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = AuthStyle.primary(context);
    final isLast = _index == _images.length - 1;
    final theme = Theme.of(context);

    final titleStyle = theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          color: AuthStyle.darkText,
          height: 1.12,
        ) ??
        const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AuthStyle.darkText,
          height: 1.12,
        );

    final subtitleStyle = theme.textTheme.bodyMedium?.copyWith(
          color: AuthStyle.mutedText,
          fontWeight: FontWeight.w500,
          height: 1.40,
          fontSize: 13.5,
        ) ??
        const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: AuthStyle.mutedText,
          height: 1.40,
        );

    return Scaffold(
      backgroundColor: AuthStyle.pageBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final h = constraints.maxHeight;
            // Hero should feel tall and dominant; sheet overlaps but sits lower.
            final heroHeight = (h * 0.66).clamp(400.0, 560.0);
            final sheetHeight = h - (h * 0.32);

            return Stack(
              children: [
                // Blue area behind hero + overlap.
                Positioned.fill(
                  child: Container(color: primary),
                ),

                // Hero area
                Positioned(
                  left: 0,
                  right: 0,
                  top: 12,
                  height: heroHeight,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: _HeroCard(
                          controller: _controller,
                          images: _images,
                          onChanged: (i) => setState(() => _index = i),
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom sheet with a softer arc.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: sheetHeight,
                  child: ClipPath(
                    clipper: _TopArcClipper(),
                    child: Container(
                      color: AuthStyle.surface,
                      child: SafeArea(
                        top: false,
                        minimum: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _DotsIndicator(
                                  count: _images.length,
                                  index: _index,
                                  activeColor: primary,
                                ),
                                const SizedBox(height: 12),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 360),
                                  child: Text(
                                    _titleFor(_index),
                                    textAlign: TextAlign.center,
                                    style: titleStyle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 330),
                                  child: Text(
                                    _subtitleFor(_index),
                                    textAlign: TextAlign.center,
                                    style: subtitleStyle,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                if (isLast)
                                  Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 360),
                                      child: _WalkthroughPrimaryButton(
                                        label: "Let’s Get Started",
                                        onPressed: _finish,
                                      ),
                                    ),
                                  )
                                else
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 420),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: AuthSecondaryButton(
                                            label: 'Skip',
                                            onPressed: _finish,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: AuthPrimaryButton(
                                            label: 'Continue',
                                            onPressed: _next,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

String _titleFor(int index) {
  switch (index) {
    case 0:
      return 'Empower Your Home, Simplify Your Life';
    case 1:
      return 'Effortless Control, Automate, & Secure';
    default:
      return 'Efficiency that Saves, Comfort that Lasts.';
  }
}

String _subtitleFor(int index) {
  switch (index) {
    case 0:
      return 'Connect your devices and manage your smart space with a clean, premium experience.';
    case 1:
      return 'Monitor, automate, and optimize your home with just a few taps.';
    default:
      return 'Set rooms, location, and preferences to get started faster.';
  }
}

class _HeroFrame extends StatelessWidget {
  final String imagePath;
  final Alignment imageAlignment;
  const _HeroFrame._({
    required this.imagePath,
    required this.imageAlignment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: AspectRatio(
        // Taller frame so contain-fit screenshot feels dominant.
        aspectRatio: 0.52,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.18),
                const Color(0xFF9C9CFF).withValues(alpha: 0.14),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Padding(
                  // Reduce inner padding so screenshot fills the frame even more.
                  padding: const EdgeInsets.fromLTRB(2, 4, 2, 4),
                  child: SizedBox.expand(
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.contain,
                      alignment: imageAlignment,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: theme.dividerColor.withValues(alpha: 0.4),
                        child: const Center(
                          child: Icon(Icons.image_not_supported_outlined, size: 40),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final PageController controller;
  final List<String> images;
  final ValueChanged<int> onChanged;

  const _HeroCard({
    required this.controller,
    required this.images,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        // Make hero card taller and visually prominent.
        final cardHeight = (height * 1.06).clamp(360.0, 560.0);

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: cardHeight,
            child: PageView.builder(
              controller: controller,
              itemCount: images.length,
              onPageChanged: onChanged,
              itemBuilder: (context, i) {
                return _HeroFrame._(
                  imagePath: images[i],
                  imageAlignment: _alignmentFor(i),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

Alignment _alignmentFor(int index) {
  // Subtle per-screen alignment nudges to match Figma focus areas
  // without cropping (still BoxFit.contain).
  switch (index) {
    case 0:
      return const Alignment(0, 0.04); // show more weather + devices
    case 1:
      return const Alignment(0, 0.06); // show more automation cards
    default:
      return const Alignment(0, 0.02); // show more stats + devices
  }
}

class _TopArcClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    // Start a bit lower, then create a wide, soft upward arc (shallower, lower).
    const topInset = 64.0;
    path.moveTo(0, topInset);

    // Two control points to mimic a gentle symmetrical arc.
    path.cubicTo(
      size.width * 0.24,
      26,
      size.width * 0.76,
      26,
      size.width,
      topInset,
    );

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _TopArcClipper oldClipper) => false;
}

class _WalkthroughPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _WalkthroughPrimaryButton({
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AuthStyle.primary(context);
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AuthStyle.pillRadius),
          ),
          textStyle: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
        ),
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  final int count;
  final int index;
  final Color activeColor;

  const _DotsIndicator({
    required this.count,
    required this.index,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final inactive = AuthStyle.subtleBorder;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          height: 8,
          width: active ? 22 : 8,
          decoration: BoxDecoration(
            color: active ? activeColor : inactive,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

