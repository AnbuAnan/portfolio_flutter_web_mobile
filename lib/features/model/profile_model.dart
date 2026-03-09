/// Profile model - Holds your personal information
class ProfileModel {
  final String name;
  final String title;
  final String tagline;
  final String about;
  final String currentStatus;
  final String email;
  final String github;
  final String linkedin;
  final int yearsOfExperience;

  const ProfileModel({
    required this.name,
    required this.title,
    required this.tagline,
    required this.about,
    required this.currentStatus,
    required this.email,
    required this.github,
    required this.linkedin,
    required this.yearsOfExperience,
  });

  /// ANAND G's profile data
  static ProfileModel anandProfile() => const ProfileModel(
        name: 'ANAND G',
        title: 'Flutter Developer',
        tagline: 'Passionate Flutter Developer',
        about:
            'I am a Flutter developer with 2 years of experience specializing in '
            'building cross-platform mobile applications with state management '
            'solutions like GetX, Riverpod, and Provider. I also integrate REST APIs '
            'and work with Kafka for real-time data streaming.',
        currentStatus: 'Open to opportunities',
        email: 'anandg@example.com', // Update with your real email
        github: 'anandg', // Update with your GitHub username
        linkedin: 'anandg', // Update with your LinkedIn username
        yearsOfExperience: 2,
      );
}
