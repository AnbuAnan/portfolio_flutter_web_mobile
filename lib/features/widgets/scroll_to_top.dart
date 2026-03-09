import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';

class ScrollToTopFab extends StatelessWidget {
  const ScrollToTopFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      // ============================================================
      // Dispatch ScrollToTop event when FAB is pressed
      // ============================================================
      // The BLoC will emit a state with scrollTarget = home
      // The BlocListener in HomeView will handle the actual scroll
      // ============================================================
      onPressed: () {
        context.read<PortfolioBloc>().add(const ScrollToTop());
      },
      tooltip: 'Scroll to top',
      child: const Icon(Icons.keyboard_arrow_up),
    );
  }
}
