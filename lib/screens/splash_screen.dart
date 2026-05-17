import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _radarController;
  late AnimationController _fadeController;

  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0, 0.5, curve: Curves.easeIn),
      ),
    );
    _fade = Tween<double>(begin: 1.0, end: 0.0).animate(_fadeController);

    _logoController.forward();

    // Navigate after delay
    Future.delayed(const Duration(milliseconds: 3000), () async {
      if (!mounted) return;
      await _fadeController.forward();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/permissions');
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _radarController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.darkGradient),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Radar animation
                AnimatedBuilder(
                  animation: _radarController,
                  builder: (context, child) {
                    return CustomPaint(
                      size: const Size(200, 200),
                      painter: _RadarPainter(_radarController.value),
                      child: child,
                    );
                  },
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: FadeTransition(
                      opacity: _logoFade,
                      child: Container(
                        width: 200,
                        height: 200,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.car_crash_rounded,
                              color: AppColors.emergencyRed,
                              size: 52,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ROAD',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 6,
                                height: 1,
                              ),
                            ),
                            Text(
                              'SoS',
                              style: GoogleFonts.inter(
                                color: AppColors.emergencyRed,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 6,
                                height: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                FadeTransition(
                  opacity: _logoFade,
                  child: Text(
                    'AI-Powered Road Safety',
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FadeTransition(
                  opacity: _logoFade,
                  child: Container(
                    width: 120,
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.neonBlue,
                          Colors.transparent,
                        ],
                      ),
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

class _RadarPainter extends CustomPainter {
  final double progress;

  _RadarPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Draw radar rings
    for (int i = 1; i <= 3; i++) {
      final paint = Paint()
        ..color = AppColors.neonBlue.withOpacity(0.08 + i * 0.03)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawCircle(center, maxRadius * i / 3, paint);
    }

    // Draw sweep
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2 + (progress * 2 * math.pi),
        endAngle: math.pi / 2 + (progress * 2 * math.pi),
        colors: [
          Colors.transparent,
          AppColors.neonBlue.withOpacity(0.05),
          AppColors.neonBlue.withOpacity(0.15),
          AppColors.neonBlue.withOpacity(0.25),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius))
      ..style = PaintingStyle.fill;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: maxRadius),
      -math.pi / 2 + (progress * 2 * math.pi),
      math.pi,
      true,
      sweepPaint,
    );

    // Draw sweep line
    final linePaint = Paint()
      ..color = AppColors.neonBlue.withOpacity(0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final angle = -math.pi / 2 + (progress * 2 * math.pi);
    canvas.drawLine(
      center,
      Offset(
        center.dx + maxRadius * math.cos(angle),
        center.dy + maxRadius * math.sin(angle),
      ),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(_RadarPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
