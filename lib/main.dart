import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/bloc/portfolio_bloc.dart';
import 'features/bloc/portfolio_event.dart';
import 'features/view/home_view.dart';

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ============================================================
    // BlocProvider - Makes the BLoC available to all child widgets
    // ============================================================
    // Similar to ProviderScope in Riverpod
    // Any widget below this can access PortfolioBloc
    // ============================================================
    return BlocProvider(
      // Create the BLoC and immediately dispatch LoadPortfolioData event
      create: (context) => PortfolioBloc()..add(const LoadPortfolioData()),
      child: MaterialApp(
        title: 'Explore of my journey',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        themeMode: ThemeMode.system,
        home: const HomeView(),
      ),
    );
  }
}

// ============================================================
// BLOC PROVIDER EXPLAINED:
//
// BlocProvider(
//   create: (context) => PortfolioBloc()..add(LoadPortfolioData()),
//                        ↑              ↑
//                        |              |
//             Create BLoC instance    Immediately dispatch
//                                     LoadPortfolioData event
//
// The ".." is cascade notation - calls add() and returns the BLoC
// ============================================================
