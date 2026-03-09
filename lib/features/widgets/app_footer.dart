import 'package:flutter/material.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final year = DateTime.now().year;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.colorScheme.surface,
            theme.colorScheme.primaryContainer.withAlpha((0.2 * 255).toInt()),
          ],
        ),
      ),
      child: Column(
        children: [
          // Divider with gradient
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  theme.colorScheme.primary.withAlpha((0.5 * 255).toInt()),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Logo/Name
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                theme.colorScheme.primary,
                theme.colorScheme.secondary,
              ],
            ).createShader(bounds),
            child: Text(
              'ANAND G',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Flutter Developer | Mobile App Expert',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha((0.7 * 255).toInt()),
            ),
          ),
          const SizedBox(height: 24),
          // Tech stack icons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TechIcon(icon: Icons.flutter_dash, label: 'Flutter'),
              _TechIcon(icon: Icons.code, label: 'Dart'),
              _TechIcon(icon: Icons.local_fire_department, label: 'Firebase'),
              _TechIcon(icon: Icons.api, label: 'APIs'),
            ],
          ),
          const SizedBox(height: 32),
          // Copyright
          Text(
            '© $year ANAND G. Built with Flutter & ❤️',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha((0.5 * 255).toInt()),
            ),
          ),
        ],
      ),
    );
  }
}

class _TechIcon extends StatefulWidget {
  final IconData icon;
  final String label;

  const _TechIcon({required this.icon, required this.label});

  @override
  State<_TechIcon> createState() => _TechIconState();
}

class _TechIconState extends State<_TechIcon> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _isHovered
              ? theme.colorScheme.primary.withAlpha((0.1 * 255).toInt())
              : Colors.transparent,
        ),
        child: Tooltip(
          message: widget.label,
          child: Icon(
            widget.icon,
            size: 24,
            color: _isHovered
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withAlpha((0.5 * 255).toInt()),
          ),
        ),
      ),
    );
  }
}
