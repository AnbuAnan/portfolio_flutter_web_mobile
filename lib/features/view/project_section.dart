import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../core/utils/responsive.dart';
import '../model/project_model.dart';
import '../widgets/project_card.dart';
import '../widgets/section_title.dart';

class ProjectsSection extends StatefulWidget {
  final List<ProjectModel> projects;

  const ProjectsSection({
    super.key,
    required this.projects,
  });

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection>
    with TickerProviderStateMixin {
  bool _isVisible = false;
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _autoScrollTimer;
  bool _isAutoScrolling = true;

  late AnimationController _pulseController;
  late AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_isAutoScrolling && mounted && _pageController.hasClients) {
        final nextPage = (_currentPage + 1) % widget.projects.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  void _pauseAutoScroll() {
    setState(() => _isAutoScrolling = false);
    _autoScrollTimer?.cancel();
    // Resume after 10 seconds of inactivity
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() => _isAutoScrolling = true);
        _startAutoScroll();
      }
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    _pulseController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    HapticFeedback.selectionClick();
    _pauseAutoScroll();
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  void _nextPage() {
    if (_currentPage < widget.projects.length - 1) {
      _goToPage(_currentPage + 1);
    } else {
      // Bounce effect at end
      _bounceController.forward().then((_) => _bounceController.reverse());
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _goToPage(_currentPage - 1);
    } else {
      _bounceController.forward().then((_) => _bounceController.reverse());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = Responsive.isMobile(context);

    return VisibilityDetector(
      key: const Key('projects-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1 && !_isVisible) {
          setState(() => _isVisible = true);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 80),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primaryContainer.withAlpha((0.1 * 255).toInt()),
              theme.colorScheme.surface,
              theme.colorScheme.secondaryContainer.withAlpha((0.1 * 255).toInt()),
            ],
          ),
        ),
        child: Column(
          children: [
            // Section header with animated elements
            _buildHeader(theme),
            const SizedBox(height: 48),

            // Project carousel
            _buildCarousel(theme, isMobile),
            const SizedBox(height: 32),

            // Enhanced navigation controls
            _buildNavigationControls(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 600),
      opacity: _isVisible ? 1 : 0,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 600),
        offset: _isVisible ? Offset.zero : const Offset(0, 0.3),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SectionTitle(title: 'Featured Projects'),
              const SizedBox(height: 16),
              Text(
                'Some of my recent work',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha((0.7 * 255).toInt()),
                ),
              ),
              const SizedBox(height: 12),
              // Project counter badge
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary.withAlpha((0.1 * 255).toInt()),
                          theme.colorScheme.secondary.withAlpha((0.1 * 255).toInt()),
                        ],
                      ),
                      border: Border.all(
                        color: theme.colorScheme.primary.withAlpha(
                          ((0.2 + _pulseController.value * 0.1) * 255).toInt(),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.folder_special,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.projects.length} Projects',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCarousel(ThemeData theme, bool isMobile) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 800),
      opacity: _isVisible ? 1 : 0,
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          _pauseAutoScroll();
          if (details.primaryVelocity! < 0) {
            _nextPage();
          } else if (details.primaryVelocity! > 0) {
            _previousPage();
          }
        },
        child: SizedBox(
          height: isMobile ? 520 : 500,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.projects.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
              HapticFeedback.selectionClick();
            },
            itemBuilder: (context, index) {
              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  double value = 1.0;
                  if (_pageController.position.haveDimensions) {
                    value = (_pageController.page ?? 0) - index;
                    value = (1 - (value.abs() * 0.2)).clamp(0.8, 1.0);
                  }

                  // Calculate 3D rotation effect
                  double rotationY = 0.0;
                  if (_pageController.position.haveDimensions) {
                    rotationY = ((_pageController.page ?? 0) - index) * 0.05;
                  }

                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(rotationY),
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 300),
                      scale: value,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: value,
                        child: ProjectCard(
                          project: widget.projects[index],
                          index: index,
                          isActive: _currentPage == index,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationControls(ThemeData theme) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 600),
      opacity: _isVisible ? 1 : 0,
      child: Column(
        children: [
          // Navigation buttons and indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Previous button
              _buildNavButton(
                icon: Icons.arrow_back_ios_rounded,
                onTap: _previousPage,
                isEnabled: _currentPage > 0,
                theme: theme,
              ),
              const SizedBox(width: 24),

              // Enhanced dot indicators
              ...List.generate(
                widget.projects.length,
                (index) => _buildDotIndicator(index, theme),
              ),

              const SizedBox(width: 24),

              // Next button
              _buildNavButton(
                icon: Icons.arrow_forward_ios_rounded,
                onTap: _nextPage,
                isEnabled: _currentPage < widget.projects.length - 1,
                theme: theme,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Auto-scroll indicator
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: _isAutoScrolling ? 1.0 : 0.5,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _isAutoScrolling = !_isAutoScrolling);
                if (_isAutoScrolling) {
                  _startAutoScroll();
                } else {
                  _autoScrollTimer?.cancel();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: theme.colorScheme.surfaceContainerHighest.withAlpha((0.5 * 255).toInt()),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedRotation(
                      duration: const Duration(milliseconds: 300),
                      turns: _isAutoScrolling ? 1 : 0,
                      child: Icon(
                        _isAutoScrolling ? Icons.pause_circle : Icons.play_circle,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _isAutoScrolling ? 'Auto-scroll ON' : 'Auto-scroll OFF',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withAlpha((0.6 * 255).toInt()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isEnabled,
    required ThemeData theme,
  }) {
    return AnimatedBuilder(
      animation: _bounceController,
      builder: (context, child) {
        final bounce = isEnabled ? 0.0 : _bounceController.value * 5;
        return Transform.translate(
          offset: Offset(icon == Icons.arrow_back_ios_rounded ? -bounce : bounce, 0),
          child: child,
        );
      },
      child: GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isEnabled
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surfaceContainerHighest,
              boxShadow: isEnabled
                  ? [
                      BoxShadow(
                        color: theme.colorScheme.primary.withAlpha((0.3 * 255).toInt()),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              size: 20,
              color: isEnabled
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.outline,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDotIndicator(int index, ThemeData theme) {
    final isActive = _currentPage == index;

    return GestureDetector(
      onTap: () => _goToPage(index),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 40 : 12,
          height: 12,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: isActive
                ? LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                  )
                : null,
            color: isActive ? null : theme.colorScheme.outline.withAlpha((0.3 * 255).toInt()),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withAlpha((0.4 * 255).toInt()),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: isActive
              ? Center(
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
