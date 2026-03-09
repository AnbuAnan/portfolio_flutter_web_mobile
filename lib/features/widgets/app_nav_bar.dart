import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/responsive.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';

class AppNavBar extends StatelessWidget implements PreferredSizeWidget {
  const AppNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return AppBar(
      title: const Text('ANAND G'),
      centerTitle: isMobile,
      automaticallyImplyLeading: isMobile,
      actions: isMobile
          ? null
          : [
              // ============================================================
              // Each button dispatches a ScrollToSection event
              // ============================================================
              // context.read<BLoC>() - Gets the BLoC without listening
              // .add(Event) - Dispatches the event to BLoC
              // ============================================================
              TextButton(
                onPressed: () => context
                    .read<PortfolioBloc>()
                    .add(const ScrollToSection(PortfolioSection.home)),
                child: const Text('Home'),
              ),
              TextButton(
                onPressed: () => context
                    .read<PortfolioBloc>()
                    .add(const ScrollToSection(PortfolioSection.skills)),
                child: const Text('Skills'),
              ),
              TextButton(
                onPressed: () => context
                    .read<PortfolioBloc>()
                    .add(const ScrollToSection(PortfolioSection.projects)),
                child: const Text('Projects'),
              ),
              TextButton(
                onPressed: () => context
                    .read<PortfolioBloc>()
                    .add(const ScrollToSection(PortfolioSection.about)),
                child: const Text('About'),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => context
                    .read<PortfolioBloc>()
                    .add(const ScrollToSection(PortfolioSection.about)),
                child: const Text('Contact Me'),
              ),
              const SizedBox(width: 16),
            ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// ============================================================
// context.read vs context.watch:
//
// context.read<Bloc>()  → Gets BLoC once (use in callbacks/onPressed)
// context.watch<Bloc>() → Listens and rebuilds (use in build method)
//
// NEVER use context.watch in callbacks - causes unnecessary rebuilds
// ============================================================
