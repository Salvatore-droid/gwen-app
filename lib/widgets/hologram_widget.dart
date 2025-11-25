import 'package:flutter/material.dart';

class HologramWidget extends StatelessWidget {
  final AnimationController controller;
  final bool isAuthenticating;

  const HologramWidget({
    super.key,
    required this.controller,
    required this.isAuthenticating,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Center(
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00F3FF).withOpacity(0.1),
                  const Color(0xFF7B00FF).withOpacity(0.1),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00F3FF).withOpacity(0.3),
                  blurRadius: 30,
                ),
              ],
              border: Border.all(
                color: const Color(0xFF00F3FF).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                // Hologram face
                _buildHologramFace(),
                
                // Data streams
                _buildDataStreams(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHologramFace() {
    return Center(
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              const Color(0xFF7B00FF).withOpacity(0.25),
              const Color(0xFF00F3FF).withOpacity(0.25),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Middle circle
            Center(
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFF00C8).withOpacity(0.25),
                      const Color(0xFF00F3FF).withOpacity(0.25),
                    ],
                  ),
                ),
              ),
            ),
            
            // Inner pulsing circle
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 1500),
                width: isAuthenticating ? 42 : 35,
                height: isAuthenticating ? 42 : 35,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF00F3FF).withOpacity(
                    isAuthenticating ? 0.8 : 0.4,
                  ),
                  boxShadow: [
                    if (isAuthenticating)
                      BoxShadow(
                        color: const Color(0xFF00F3FF).withOpacity(0.6),
                        blurRadius: 15,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataStreams() {
    return Stack(
      children: List.generate(6, (index) {
        return Positioned(
          left: (index / 5) * 180,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final streamOffset = (controller.value + index * 0.15) % 1.0;
              return Transform.translate(
                offset: Offset(0, -180 + 360 * streamOffset),
                child: Container(
                  width: 1.5,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        const Color(0xFF00F3FF),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}