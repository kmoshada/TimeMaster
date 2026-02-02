class UserProfile {
  final String name;
  final String university;
  final DateTime semesterStart;
  final DateTime semesterEnd;
  final double targetGPA;
  final String personalGoal;

  UserProfile({
    required this.name,
    required this.university,
    required this.semesterStart,
    required this.semesterEnd,
    required this.targetGPA,
    required this.personalGoal,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'university': university,
      'semesterStart': semesterStart.toIso8601String(),
      'semesterEnd': semesterEnd.toIso8601String(),
      'targetGPA': targetGPA,
      'personalGoal': personalGoal,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'],
      university: map['university'],
      semesterStart: DateTime.parse(map['semesterStart']),
      semesterEnd: DateTime.parse(map['semesterEnd']),
      targetGPA: map['targetGPA'],
      personalGoal: map['personalGoal'],
    );
  }
}
