import 'dart:math';
import 'package:flutter/material.dart';

class BackgroundEffects extends StatefulWidget {
  const BackgroundEffects({super.key});

  @override
  State<BackgroundEffects> createState() => _BackgroundEffectsState();
}

class _BackgroundEffectsState extends State<BackgroundEffects> 
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
    
    _initializeParticles();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _initializeParticles() {
    for (int i = 0; i < 15; i++) {
      _particles.add(Particle());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: [
            // Grid background
            _buildGridBackground(),
            
            // Floating particles
            ..._particles.map((particle) {
              particle.update(_controller.value);
              return Positioned(
                left: particle.x * MediaQuery.of(context).size.width,
                top: particle.y * MediaQuery.of(context).size.height,
                child: Container(
                  width: particle.size,
                  height: particle.size,
                  decoration: BoxDecoration(
                    color: particle.color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }).toList(),
          ],
        );
      },
    );
  }

  Widget _buildGridBackground() {
    return CustomPaint(
      painter: GridPainter(),
      size: Size.infinite,
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00F3FF).withOpacity(0.05)
      ..strokeWidth = 0.5;

    // Vertical lines
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Particle {
  double x = 0;
  double y = 0;
  double size = 0;
  Color color = const Color(0xFF00F3FF);
  double speed = 0;
  double timeOffset = 0;

  Particle() {
    x = _random.nextDouble();
    y = _random.nextDouble();
    size = _random.nextDouble() * 2 + 1;
    speed = _random.nextDouble() * 0.3 + 0.1;
    timeOffset = _random.nextDouble() * 3.14159 * 2;
    color = _random.nextDouble() > 0.5 
        ? const Color(0xFF00F3FF) 
        : const Color(0xFFFF00C8);
  }

  void update(double time) {
    final effectiveTime = time * speed + timeOffset;
    x = 0.5 + 0.3 * (x - 0.5 + 0.008 * cos(effectiveTime));
    y = 0.5 + 0.3 * (y - 0.5 + 0.008 * sin(effectiveTime * 1.3));
  }

  static final Random _random = Random();
}