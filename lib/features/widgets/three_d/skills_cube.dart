import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/utils/responsive.dart';
import '../../model/skill_model.dart';

/// 3D Orbital Skills Galaxy - Futuristic skill showcase
class SkillsCube extends StatefulWidget {
  final List<SkillModel> skills;
  final double size;
  final Function(SkillModel)? onSkillTap;

  const SkillsCube({
    super.key,
    required this.skills,
    this.size = 200,
    this.onSkillTap,
  });

  @override
  State<SkillsCube> createState() => _SkillsCubeState();
}

class _SkillsCubeState extends State<SkillsCube> with TickerProviderStateMixin {
  late AnimationController _orbitController;
  late AnimationController _pulseController;
  late AnimationController _floatController;

  int _selectedIndex = -1;
  int _highlightedIndex = 0;

  @override
  void initState() {
    super.initState();

    _orbitController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    // Auto highlight next skill
    _startAutoHighlight();
  }

  void _startAutoHighlight() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _selectedIndex == -1) {
        setState(() {
          _highlightedIndex = (_highlightedIndex + 1) % widget.skills.length;
        });
        _startAutoHighlight();
      }
    });
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _pulseController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _selectSkill(int index) {
    setState(() {
      _selectedIndex = _selectedIndex == index ? -1 : index;
      _highlightedIndex = index;
    });
    if (_selectedIndex != -1) {
      widget.onSkillTap?.call(widget.skills[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = Responsive.isMobile(context);
    final galaxySize = isMobile ? 300.0 : 420.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 3D Galaxy Container
        SizedBox(
          height: galaxySize,
          width: galaxySize,
          child: AnimatedBuilder(
            animation: Listenable.merge(
                [_orbitController, _pulseController, _floatController]),
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Background stars/particles
                  ..._buildParticles(galaxySize, theme),

                  // Outer glow
                  _buildCoreGlow(galaxySize, theme),

                  // Orbital rings
                  _buildOrbitalRings(galaxySize, theme),

                  // Center core
                  _buildCore(galaxySize, theme),

                  // Orbiting skills
                  ..._buildOrbitingSkills(galaxySize, theme),
                ],
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        // Selected/Highlighted skill info
        _buildSkillInfo(theme, isMobile),
      ],
    );
  }

  List<Widget> _buildParticles(double size, ThemeData theme) {
    final random = math.Random(42);
    return List.generate(20, (index) {
      final angle = random.nextDouble() * 2 * math.pi;
      final distance = random.nextDouble() * size * 0.5;
      final particleSize = random.nextDouble() * 3 + 1;
      final speed = random.nextDouble() * 0.5 + 0.5;

      final x =
          math.cos(angle + _orbitController.value * math.pi * speed) * distance;
      final y = math.sin(angle + _orbitController.value * math.pi * speed) *
          distance *
          0.6;

      return Positioned(
        left: size / 2 + x - particleSize / 2,
        top: size / 2 + y - particleSize / 2,
        child: Container(
          width: particleSize,
          height: particleSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.primary.withAlpha(
              ((0.2 + random.nextDouble() * 0.3) * 255).toInt(),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withAlpha((0.5 * 255).toInt()),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildCoreGlow(double size, ThemeData theme) {
    final pulse = _pulseController.value;

    return Container(
      width: size * 0.5 + pulse * 20,
      height: size * 0.5 + pulse * 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            theme.colorScheme.primary
                .withAlpha(((0.3 + pulse * 0.2) * 255).toInt()),
            theme.colorScheme.primary
                .withAlpha(((0.1 + pulse * 0.1) * 255).toInt()),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }

  Widget _buildOrbitalRings(double size, ThemeData theme) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Ring 1 - horizontal
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(0.5),
          child: Container(
            width: size * 0.7,
            height: size * 0.7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.colorScheme.primary.withAlpha((0.2 * 255).toInt()),
                width: 1,
              ),
            ),
          ),
        ),
        // Ring 2 - tilted
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(0.8)
            ..rotateY(_orbitController.value * 0.5),
          child: Container(
            width: size * 0.85,
            height: size * 0.85,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color:
                    theme.colorScheme.secondary.withAlpha((0.15 * 255).toInt()),
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCore(double size, ThemeData theme) {
    final pulse = _pulseController.value;
    final coreSize = size * 0.18;

    return Container(
      width: coreSize,
      height: coreSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Colors.white,
            theme.colorScheme.primary,
            theme.colorScheme.secondary,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary
                .withAlpha(((0.6 + pulse * 0.4) * 255).toInt()),
            blurRadius: 30 + pulse * 20,
            spreadRadius: 5 + pulse * 10,
          ),
          BoxShadow(
            color: Colors.white.withAlpha(((0.3 + pulse * 0.2) * 255).toInt()),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.code,
          size: coreSize * 0.5,
          color: Colors.white,
        ),
      ),
    );
  }

  List<Widget> _buildOrbitingSkills(double size, ThemeData theme) {
    final skills = widget.skills;
    final orbitRadius = size * 0.38;

    return List.generate(skills.length, (index) {
      // Calculate orbital position
      final baseAngle = (2 * math.pi * index) / skills.length;
      final orbitSpeed = 1.0 - (index % 2) * 0.3; // Vary speeds
      final currentAngle =
          baseAngle + (_orbitController.value * 2 * math.pi * orbitSpeed);

      // Add vertical wave for 3D effect
      final verticalOffset = math.sin(currentAngle * 2 + index) * 20;

      // Calculate position
      final x = math.cos(currentAngle) * orbitRadius;
      final y = math.sin(currentAngle) * orbitRadius * 0.5 + verticalOffset;

      // Calculate depth (z) for scaling
      final depth = math.sin(currentAngle);
      final scale = 0.7 + (depth + 1) * 0.2; // 0.7 to 1.1

      final isHighlighted = index == _highlightedIndex;
      final isSelected = index == _selectedIndex;

      return Positioned(
        left: size / 2 + x - 35 * scale,
        top: size / 2 + y - 35 * scale,
        child: GestureDetector(
          onTap: () => _selectSkill(index),
          child: Transform.scale(
            scale: scale * (isHighlighted || isSelected ? 1.2 : 1.0),
            child: _buildSkillOrb(
              skills[index],
              theme,
              isHighlighted: isHighlighted,
              isSelected: isSelected,
              depth: depth,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSkillOrb(
    SkillModel skill,
    ThemeData theme, {
    required bool isHighlighted,
    required bool isSelected,
    required double depth,
  }) {
    final glowIntensity = (depth + 1) / 2;
    const orbSize = 70.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: orbSize,
      height: orbSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.3),
          colors: isHighlighted || isSelected
              ? [
                  Colors.white,
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withAlpha((0.8 * 255).toInt()),
                ]
              : [
                  theme.colorScheme.surface,
                  theme.colorScheme.surfaceContainerHighest,
                  theme.colorScheme.surfaceContainerHighest
                      .withAlpha((0.9 * 255).toInt()),
                ],
          stops: const [0.0, 0.6, 1.0],
        ),
        boxShadow: [
          // Outer glow
          BoxShadow(
            color: (isHighlighted || isSelected)
                ? theme.colorScheme.primary.withAlpha((0.8 * 255).toInt())
                : theme.colorScheme.primary
                    .withAlpha(((0.2 + glowIntensity * 0.3) * 255).toInt()),
            blurRadius: isHighlighted || isSelected ? 25 : 15,
            spreadRadius: isHighlighted || isSelected ? 5 : 2,
          ),
          // Inner shadow for 3D effect
          BoxShadow(
            color: Colors.black.withAlpha((0.2 * 255).toInt()),
            blurRadius: 10,
            offset: Offset(depth * 5, 5),
          ),
        ],
        border: Border.all(
          color: (isHighlighted || isSelected)
              ? Colors.white
              : theme.colorScheme.primary
                  .withAlpha(((0.3 + glowIntensity * 0.3) * 255).toInt()),
          width: isHighlighted || isSelected ? 2 : 1,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Skill icon
          Padding(
            padding: const EdgeInsets.all(12),
            child: Image.asset(
              skill.icon,
              width: 40,
              height: 40,
              errorBuilder: (_, __, ___) => Icon(
                Icons.code,
                size: 35,
                color: isHighlighted || isSelected
                    ? Colors.white
                    : theme.colorScheme.primary,
              ),
            ),
          ),
          // Shine effect
          Positioned(
            top: 5,
            left: 10,
            child: Container(
              width: 15,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withAlpha((0.6 * 255).toInt()),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillInfo(ThemeData theme, bool isMobile) {
    final skill = widget.skills[_highlightedIndex];
    final level = _getSkillLevel(skill.title);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey(_highlightedIndex),
        width: isMobile ? 300 : 380,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary.withAlpha((0.1 * 255).toInt()),
              theme.colorScheme.surface,
            ],
          ),
          border: Border.all(
            color: theme.colorScheme.primary.withAlpha((0.3 * 255).toInt()),
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withAlpha((0.15 * 255).toInt()),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Skill name with icon
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary
                        .withAlpha((0.2 * 255).toInt()),
                  ),
                  child: Image.asset(
                    skill.icon,
                    width: 28,
                    height: 28,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.code,
                      size: 28,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  skill.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              _getSkillDescription(skill.title),
              style: theme.textTheme.bodyMedium?.copyWith(
                color:
                    theme.colorScheme.onSurface.withAlpha((0.7 * 255).toInt()),
              ),
            ),

            const SizedBox(height: 20),

            // Proficiency with animated bar
            Row(
              children: [
                Text(
                  'Proficiency',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface
                        .withAlpha((0.6 * 255).toInt()),
                  ),
                ),
                const Spacer(),
                Text(
                  '$level%',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Animated progress bar
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: level / 100),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Container(
                  height: 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: theme.colorScheme.outline
                        .withAlpha((0.15 * 255).toInt()),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: value,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.secondary,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary
                                .withAlpha((0.5 * 255).toInt()),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // Tap for details button
            GestureDetector(
              onTap: () => widget.onSkillTap?.call(skill),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary
                          .withAlpha((0.4 * 255).toInt()),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.touch_app, size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'View Details',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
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

  int _getSkillLevel(String skill) {
    final levels = {
      'Flutter': 95,
      'Dart': 90,
      'Firebase': 85,
      'REST APIs': 88,
      'GetX': 85,
      'Provider': 82,
      'Riverpod': 78,
      'Git': 85,
    };
    return levels[skill] ?? 80;
  }

  String _getSkillDescription(String skill) {
    final descriptions = {
      'Flutter': 'Building beautiful cross-platform applications',
      'Dart': 'Modern, object-oriented programming language',
      'Firebase': 'Backend services, authentication & cloud',
      'REST APIs': 'Seamless API integrations & data handling',
      'GetX': 'Lightweight & powerful state management',
      'Provider': 'Simple & effective dependency injection',
      'Riverpod': 'Reactive caching & data-binding framework',
      'Git': 'Version control & team collaboration',
    };
    return descriptions[skill] ?? 'Professional expertise';
  }
}
