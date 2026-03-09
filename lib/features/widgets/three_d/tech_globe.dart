import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/utils/responsive.dart';

/// 3D Tech Globe with orbiting technology icons - Pure Flutter implementation
class TechGlobe extends StatefulWidget {
  final double? size;
  final List<TechIcon>? techIcons;

  const TechGlobe({
    super.key,
    this.size,
    this.techIcons,
  });

  @override
  State<TechGlobe> createState() => _TechGlobeState();
}

class _TechGlobeState extends State<TechGlobe> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _orbitController;

  // Default tech icons if none provided
  late List<TechIcon> _techIcons;

  @override
  void initState() {
    super.initState();

    _techIcons = widget.techIcons ??
        const [
          TechIcon(name: 'Flutter', icon: Icons.flutter_dash, color: Colors.blue),
          TechIcon(name: 'Firebase', icon: Icons.local_fire_department, color: Colors.amber),
          TechIcon(name: 'Dart', icon: Icons.code, color: Colors.teal),
          TechIcon(name: 'APIs', icon: Icons.api, color: Colors.green),
          TechIcon(name: 'Git', icon: Icons.merge_type, color: Colors.orange),
          TechIcon(name: 'Cloud', icon: Icons.cloud, color: Colors.lightBlue),
        ];

    _rotationController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();

    _orbitController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final size = widget.size ?? (isMobile ? 260.0 : 380.0);
    final theme = Theme.of(context);

    return SizedBox(
      width: size * 1.5,
      height: size * 1.5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Atmospheric glow effect
          Container(
            width: size * 1.2,
            height: size * 1.2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withAlpha((0.2 * 255).toInt()),
                  blurRadius: 60,
                  spreadRadius: 20,
                ),
                BoxShadow(
                  color: theme.colorScheme.secondary.withAlpha((0.1 * 255).toInt()),
                  blurRadius: 80,
                  spreadRadius: 30,
                ),
              ],
            ),
          ),

          // 3D Globe - Pure Flutter implementation
          AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(_rotationController.value * 2 * math.pi),
                child: _buildGlobe(size, theme),
              );
            },
          ),

          // Orbiting tech icons
          ...List.generate(_techIcons.length, (index) {
            return _buildOrbitingIcon(
              index: index,
              totalIcons: _techIcons.length,
              techIcon: _techIcons[index],
              orbitRadius: size * 0.65,
              theme: theme,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGlobe(double size, ThemeData theme) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.3),
          radius: 0.8,
          colors: [
            theme.colorScheme.primary.withAlpha((0.8 * 255).toInt()),
            theme.colorScheme.primary.withAlpha((0.4 * 255).toInt()),
            theme.colorScheme.secondary.withAlpha((0.6 * 255).toInt()),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withAlpha((0.4 * 255).toInt()),
            blurRadius: 30,
            spreadRadius: 5,
            offset: const Offset(10, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Grid lines for globe effect
          CustomPaint(
            size: Size(size, size),
            painter: _GlobeGridPainter(
              color: Colors.white.withAlpha((0.2 * 255).toInt()),
            ),
          ),
          // Highlight
          Positioned(
            top: size * 0.1,
            left: size * 0.15,
            child: Container(
              width: size * 0.25,
              height: size * 0.15,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.1),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withAlpha((0.4 * 255).toInt()),
                    Colors.white.withAlpha((0.0 * 255).toInt()),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrbitingIcon({
    required int index,
    required int totalIcons,
    required TechIcon techIcon,
    required double orbitRadius,
    required ThemeData theme,
  }) {
    return AnimatedBuilder(
      animation: _orbitController,
      builder: (context, child) {
        // Calculate position on orbit
        final baseAngle = (2 * math.pi * index) / totalIcons;
        final currentAngle = baseAngle + (_orbitController.value * 2 * math.pi);

        // Add some vertical oscillation for 3D effect
        final verticalOffset = math.sin(currentAngle * 2) * 20;

        // Calculate x, y position
        final x = math.cos(currentAngle) * orbitRadius;
        final y = math.sin(currentAngle) * orbitRadius * 0.3 + verticalOffset;

        // Scale based on position (smaller when "behind")
        final scale = 0.6 + (0.4 * (math.sin(currentAngle) + 1) / 2);

        // Opacity based on position
        final opacity = 0.5 + (0.5 * (math.sin(currentAngle) + 1) / 2);

        return Transform.translate(
          offset: Offset(x, y),
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity,
              child: _buildTechIconWidget(techIcon, theme),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTechIconWidget(TechIcon techIcon, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: techIcon.color.withAlpha((0.5 * 255).toInt()),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: techIcon.color.withAlpha((0.3 * 255).toInt()),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(
        techIcon.icon,
        size: 24,
        color: techIcon.color,
      ),
    );
  }
}

/// Custom painter for globe grid lines
class _GlobeGridPainter extends CustomPainter {
  final Color color;

  _GlobeGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw latitude lines
    for (int i = 1; i < 6; i++) {
      final y = center.dy - radius + (radius * 2 * i / 6);
      final latRadius = math.sqrt(radius * radius - math.pow(y - center.dy, 2));
      if (latRadius > 0) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(center.dx, y),
            width: latRadius * 2,
            height: latRadius * 0.3,
          ),
          paint,
        );
      }
    }

    // Draw longitude lines (curved arcs)
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final path = Path();

      for (double t = -math.pi / 2; t <= math.pi / 2; t += 0.1) {
        final x = center.dx + radius * math.cos(t) * math.sin(angle);
        final y = center.dy + radius * math.sin(t);

        if (t == -math.pi / 2) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Model for tech icon
class TechIcon {
  final String name;
  final IconData icon;
  final Color color;

  const TechIcon({
    required this.name,
    required this.icon,
    required this.color,
  });
}
