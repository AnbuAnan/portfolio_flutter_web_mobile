import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    'ANAND G',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            // ============================================================
            // MENU ITEMS - Each dispatches ScrollToSection event
            // ============================================================
            // 1. Close the drawer first
            // 2. Then dispatch the scroll event
            // ============================================================
            _DrawerMenuItem(
              icon: Icons.home,
              title: 'Home',
              onTap: () {
                Navigator.pop(context); // Close drawer
                context
                    .read<PortfolioBloc>()
                    .add(const ScrollToSection(PortfolioSection.home));
              },
            ),
            _DrawerMenuItem(
              icon: Icons.build,
              title: 'Skills',
              onTap: () {
                Navigator.pop(context);
                context
                    .read<PortfolioBloc>()
                    .add(const ScrollToSection(PortfolioSection.skills));
              },
            ),
            _DrawerMenuItem(
              icon: Icons.work,
              title: 'Projects',
              onTap: () {
                Navigator.pop(context);
                context
                    .read<PortfolioBloc>()
                    .add(const ScrollToSection(PortfolioSection.projects));
              },
            ),
            _DrawerMenuItem(
              icon: Icons.person,
              title: 'About',
              onTap: () {
                Navigator.pop(context);
                context
                    .read<PortfolioBloc>()
                    .add(const ScrollToSection(PortfolioSection.about));
              },
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    context
                        .read<PortfolioBloc>()
                        .add(const ScrollToSection(PortfolioSection.about));
                  },
                  child: const Text('Contact Me'),
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Built with Flutter',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable drawer menu item widget
class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DrawerMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }
}
