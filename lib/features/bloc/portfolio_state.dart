// ============================================================
// STATES - "What is the current status?" - UI representation
// ============================================================
// States represent the current status of your app/screen
//
// The UI rebuilds whenever a new state is emitted
// ============================================================

import 'package:equatable/equatable.dart';

import '../model/profile_model.dart';
import '../model/project_model.dart';
import '../model/skill_model.dart';
import 'portfolio_event.dart';

/// Enum to track loading status
enum PortfolioStatus { initial, loading, loaded, error }

/// The state class holds ALL data the UI needs
class PortfolioState extends Equatable {
  final PortfolioStatus status;
  final ProfileModel? profile;
  final List<SkillModel> skills;
  final List<ProjectModel> projects;
  final String? errorMessage;

  // ============================================================
  // SCROLL STATE - Which section to scroll to
  // ============================================================
  // When user clicks a menu item, we set scrollTarget
  // The UI listens for this and scrolls to that section
  // We use a unique scrollId to ensure each scroll triggers a rebuild
  // ============================================================
  final PortfolioSection? scrollTarget;
  final int scrollId; // Increments each time to ensure state change

  const PortfolioState({
    this.status = PortfolioStatus.initial,
    this.profile,
    this.skills = const [],
    this.projects = const [],
    this.errorMessage,
    this.scrollTarget,
    this.scrollId = 0,
  });

  PortfolioState copyWith({
    PortfolioStatus? status,
    ProfileModel? profile,
    List<SkillModel>? skills,
    List<ProjectModel>? projects,
    String? errorMessage,
    PortfolioSection? scrollTarget,
    int? scrollId,
  }) {
    return PortfolioState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      skills: skills ?? this.skills,
      projects: projects ?? this.projects,
      errorMessage: errorMessage ?? this.errorMessage,
      scrollTarget: scrollTarget,
      scrollId: scrollId ?? this.scrollId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        profile,
        skills,
        projects,
        errorMessage,
        scrollTarget,
        scrollId,
      ];
}
