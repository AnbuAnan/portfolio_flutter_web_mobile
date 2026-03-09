import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../model/skill_model.dart';

/// 3D Flip Card for Skills - Flips on hover/tap to show more details
class SkillCard extends StatefulWidget {
  final SkillModel skill;
  final int index;

  const SkillCard({
    super.key,
    required this.skill,
    this.index = 0,
  });

  @override
  State<SkillCard> createState() => _SkillCardState();
}

class _SkillCardState extends State<SkillCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flipAnimation;
  bool _isFlipped = false;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (_isFlipped) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) {
        setState(() => _isHovered = false);
        if (_isFlipped) _toggleFlip();
      },
      child: GestureDetector(
        onTap: _toggleFlip,
        child: AnimatedBuilder(
          animation: _flipAnimation,
          builder: (context, child) {
            // 3D rotation effect
            final angle = _flipAnimation.value * math.pi;
            final isFront = angle < math.pi / 2;

            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // Perspective
                ..rotateY(angle),
              child: isFront
                  ? _buildFrontCard(context)
                  : Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: _buildBackCard(context),
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFrontCard(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final iconSize = isSmallScreen ? 46.0 : 58.0;
    final iconPadding = isSmallScreen ? 10.0 : 12.0;
    final cardPadding = isSmallScreen ? 12.0 : 14.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      transform: Matrix4.identity()
        ..translate(0.0, _isHovered ? -8.0 : 0.0, 0.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.surface,
            theme.colorScheme.surface.withAlpha((0.8 * 255).toInt()),
          ],
        ),
        border: Border.all(
          color: _isHovered
              ? theme.colorScheme.primary
              : theme.colorScheme.outline.withAlpha((0.2 * 255).toInt()),
          width: _isHovered ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _isHovered
                ? theme.colorScheme.primary.withAlpha((0.3 * 255).toInt())
                : Colors.black.withAlpha((0.1 * 255).toInt()),
            blurRadius: _isHovered ? 20 : 10,
            offset: Offset(0, _isHovered ? 10 : 5),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(cardPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Skill icon with glow effect
            Container(
              padding: EdgeInsets.all(iconPadding),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primaryContainer
                    .withAlpha((0.3 * 255).toInt()),
                boxShadow: _isHovered
                    ? [
                        BoxShadow(
                          color: theme.colorScheme.primary
                              .withAlpha((0.3 * 255).toInt()),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Image.asset(
                widget.skill.icon,
                width: iconSize,
                height: iconSize,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.code,
                  size: iconSize,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            SizedBox(height: isSmallScreen ? 6 : 12),
            Flexible(
              child: Text(
                widget.skill.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: (isSmallScreen
                        ? theme.textTheme.bodyMedium
                        : theme.textTheme.titleMedium)
                    ?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _isHovered ? theme.colorScheme.primary : null,
                ),
              ),
            ),
            if (!isSmallScreen) ...[
              const SizedBox(height: 8),
              // Tap hint
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _isHovered ? 1 : 0,
                child: Text(
                  'Tap to flip',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBackCard(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final iconSize = isSmallScreen ? 28.0 : 40.0;
    final cardPadding = isSmallScreen ? 12.0 : 20.0;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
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
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(cardPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star,
              size: iconSize,
              color: Colors.white.withAlpha((0.9 * 255).toInt()),
            ),
            SizedBox(height: isSmallScreen ? 6 : 12),
            Flexible(
              child: Text(
                widget.skill.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: (isSmallScreen
                        ? theme.textTheme.bodyMedium
                        : theme.textTheme.titleMedium)
                    ?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: isSmallScreen ? 4 : 8),
            Flexible(
              child: Text(
                _getSkillDescription(widget.skill.title),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: (isSmallScreen
                        ? theme.textTheme.labelSmall
                        : theme.textTheme.bodySmall)
                    ?.copyWith(
                  color: Colors.white.withAlpha((0.9 * 255).toInt()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getSkillDescription(String skill) {
    final descriptions = {
      'Flutter': 'Cross-platform UI toolkit',
      'Dart': 'Modern programming language',
      'Firebase': 'Backend & cloud services',
      'REST APIs': 'API integration expert',
      'GetX': 'State management & routing',
      'Provider': 'Dependency injection',
      'Riverpod': 'Reactive state management',
      'Git': 'Version control & collaboration',
    };
    return descriptions[skill] ?? 'Expert level proficiency';
  }
}
