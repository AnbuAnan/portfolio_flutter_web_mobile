import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../core/utils/responsive.dart';
import '../model/skill_model.dart';
import '../widgets/section_title.dart';
import '../widgets/skill_card.dart';
import '../widgets/three_d/skills_cube.dart';

class SkillsSection extends StatefulWidget {
  final List<SkillModel> skills;

  const SkillsSection({
    super.key,
    required this.skills,
  });

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection> {
  bool _isVisible = false;
  bool _showCube = true; // Toggle between cube and grid view

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = Responsive.isMobile(context) ? 2 : 4;
    final theme = Theme.of(context);

    return VisibilityDetector(
      key: const Key('skills-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.2 && !_isVisible) {
          setState(() => _isVisible = true);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.surface,
              theme.colorScheme.primaryContainer.withAlpha((0.1 * 255).toInt()),
            ],
          ),
        ),
        child: Column(
          children: [
            // Animated section title
            AnimatedOpacity(
              duration: const Duration(milliseconds: 600),
              opacity: _isVisible ? 1 : 0,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 600),
                offset: _isVisible ? Offset.zero : const Offset(0, 0.3),
                child: Column(
                  children: [
                    const SectionTitle(title: 'My Skills'),
                    const SizedBox(height: 16),
                    Text(
                      'Technologies I work with',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurface.withAlpha((0.7 * 255).toInt()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Toggle between Cube and Grid view
            _buildViewToggle(theme),
            const SizedBox(height: 32),

            // Show either 3D Cube or Grid based on toggle
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                );
              },
              child: _showCube
                  ? _buildSkillsCube(context)
                  : _buildSkillsGrid(crossAxisCount),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewToggle(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: theme.colorScheme.surfaceContainerHighest
            .withAlpha((0.5 * 255).toInt()),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton(
            icon: Icons.view_in_ar,
            label: '3D Cube',
            isSelected: _showCube,
            onTap: () => setState(() => _showCube = true),
            theme: theme,
          ),
          const SizedBox(width: 4),
          _buildToggleButton(
            icon: Icons.grid_view,
            label: 'Grid',
            isSelected: !_showCube,
            onTap: () => setState(() => _showCube = false),
            theme: theme,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsCube(BuildContext context) {
    return Container(
      key: const ValueKey('skills-cube'),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: SkillsCube(
        skills: widget.skills,
        onSkillTap: (skill) {
          _showSkillDetails(context, skill);
        },
      ),
    );
  }

  void _showSkillDetails(BuildContext context, SkillModel skill) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outline.withAlpha((0.3 * 255).toInt()),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Image.asset(
              skill.icon,
              width: 80,
              height: 80,
              errorBuilder: (_, __, ___) => Icon(
                Icons.code,
                size: 80,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              skill.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getSkillDescription(skill.title),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha((0.7 * 255).toInt()),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _getSkillDescription(String skill) {
    final descriptions = {
      'Flutter': 'Cross-platform UI toolkit for building beautiful apps',
      'Dart': 'Modern, object-oriented programming language',
      'Firebase': 'Backend services including auth, database, and hosting',
      'REST APIs': 'Integration with RESTful web services',
      'GetX': 'Powerful state management and routing solution',
      'Provider': 'Simple and effective dependency injection',
      'Riverpod': 'Reactive caching and data-binding framework',
      'Git': 'Version control and team collaboration',
    };
    return descriptions[skill] ?? 'Expert level proficiency in $skill';
  }

  Widget _buildSkillsGrid(int crossAxisCount) {
    return AnimationLimiter(
      key: const ValueKey('skills-grid'),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.skills.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          childAspectRatio: 1,
        ),
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 500),
            columnCount: crossAxisCount,
            child: ScaleAnimation(
              scale: 0.5,
              child: FadeInAnimation(
                child: SkillCard(
                  skill: widget.skills[index],
                  index: index,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
