import 'package:flutter/material.dart';

class WeatherCard extends StatelessWidget {
  final String temperature;
  final String weatherCondition;
  final String location;
  final String humidity;
  final String aqi;
  final String windSpeed;

  const WeatherCard({
    super.key,
    required this.temperature,
    required this.weatherCondition,
    required this.location,
    required this.humidity,
    this.aqi = '92',
    this.windSpeed = '2.0 m/s',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF5274FF),
            Color(0xFF3A59FF),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3A59FF).withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Isometric background patterns
          Positioned.fill(
            child: CustomPaint(
              painter: _IsometricPainter(),
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 28, 24, 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Side (Texts)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        temperature,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 58,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        location,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        weatherCondition,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _buildMiniStat(Icons.eco_outlined, 'AQI $aqi'),
                          _buildMiniStat(Icons.water_drop_outlined, humidity),
                          _buildMiniStat(Icons.air_rounded, windSpeed),
                        ],
                      ),
                    ],
                  ),
                ),
                // Right Side (3D Weather Icon representation)
                SizedBox(
                  width: 110,
                  height: 110,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // The Sun
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFCC00), Color(0xFFFF8C00)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF8C00).withValues(alpha: 0.5),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              )
                            ],
                          ),
                        ),
                      ),
                      // The Cloud
                      const Positioned(
                        right: -10,
                        bottom: 0,
                        child: SizedBox(
                          width: 120,
                          height: 80,
                          child: _CloudWidget(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.95), size: 15),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.95),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        )
      ],
    );
  }
}

// -------------------------------------------------------------
// Isometric Pattern Background
// -------------------------------------------------------------
class _IsometricPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;
    
    final strokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    _drawCube(canvas, paint, strokePaint, Offset(size.width * 0.15, size.height * 0.25), 60);
    _drawCube(canvas, paint, strokePaint, Offset(size.width * 0.6, size.height * -0.1), 90);
    _drawCube(canvas, paint, strokePaint, Offset(size.width * 0.85, size.height * 1.1), 80);
    _drawCube(canvas, paint, strokePaint, Offset(size.width * 0.45, size.height * 1.3), 100);
  }

  void _drawCube(Canvas canvas, Paint fill, Paint stroke, Offset center, double size) {
    final path1 = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx + size, center.dy - size * 0.5)
      ..lineTo(center.dx, center.dy - size)
      ..lineTo(center.dx - size, center.dy - size * 0.5)
      ..close();
      
    final path2 = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx + size, center.dy - size * 0.5)
      ..lineTo(center.dx + size, center.dy + size * 0.5)
      ..lineTo(center.dx, center.dy + size)
      ..close();
      
    final path3 = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx - size, center.dy - size * 0.5)
      ..lineTo(center.dx - size, center.dy + size * 0.5)
      ..lineTo(center.dx, center.dy + size)
      ..close();

    canvas.drawPath(path1, fill..color = Colors.white.withValues(alpha: 0.03));
    canvas.drawPath(path2, fill..color = Colors.white.withValues(alpha: 0.01));
    canvas.drawPath(path3, fill..color = Colors.white.withValues(alpha: 0.05));
    
    canvas.drawPath(path1, stroke);
    canvas.drawPath(path2, stroke);
    canvas.drawPath(path3, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// -------------------------------------------------------------
// Composed 3D-ish Cloud built from simple circles
// -------------------------------------------------------------
class _CloudWidget extends StatelessWidget {
  const _CloudWidget();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Shadow layer
        Positioned(
          bottom: 2,
          left: 10,
          right: 5,
          height: 35,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        // Bottom pill
        Positioned(
          bottom: 15,
          left: 0,
          right: 0,
          height: 38,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        // Middle left bubble
        Positioned(
          bottom: 25,
          left: 15,
          child: Container(
            width: 45,
            height: 45,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Middle right heavy bubble
        Positioned(
          bottom: 20,
          right: 15,
          child: Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Soft overlay gradient to give volumetric 3D feel
        Positioned(
          bottom: 15,
          left: 0,
          right: 0,
          height: 60,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.1),
                  Colors.blue.shade100.withValues(alpha: 0.3),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
