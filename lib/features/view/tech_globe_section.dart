import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../widgets/section_title.dart';
import '../widgets/three_d/tech_globe.dart';

/// Section displaying the 3D Tech Globe with orbiting icons
class TechGlobeSection extends StatefulWidget {
  const TechGlobeSection({super.key});

  @override
  State<TechGlobeSection> createState() => _TechGlobeSectionState();
}

class _TechGlobeSectionState extends State<TechGlobeSection> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return VisibilityDetector(
      key: const Key('tech-globe-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.2 && !_isVisible) {
          setState(() => _isVisible = true);
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.surface,
              theme.colorScheme.primaryContainer.withAlpha((0.05 * 255).toInt()),
              theme.colorScheme.surface,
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
                    const SectionTitle(title: 'Global Reach'),
                    const SizedBox(height: 16),
                    Text(
                      'Building apps for users worldwide',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withAlpha((0.7 * 255).toInt()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 48),

            // 3D Globe with orbiting tech icons
            AnimatedOpacity(
              duration: const Duration(milliseconds: 800),
              opacity: _isVisible ? 1 : 0,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 800),
                scale: _isVisible ? 1 : 0.8,
                curve: Curves.elasticOut,
                child: const TechGlobe(),
              ),
            ),
            const SizedBox(height: 32),

            // Description
            AnimatedOpacity(
              duration: const Duration(milliseconds: 600),
              opacity: _isVisible ? 1 : 0,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Text(
                  'Leveraging cutting-edge technologies to create seamless '
                  'cross-platform experiences that reach users across the globe.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface
                        .withAlpha((0.6 * 255).toInt()),
                    height: 1.6,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
