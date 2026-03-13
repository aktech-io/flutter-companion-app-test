import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        context.go('/login');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF1B3A5C),
        child: Stack(
          children: [
            // Diagonal grid pattern at 5% opacity
            Positioned.fill(
              child: CustomPaint(
                painter: _GridPatternPainter(),
              ),
            ),
            // Center content
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo: stylised tennis ball with wings
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: CustomPaint(
                      painter: _WingedTennisBallPainter(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // App name
                  const Text(
                    'ALPA TENNIS',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w700,
                      fontSize: 32,
                      color: Colors.white,
                      letterSpacing: 6,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Tagline
                  const Text(
                    'BOOK. PLAY. FLY.',
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      fontSize: 14,
                      color: Color(0xFF2E75B6),
                      letterSpacing: 3,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
            // Loading indicator at bottom
            Positioned(
              left: 40,
              right: 40,
              bottom: 80,
              child: AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: _progressAnimation.value,
                      minHeight: 3,
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFE8A020),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Footer
            Positioned(
              left: 0,
              right: 0,
              bottom: 40,
              child: Text(
                '\u00a9 2026 Ethiopian Airlines Pilots Association',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.4),
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Diagonal grid pattern painter
class _GridPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const spacing = 30.0;
    final maxDim = max(size.width, size.height) * 2;

    for (double i = -maxDim; i < maxDim; i += spacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(i + size.height, 0),
        Offset(i, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Winged tennis ball logo painter
class _WingedTennisBallPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ballRadius = size.width * 0.25;

    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final whiteFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Tennis ball circle
    canvas.drawCircle(center, ballRadius, whitePaint);

    // Tennis ball seam (curved line)
    final seamPath = Path();
    seamPath.moveTo(center.dx - ballRadius * 0.7, center.dy - ballRadius * 0.7);
    seamPath.quadraticBezierTo(
      center.dx, center.dy - ballRadius * 0.3,
      center.dx + ballRadius * 0.7, center.dy - ballRadius * 0.7,
    );
    seamPath.moveTo(center.dx - ballRadius * 0.7, center.dy + ballRadius * 0.7);
    seamPath.quadraticBezierTo(
      center.dx, center.dy + ballRadius * 0.3,
      center.dx + ballRadius * 0.7, center.dy + ballRadius * 0.7,
    );
    canvas.drawPath(seamPath, whitePaint..strokeWidth = 1.5);

    // Left wing
    final leftWing = Path();
    leftWing.moveTo(center.dx - ballRadius * 1.2, center.dy);
    leftWing.quadraticBezierTo(
      center.dx - ballRadius * 2.5, center.dy - ballRadius * 1.8,
      center.dx - ballRadius * 3.2, center.dy - ballRadius * 0.5,
    );
    leftWing.quadraticBezierTo(
      center.dx - ballRadius * 2.2, center.dy - ballRadius * 0.8,
      center.dx - ballRadius * 1.2, center.dy,
    );
    canvas.drawPath(leftWing, whiteFill);

    // Right wing
    final rightWing = Path();
    rightWing.moveTo(center.dx + ballRadius * 1.2, center.dy);
    rightWing.quadraticBezierTo(
      center.dx + ballRadius * 2.5, center.dy - ballRadius * 1.8,
      center.dx + ballRadius * 3.2, center.dy - ballRadius * 0.5,
    );
    rightWing.quadraticBezierTo(
      center.dx + ballRadius * 2.2, center.dy - ballRadius * 0.8,
      center.dx + ballRadius * 1.2, center.dy,
    );
    canvas.drawPath(rightWing, whiteFill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
