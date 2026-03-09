class ProjectModel {
  final String title;
  final String description;
  final List<String> images;
  final List<String> responsibilities;
  final List<String> technologies;

  const ProjectModel({
    required this.title,
    required this.description,
    required this.images,
    required this.responsibilities,
    required this.technologies,
  });

  /// ANAND G's projects (placeholder - update with your real projects)
  static List<ProjectModel> anandProjects() => const [
        ProjectModel(
          title: 'E-Commerce App',
          description:
              'A full-featured e-commerce mobile application with product catalog, '
              'cart management, secure payments, and order tracking.',
          images: [
            'assets/projects/ecommerce1.png',
          ],
          responsibilities: [
            'Built complete UI with Flutter',
            'Implemented GetX state management',
            'Integrated REST APIs for product data',
            'Added Firebase push notifications',
          ],
          technologies: ['Flutter', 'GetX', 'REST API', 'Firebase'],
        ),
        ProjectModel(
          title: 'Chat Application',
          description:
              'Real-time messaging app with one-on-one and group chat features, '
              'media sharing, and push notifications.',
          images: [
            'assets/projects/chat1.png',
          ],
          responsibilities: [
            'Designed chat UI and message bubbles',
            'Implemented real-time messaging with Kafka',
            'Added media upload functionality',
            'Integrated push notifications',
          ],
          technologies: ['Flutter', 'Riverpod', 'Kafka', 'Firebase'],
        ),
        ProjectModel(
          title: 'Task Management App',
          description:
              'A productivity app for managing daily tasks with categories, '
              'reminders, and progress tracking.',
          images: [
            'assets/projects/task1.png',
          ],
          responsibilities: [
            'Created intuitive task management UI',
            'Implemented Provider state management',
            'Added local storage with SharedPreferences',
            'Built notification system for reminders',
          ],
          technologies: ['Flutter', 'Provider', 'SharedPreferences'],
        ),
      ];
}
