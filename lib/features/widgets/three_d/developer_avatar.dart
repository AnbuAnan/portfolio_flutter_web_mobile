import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/utils/responsive.dart';

/// 3D Developer Avatar - Pure Flutter implementation with 3D effects
/// Falls back gracefully on all platforms without external dependencies
class DeveloperAvatar extends StatefulWidget {
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  const DeveloperAvatar({
    super.key,
    this.width,
    this.height,
    this.onTap,
  });

  @override
  State<DeveloperAvatar> createState() => _DeveloperAvatarState();
}

class _DeveloperAvatarState extends State<DeveloperAvatar>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _rotateController;
  late AnimationController _pulseController;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    // Floating animation
    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    // Slow rotation animation
    _rotateController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    // Pulse animation for glow
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    _rotateController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final width = widget.width ?? (isMobile ? 250.0 : 350.0);
    final height = widget.height ?? (isMobile ? 300.0 : 400.0);
    final theme = Theme.of(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Animated background glow
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: width * 0.7,
                    height: width * 0.7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.primary.withAlpha(
                            ((0.2 + _pulseController.value * 0.15) * 255).toInt(),
                          ),
                          blurRadius: 40 + _pulseController.value * 20,
                          spreadRadius: 10 + _pulseController.value * 10,
                        ),
                      ],
                    ),
                  );
                },
              ),

              // 3D Avatar representation
              AnimatedBuilder(
                animation: Listenable.merge([_floatController, _rotateController]),
                builder: (context, child) {
                  final floatOffset = math.sin(_floatController.value * math.pi) * 10;
                  final rotateY = _isHovered
                      ? math.sin(_rotateController.value * 2 * math.pi) * 0.1
                      : 0.0;

                  return Transform.translate(
                    offset: Offset(0, floatOffset),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(rotateY),
                      child: _build3DAvatar(width * 0.6, theme),
                    ),
                  );
                },
              ),

              // Orbiting particles
              ...List.generate(6, (index) => _buildOrbitingParticle(
                index: index,
                radius: width * 0.4,
                theme: theme,
              )),

              // Interaction hint
              Positioned(
                bottom: 20,
                child: AnimatedOpacity(
                  opacity: _isHovered ? 1.0 : 0.5,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withAlpha((0.9 * 255).toInt()),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: theme.colorScheme.primary.withAlpha((0.3 * 255).toInt()),
                      ),
                    ),
                    child: Text(
                      _isHovered ? 'Hello! I am a Developer' : 'Hover to interact',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: _isHovered ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _build3DAvatar(double size, ThemeData theme) {
    return Container(
      width: size,
      height: size * 1.2,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.15),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.secondary,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withAlpha((0.4 * 255).toInt()),
            blurRadius: 30,
            spreadRadius: 5,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Face/head area
          Positioned(
            top: size * 0.1,
            child: Container(
              width: size * 0.5,
              height: size * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha((0.9 * 255).toInt()),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.1 * 255).toInt()),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Eyes
                  Positioned(
                    top: size * 0.15,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildEye(size * 0.08, theme),
                        SizedBox(width: size * 0.1),
                        _buildEye(size * 0.08, theme),
                      ],
                    ),
                  ),
                  // Smile
                  Positioned(
                    bottom: size * 0.12,
                    child: Container(
                      width: size * 0.15,
                      height: size * 0.06,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(size * 0.1),
                          bottomRight: Radius.circular(size * 0.1),
                        ),
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Body
          Positioned(
            bottom: size * 0.05,
            child: Container(
              width: size * 0.7,
              height: size * 0.45,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.1),
                color: Colors.white.withAlpha((0.9 * 255).toInt()),
              ),
              child: Center(
                child: Icon(
                  Icons.code,
                  size: size * 0.25,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEye(double size, ThemeData theme) {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        // Blink animation
        final blinkScale = _floatController.value > 0.9 ? 0.1 : 1.0;
        return Container(
          width: size,
          height: size * blinkScale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.primary,
          ),
        );
      },
    );
  }

  Widget _buildOrbitingParticle({
    required int index,
    required double radius,
    required ThemeData theme,
  }) {
    return AnimatedBuilder(
      animation: _rotateController,
      builder: (context, child) {
        final angle = (2 * math.pi * index / 6) + (_rotateController.value * 2 * math.pi);
        final x = math.cos(angle) * radius;
        final y = math.sin(angle) * radius * 0.3;
        final scale = 0.5 + (math.sin(angle) + 1) * 0.25;

        return Transform.translate(
          offset: Offset(x, y),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withAlpha((0.6 * 255).toInt()),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withAlpha((0.4 * 255).toInt()),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
