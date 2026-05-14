import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:math';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.surface,
                  Theme.of(context).scaffoldBackgroundColor,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Network Particles Animation
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: NetworkPainter(_controller.value, Theme.of(context).colorScheme.secondary),
                size: Size.infinite,
              );
            },
          ),
          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FadeInDown(
                  child: Text(
                    'OPSMIND AI',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeInUp(
                  delay: const Duration(milliseconds: 500),
                  child: Text(
                    'Autonomous Operational Intelligence',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                const SizedBox(height: 64),
                FadeInUp(
                  delay: const Duration(milliseconds: 1000),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/'); // Go to Landing Page
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
                    ),
                    child: const Text('ENTER MISSION CONTROL'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NetworkPainter extends CustomPainter {
  final double progress;
  final Color nodeColor;
  NetworkPainter(this.progress, this.nodeColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = nodeColor.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    
    final linePaint = Paint()
      ..color = nodeColor.withValues(alpha: 0.1)
      ..strokeWidth = 1.0;

    final random = Random(42); // Fixed seed for stable positions
    final points = <Offset>[];
    
    // Generate nodes
    for (int i = 0; i < 50; i++) {
      double x = random.nextDouble() * size.width;
      double y = random.nextDouble() * size.height;
      
      // Add slight movement based on progress
      x += sin(progress * 2 * pi + i) * 20;
      y += cos(progress * 2 * pi + i) * 20;
      
      points.add(Offset(x, y));
      canvas.drawCircle(Offset(x, y), 3, paint);
    }
    
    // Connect close nodes
    for (int i = 0; i < points.length; i++) {
      for (int j = i + 1; j < points.length; j++) {
        double dist = (points[i] - points[j]).distance;
        if (dist < 150) {
          linePaint.color = nodeColor.withValues(alpha: 0.1 * (1 - dist / 150));
          canvas.drawLine(points[i], points[j], linePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant NetworkPainter oldDelegate) => true;
}
