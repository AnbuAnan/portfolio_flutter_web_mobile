import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../core/utils/responsive.dart';
import '../model/profile_model.dart';
import '../widgets/section_title.dart';
import '../widgets/social_icons_row.dart';

class AboutSection extends StatefulWidget {
  final ProfileModel profile;

  const AboutSection({
    super.key,
    required this.profile,
  });

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = Responsive.isMobile(context);

    return VisibilityDetector(
      key: const Key('about-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.2 && !_isVisible) {
          setState(() => _isVisible = true);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.surface,
              theme.colorScheme.primaryContainer.withAlpha((0.1 * 255).toInt()),
            ],
          ),
        ),
        child: isMobile
            ? _buildMobileLayout(context)
            : _buildDesktopLayout(context),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Animated profile image
        Expanded(
          flex: 4,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 600),
            opacity: _isVisible ? 1 : 0,
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 600),
              offset: _isVisible ? Offset.zero : const Offset(-0.3, 0),
              child: _buildProfileImage(context),
            ),
          ),
        ),
        const SizedBox(width: 60),
        // Content
        Expanded(
          flex: 6,
          child: _buildContent(context),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      children: [
        AnimatedOpacity(
          duration: const Duration(milliseconds: 600),
          opacity: _isVisible ? 1 : 0,
          child: _buildProfileImage(context),
        ),
        const SizedBox(height: 40),
        _buildContent(context),
      ],
    );
  }

  Widget _buildProfileImage(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withAlpha((0.3 * 255).toInt()),
              blurRadius: 40,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Animated ring
            TweenAnimationBuilder<double>(
              duration: const Duration(seconds: 3),
              tween: Tween(begin: 0, end: 1),
              builder: (context, value, child) {
                return Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.primary.withAlpha((0.3 * 255).toInt()),
                      width: 2,
                    ),
                  ),
                );
              },
            ),
            // Profile image
            CircleAvatar(
              radius: 100,
              backgroundColor: theme.colorScheme.primaryContainer,
              backgroundImage: const AssetImage('assets/profile.png'),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 800),
      opacity: _isVisible ? 1 : 0,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 600),
        offset: _isVisible ? Offset.zero : const Offset(0.3, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(title: 'About Me'),
            const SizedBox(height: 24),
            Text(
              widget.profile.about,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.8,
                color: theme.colorScheme.onSurface.withAlpha((0.8 * 255).toInt()),
              ),
            ),
            const SizedBox(height: 24),
            // Status badge
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary.withAlpha((0.1 * 255).toInt()),
                    theme.colorScheme.secondary.withAlpha((0.1 * 255).toInt()),
                  ],
                ),
                border: Border.all(
                  color: theme.colorScheme.primary.withAlpha((0.3 * 255).toInt()),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.green,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withAlpha((0.5 * 255).toInt()),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    widget.profile.currentStatus,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Social links
            Text(
              'Connect with me',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SocialIconsRow(profile: widget.profile),
          ],
        ),
      ),
    );
  }
}
