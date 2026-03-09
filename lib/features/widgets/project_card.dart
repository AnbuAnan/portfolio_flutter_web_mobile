import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vm;
import 'package:flutter/services.dart';

import '../model/project_model.dart';

/// Enhanced Project Card with 3D tilt, shimmer, and premium interactions
class ProjectCard extends StatefulWidget {
  final ProjectModel project;
  final int index;
  final bool isActive;

  const ProjectCard({
    super.key,
    required this.project,
    this.index = 0,
    this.isActive = false,
  });

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard>
    with TickerProviderStateMixin {
  bool _isHovered = false;
  Offset _mousePosition = Offset.zero;

  late AnimationController _scaleController;
  late AnimationController _shimmerController;
  late AnimationController _imageRevealController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutCubic),
    );

    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _imageRevealController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    if (widget.isActive) {
      _imageRevealController.forward();
    }
  }

  @override
  void didUpdateWidget(ProjectCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _imageRevealController.forward();
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _shimmerController.dispose();
    _imageRevealController.dispose();
    super.dispose();
  }

  void _onHover(PointerEvent event, BoxConstraints constraints) {
    final dx = (event.localPosition.dx / constraints.maxWidth) - 0.5;
    final dy = (event.localPosition.dy / constraints.maxHeight) - 0.5;
    setState(() => _mousePosition = Offset(dx, dy));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return LayoutBuilder(
      builder: (context, constraints) {
        return MouseRegion(
          onEnter: (_) {
            setState(() => _isHovered = true);
            _scaleController.forward();
            _shimmerController.repeat();
          },
          onExit: (_) {
            setState(() {
              _isHovered = false;
              _mousePosition = Offset.zero;
            });
            _scaleController.reverse();
            _shimmerController.stop();
            _shimmerController.reset();
          },
          onHover: (event) => _onHover(event, constraints),
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _showProjectDetails(context);
            },
            onLongPress: () {
              HapticFeedback.mediumImpact();
              _showProjectDetails(context);
            },
            child: AnimatedBuilder(
              animation: Listenable.merge([_scaleAnimation, _shimmerController]),
              builder: (context, child) {
                // Calculate 3D tilt based on mouse position
                final rotateX = _isHovered ? _mousePosition.dy * 0.1 : 0.0;
                final rotateY = _isHovered ? -_mousePosition.dx * 0.1 : 0.0;

                final scale = _scaleAnimation.value;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(rotateX)
                    ..rotateY(rotateY)
                    ..scaleByVector3(vm.Vector3(scale, scale, scale)),
                  child: child,
                );
              },
              child: Container(
                margin: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 40,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.surface,
                      theme.colorScheme.surface.withAlpha((0.95 * 255).toInt()),
                    ],
                  ),
                  border: Border.all(
                    color: _isHovered
                        ? theme.colorScheme.primary.withAlpha((0.6 * 255).toInt())
                        : theme.colorScheme.outline.withAlpha((0.1 * 255).toInt()),
                    width: _isHovered ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _isHovered
                          ? theme.colorScheme.primary.withAlpha((0.25 * 255).toInt())
                          : Colors.black.withAlpha((0.1 * 255).toInt()),
                      blurRadius: _isHovered ? 40 : 20,
                      offset: Offset(0, _isHovered ? 20 : 10),
                      spreadRadius: _isHovered ? 5 : 0,
                    ),
                    if (_isHovered)
                      BoxShadow(
                        color: theme.colorScheme.primary.withAlpha((0.1 * 255).toInt()),
                        blurRadius: 60,
                        spreadRadius: 10,
                      ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      // Main content
                      isMobile
                          ? _buildMobileLayout(context)
                          : _buildDesktopLayout(context),

                      // Shimmer overlay
                      if (_isHovered) _buildShimmerOverlay(theme),

                      // Active indicator
                      if (widget.isActive) _buildActiveIndicator(theme),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerOverlay(ThemeData theme) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _shimmerController,
        builder: (context, child) {
          return IgnorePointer(
            child: ShaderMask(
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment(-1.0 + _shimmerController.value * 3, -0.5),
                  end: Alignment(-0.5 + _shimmerController.value * 3, 0.5),
                  colors: [
                    Colors.transparent,
                    Colors.white.withAlpha((0.1 * 255).toInt()),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ).createShader(bounds);
              },
              blendMode: BlendMode.srcATop,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveIndicator(ThemeData theme) {
    return Positioned(
      top: 16,
      right: 16,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 500),
        curve: Curves.elasticOut,
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withAlpha((0.4 * 255).toInt()),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.visibility,
                    size: 14,
                    color: theme.colorScheme.onPrimary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Viewing',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: _buildImageSection(context),
        ),
        Expanded(
          flex: 5,
          child: _buildDetailsSection(context, isMobile: false, isSmallScreen: false),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    final imageHeight = isSmallScreen ? screenHeight * 0.22 : screenHeight * 0.28;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: imageHeight,
            width: double.infinity,
            child: _buildImageSection(context),
          ),
          _buildDetailsSection(context, isMobile: true, isSmallScreen: isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildImageSection(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _imageRevealController,
      builder: (context, child) {
        return ClipRect(
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 0.5 + _imageRevealController.value * 0.5,
            child: child,
          ),
        );
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Project Image with parallax effect
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: Matrix4.identity()
              ..translateByVector3(vm.Vector3(
                _isHovered ? -_mousePosition.dx * 10 : 0.0,
                _isHovered ? -_mousePosition.dy * 10 : 0.0,
                0.0,
              )),
            child: Image.asset(
              widget.project.images.isNotEmpty
                  ? widget.project.images.first
                  : 'assets/projects/placeholder.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: theme.colorScheme.primaryContainer,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.image_outlined,
                        size: 60,
                        color: theme.colorScheme.primary.withAlpha((0.5 * 255).toInt()),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Preview',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary.withAlpha((0.5 * 255).toInt()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  theme.colorScheme.primary.withAlpha((0.4 * 255).toInt()),
                ],
              ),
            ),
          ),

          // Tech stack badges with stagger animation
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.project.technologies.take(4).toList().asMap().entries.map(
                (entry) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 300 + entry.key * 100),
                    curve: Curves.easeOutBack,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: widget.isActive ? value : 1.0,
                        child: Opacity(
                          opacity: value.clamp(0.0, 1.0),
                          child: _TechBadge(
                            label: entry.value,
                            isHovered: _isHovered,
                            index: entry.key,
                          ),
                        ),
                      );
                    },
                  );
                },
              ).toList(),
            ),
          ),

          // Image zoom indicator on hover
          if (_isHovered)
            Positioned(
              top: 16,
              left: 16,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 200),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha((0.5 * 255).toInt()),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.zoom_in,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailsSection(BuildContext context, {bool isMobile = false, bool isSmallScreen = false}) {
    final theme = Theme.of(context);
    final padding = isMobile
        ? EdgeInsets.all(isSmallScreen ? 16 : 20)
        : const EdgeInsets.all(24);
    final responsibilitiesToShow = isSmallScreen ? 2 : 3;
    final descriptionMaxLines = isSmallScreen ? 2 : 3;

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: isMobile ? MainAxisSize.min : MainAxisSize.max,
        children: [
          // Project number with animation
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: theme.textTheme.bodySmall!.copyWith(
              color: _isHovered
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withAlpha((0.5 * 255).toInt()),
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: _isHovered ? 30 : 20,
                  height: 2,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(1),
                    color: _isHovered
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                  ),
                ),
                Text('PROJECT 0${widget.index + 1}'),
              ],
            ),
          ),
          SizedBox(height: isSmallScreen ? 8 : 12),

          // Title with animated underline
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.project.title,
                style: (isMobile && isSmallScreen
                        ? theme.textTheme.titleMedium
                        : theme.textTheme.headlineSmall)
                    ?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                height: 3,
                width: _isHovered ? 80 : 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                  ),
                  boxShadow: _isHovered
                      ? [
                          BoxShadow(
                            color: theme.colorScheme.primary.withAlpha((0.5 * 255).toInt()),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 10 : 16),

          // Description
          Text(
            widget.project.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha((0.7 * 255).toInt()),
              height: 1.5,
            ),
            maxLines: descriptionMaxLines,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: isSmallScreen ? 12 : 20),

          // Responsibilities with animated bullets
          ...widget.project.responsibilities
              .take(responsibilitiesToShow)
              .toList()
              .asMap()
              .entries
              .map((entry) => _buildResponsibilityItem(
                    entry.value,
                    entry.key,
                    theme,
                    isSmallScreen,
                  )),
          SizedBox(height: isSmallScreen ? 12 : 20),

          // Enhanced view button
          _buildViewButton(theme, isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildResponsibilityItem(String text, int index, ThemeData theme, bool isSmallScreen) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + index * 100),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: widget.isActive ? value : 1.0,
          child: Transform.translate(
            offset: Offset(widget.isActive ? (1 - value) * 20 : 0, 0),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: isSmallScreen ? 6 : 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(top: 6),
              width: _isHovered ? 10 : 8,
              height: _isHovered ? 10 : 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _isHovered
                    ? LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.secondary,
                        ],
                      )
                    : null,
                color: _isHovered ? null : theme.colorScheme.outline,
                boxShadow: _isHovered
                    ? [
                        BoxShadow(
                          color: theme.colorScheme.primary.withAlpha((0.5 * 255).toInt()),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha((0.8 * 255).toInt()),
                ),
                maxLines: isSmallScreen ? 1 : 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewButton(ThemeData theme, bool isSmallScreen) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          _showProjectDetails(context);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 20 : 28,
            vertical: isSmallScreen ? 10 : 14,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: _isHovered
                ? LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                  )
                : null,
            border: Border.all(
              color: _isHovered
                  ? Colors.transparent
                  : theme.colorScheme.primary,
              width: 2,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withAlpha((0.4 * 255).toInt()),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: theme.textTheme.labelLarge!.copyWith(
                  color: _isHovered
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
                child: const Text('View Details'),
              ),
              const SizedBox(width: 8),
              AnimatedRotation(
                duration: const Duration(milliseconds: 200),
                turns: _isHovered ? 0.125 : 0,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: _isHovered
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProjectDetails(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withAlpha((0.3 * 255).toInt()),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(24),
                  children: [
                    // Project Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.asset(
                          widget.project.images.isNotEmpty
                              ? widget.project.images.first
                              : 'assets/projects/placeholder.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: theme.colorScheme.primaryContainer,
                            child: Icon(
                              Icons.image,
                              size: 60,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Title
                    Text(
                      widget.project.title,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Technologies
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.project.technologies
                          .map((tech) => Chip(
                                label: Text(tech),
                                backgroundColor: theme.colorScheme.primaryContainer,
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 24),

                    // Description
                    Text(
                      'Description',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.project.description,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurface.withAlpha((0.8 * 255).toInt()),
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Responsibilities
                    Text(
                      'Key Responsibilities',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...widget.project.responsibilities.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 8),
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Enhanced glassmorphism tech badge with hover animation
class _TechBadge extends StatefulWidget {
  final String label;
  final bool isHovered;
  final int index;

  const _TechBadge({
    required this.label,
    required this.isHovered,
    required this.index,
  });

  @override
  State<_TechBadge> createState() => _TechBadgeState();
}

class _TechBadgeState extends State<_TechBadge> with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  bool _isBadgeHovered = false;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MouseRegion(
      onEnter: (_) {
        setState(() => _isBadgeHovered = true);
        _glowController.repeat(reverse: true);
      },
      onExit: (_) {
        setState(() => _isBadgeHovered = false);
        _glowController.stop();
        _glowController.reset();
      },
      child: AnimatedBuilder(
        animation: _glowController,
        builder: (context, child) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: _isBadgeHovered
                  ? Colors.white.withAlpha((0.35 * 255).toInt())
                  : widget.isHovered
                      ? Colors.white.withAlpha((0.25 * 255).toInt())
                      : Colors.white.withAlpha((0.15 * 255).toInt()),
              border: Border.all(
                color: _isBadgeHovered
                    ? Colors.white.withAlpha((0.6 * 255).toInt())
                    : Colors.white.withAlpha((0.3 * 255).toInt()),
                width: _isBadgeHovered ? 1.5 : 1,
              ),
              boxShadow: _isBadgeHovered
                  ? [
                      BoxShadow(
                        color: theme.colorScheme.primary.withAlpha(
                          ((0.3 + _glowController.value * 0.2) * 255).toInt(),
                        ),
                        blurRadius: 12 + _glowController.value * 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isBadgeHovered)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: Icon(
                      Icons.code,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: _isBadgeHovered ? FontWeight.w600 : FontWeight.w500,
                    shadows: [
                      Shadow(
                        color: Colors.black.withAlpha((0.3 * 255).toInt()),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
