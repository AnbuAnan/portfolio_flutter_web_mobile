class SkillModel {
  final String title;
  final String icon;

  const SkillModel({required this.title, required this.icon});

  /// ANAND G's skills
  static List<SkillModel> anandSkills() => const [
        SkillModel(title: 'Flutter', icon: 'assets/icons/flutter.png'),
        SkillModel(title: 'Dart', icon: 'assets/icons/dart.png'),
        SkillModel(title: 'Firebase', icon: 'assets/icons/firebase.png'),
        SkillModel(title: 'REST APIs', icon: 'assets/icons/api.png'),
        SkillModel(title: 'GetX', icon: 'assets/icons/getx.png'),
        SkillModel(title: 'Provider', icon: 'assets/icons/provider.png'),
        SkillModel(title: 'Riverpod', icon: 'assets/icons/riverpod.png'),
        SkillModel(title: 'Git', icon: 'assets/icons/git.png'),
      ];
}
