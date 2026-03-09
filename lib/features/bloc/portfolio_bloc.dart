// ============================================================
// BLOC - "Business Logic Component" - The Brain
// ============================================================
// BLoC receives EVENTS and emits STATES
//
//   Event (input) --> [ BLoC ] --> State (output)
//
// ============================================================

import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/profile_model.dart';
import '../model/project_model.dart';
import '../model/skill_model.dart';
import 'portfolio_event.dart';
import 'portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  PortfolioBloc() : super(const PortfolioState()) {
    // Register event handlers
    on<LoadPortfolioData>(_onLoadPortfolioData);
    on<ScrollToSection>(_onScrollToSection);
    on<ScrollToTop>(_onScrollToTop);
  }

  // ============================================================
  // HANDLER: Load Portfolio Data
  // ============================================================
  Future<void> _onLoadPortfolioData(
    LoadPortfolioData event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(state.copyWith(status: PortfolioStatus.loading));

    try {
      await Future.delayed(const Duration(milliseconds: 300));

      final profile = ProfileModel.anandProfile();
      final skills = SkillModel.anandSkills();
      final projects = ProjectModel.anandProjects();

      emit(state.copyWith(
        status: PortfolioStatus.loaded,
        profile: profile,
        skills: skills,
        projects: projects,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PortfolioStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // ============================================================
  // HANDLER: Scroll to Section
  // ============================================================
  // When user clicks menu item, emit state with scrollTarget
  // The UI (BlocListener) will handle the actual scrolling
  // ============================================================
  void _onScrollToSection(
    ScrollToSection event,
    Emitter<PortfolioState> emit,
  ) {
    emit(state.copyWith(
      scrollTarget: event.section,
      scrollId: state.scrollId + 1, // Increment to trigger state change
    ));
  }

  // ============================================================
  // HANDLER: Scroll to Top
  // ============================================================
  void _onScrollToTop(
    ScrollToTop event,
    Emitter<PortfolioState> emit,
  ) {
    emit(state.copyWith(
      scrollTarget: PortfolioSection.home,
      scrollId: state.scrollId + 1,
    ));
  }
}

// ============================================================
// WHY scrollId?
// ============================================================
// Equatable compares props to decide if state changed
// If user clicks "Skills" twice, scrollTarget is same both times
// Without scrollId, second click wouldn't trigger a rebuild
// scrollId ensures every click is treated as a new state
// ============================================================
