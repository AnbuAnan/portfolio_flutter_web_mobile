import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/responsive.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';
import '../bloc/portfolio_state.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_nav_bar.dart';
import '../widgets/scroll_to_top.dart';
import 'about_section.dart';
import 'home_hero_section.dart';
import 'project_section.dart';
import 'skills_section.dart';
import 'tech_globe_section.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  // ============================================================
  // GLOBAL KEYS - Used to identify each section for scrolling
  // ============================================================
  // Each key is attached to a section widget
  // We use these keys to find the section's position and scroll to it
  // ============================================================
  final _homeKey = GlobalKey();
  final _skillsKey = GlobalKey();
  final _projectsKey = GlobalKey();
  final _aboutKey = GlobalKey();

  // ScrollController to control the scroll position
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ============================================================
  // SCROLL TO SECTION - Finds section by key and scrolls to it
  // ============================================================
  void _scrollToSection(PortfolioSection section) {
    GlobalKey? targetKey;

    switch (section) {
      case PortfolioSection.home:
        targetKey = _homeKey;
        break;
      case PortfolioSection.skills:
        targetKey = _skillsKey;
        break;
      case PortfolioSection.projects:
        targetKey = _projectsKey;
        break;
      case PortfolioSection.about:
        targetKey = _aboutKey;
        break;
    }

    // Get the widget's context using the key
    final context = targetKey.currentContext;
    if (context != null) {
      // Scroll to make the widget visible
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Responsive.isMobile(context) ? const AppDrawer() : null,
      appBar: const AppNavBar(),
      // ============================================================
      // BlocListener - Listens for state changes WITHOUT rebuilding
      // ============================================================
      // Use BlocListener for side effects (scroll, navigation, snackbar)
      // Use BlocBuilder for building UI based on state
      //
      // BlocListener only triggers when listenWhen returns true
      // Here we listen only when scrollTarget changes
      // ============================================================
      body: BlocListener<PortfolioBloc, PortfolioState>(
        listenWhen: (previous, current) =>
            current.scrollTarget != null &&
            previous.scrollId != current.scrollId,
        listener: (context, state) {
          if (state.scrollTarget != null) {
            _scrollToSection(state.scrollTarget!);
          }
        },
        child: BlocBuilder<PortfolioBloc, PortfolioState>(
          builder: (context, state) {
            switch (state.status) {
              case PortfolioStatus.initial:
              case PortfolioStatus.loading:
                return const Center(child: CircularProgressIndicator());

              case PortfolioStatus.error:
                return Center(
                  child: Text('Error: ${state.errorMessage}'),
                );

              case PortfolioStatus.loaded:
                return SingleChildScrollView(
                  controller: _scrollController,
                  child: Column(
                    children: [
                      // ============================================================
                      // Each section has a key attached for scroll targeting
                      // ============================================================
                      Container(
                        key: _homeKey,
                        child: HomeHeroSection(profile: state.profile!),
                      ),
                      Container(
                        key: _skillsKey,
                        child: SkillsSection(skills: state.skills),
                      ),
                      Container(
                        key: _projectsKey,
                        child: ProjectsSection(projects: state.projects),
                      ),
                      Container(
                        key: _aboutKey,
                        child: AboutSection(profile: state.profile!),
                      ),
                      // Tech Globe section
                      const TechGlobeSection(),
                      const AppFooter(),
                    ],
                  ),
                );
            }
          },
        ),
      ),
      floatingActionButton: const ScrollToTopFab(),
    );
  }
}

// ============================================================
// BlocListener vs BlocBuilder:
//
// BlocBuilder  → Rebuilds UI when state changes
//                Use for: displaying data, showing loading spinner
//
// BlocListener → Runs code when state changes (no rebuild)
//                Use for: navigation, scroll, snackbar, dialogs
//
// BlocConsumer → Both listener and builder combined
// ============================================================
