// ============================================================
// EVENTS - "What happened?" - User actions or triggers
// ============================================================
// Events are like messages that tell the BLoC "something happened"
//
// Example: User opened the app -> LoadPortfolioData event
//          User clicked "Skills" menu -> ScrollToSection event
//
// Think of Events as INPUTS to your BLoC
// ============================================================

import 'package:equatable/equatable.dart';

/// Base class for all portfolio events
abstract class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

/// Event: Load all portfolio data (skills, projects, profile)
class LoadPortfolioData extends PortfolioEvent {
  const LoadPortfolioData();
}

// ============================================================
// NAVIGATION EVENTS - For scrolling to sections
// ============================================================

/// Enum for different sections in the portfolio
enum PortfolioSection { home, skills, projects, about }

/// Event: Scroll to a specific section
class ScrollToSection extends PortfolioEvent {
  final PortfolioSection section;

  const ScrollToSection(this.section);

  @override
  List<Object?> get props => [section];
}

/// Event: Scroll to top of the page
class ScrollToTop extends PortfolioEvent {
  const ScrollToTop();
}
