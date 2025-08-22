import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import 'auth_screen.dart';
import '../main_screen.dart';

class AuthSplash extends StatefulWidget {
  const AuthSplash({super.key});

  @override
  State<AuthSplash> createState() => _AuthSplashState();
}

class _AuthSplashState extends State<AuthSplash> with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _spinnerController;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _spinnerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _checkAuthState();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _spinnerController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthState() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Initialize authentication state
    await authProvider.initializeAuth();

    // Wait a bit for smooth transition
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      if (authProvider.isLoggedIn) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const AuthScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedPremiumBackground()),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassmorphismContainer(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ScaleTransition(
                          scale: CurvedAnimation(
                            parent: _logoController,
                            curve: Curves.easeOutBack,
                          ),
                          child: Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: AppTheme.cardShadow,
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet,
                              size: 56,
                              color: AppTheme.primaryNavy,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'FinSight',
                          style: AppTheme.heading1.copyWith(
                            fontSize: 30,
                            color: Colors.black87,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your Financial Companion',
                          style: AppTheme.caption.copyWith(
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: AnimatedBuilder(
                      animation: _spinnerController,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _SplashRingPainter(
                            progress: _spinnerController.value,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashRingPainter extends CustomPainter {
  final double progress; // 0..1
  _SplashRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 6.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - stroke;

    final basePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, basePaint);

    final start = -math.pi / 2;
    final sweep = progress * 2 * math.pi;
    final gradient = SweepGradient(
      startAngle: start,
      endAngle: start + sweep,
      colors: const [AppTheme.accentSkyBlue, AppTheme.secondaryEmerald],
    );
    final arcPaint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      arcPaint,
    );

    // moving dot
    final dx = center.dx + radius * math.cos(start + sweep);
    final dy = center.dy + radius * math.sin(start + sweep);
    final dotPaint = Paint()..color = AppTheme.accentSkyBlue;
    canvas.drawCircle(Offset(dx, dy), 3, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _SplashRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
