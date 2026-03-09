import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../model/profile_model.dart';

class SocialIconsRow extends StatelessWidget {
  final ProfileModel profile;

  const SocialIconsRow({
    super.key,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SocialIconButton(
          icon: Icons.email_outlined,
          tooltip: 'Email',
          onTap: () => _launchUrl('mailto:${profile.email}'),
        ),
        const SizedBox(width: 16),
        _SocialIconButton(
          icon: Icons.code,
          tooltip: 'GitHub',
          onTap: () => _launchUrl('https://github.com/${profile.github}'),
        ),
        const SizedBox(width: 16),
        _SocialIconButton(
          icon: Icons.work_outline,
          tooltip: 'LinkedIn',
          onTap: () => _launchUrl('https://linkedin.com/in/${profile.linkedin}'),
        ),
      ],
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _SocialIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _SocialIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 24),
        ),
      ),
    );
  }
}
