class UserModel {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final UserRole role;
  final DateTime joinedDate;
  final List<String> enrolledCourseIds;
  final List<String> completedCourseIds;
  final List<String> bookmarkedCourseIds;
  final List<String> certificateIds;
  final int totalPoints;
  final int streak;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl = '',
    this.role = UserRole.student,
    required this.joinedDate,
    this.enrolledCourseIds = const [],
    this.completedCourseIds = const [],
    this.bookmarkedCourseIds = const [],
    this.certificateIds = const [],
    this.totalPoints = 0,
    this.streak = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    List<String> listOf(dynamic v) =>
        (v as List?)?.map((e) => e.toString()).toList() ?? const [];
    UserRole parseRole(String? r) {
      switch (r) {
        case 'admin':
          return UserRole.admin;
        case 'instructor':
          return UserRole.instructor;
        default:
          return UserRole.student;
      }
    }

    return UserModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatarUrl: json['avatarUrl'] ?? '',
      role: parseRole(json['role'] as String?),
      joinedDate: DateTime.tryParse(json['joinedDate']?.toString() ?? '') ??
          DateTime.now(),
      enrolledCourseIds: listOf(json['enrolledCourseIds']),
      completedCourseIds: listOf(json['completedCourseIds']),
      bookmarkedCourseIds: listOf(json['bookmarkedCourseIds']),
      certificateIds: listOf(json['certificateIds']),
      totalPoints: (json['totalPoints'] ?? 0) as int,
      streak: (json['streak'] ?? 0) as int,
    );
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    UserRole? role,
    List<String>? enrolledCourseIds,
    List<String>? completedCourseIds,
    List<String>? bookmarkedCourseIds,
    List<String>? certificateIds,
    int? totalPoints,
    int? streak,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      joinedDate: joinedDate,
      enrolledCourseIds: enrolledCourseIds ?? this.enrolledCourseIds,
      completedCourseIds: completedCourseIds ?? this.completedCourseIds,
      bookmarkedCourseIds: bookmarkedCourseIds ?? this.bookmarkedCourseIds,
      certificateIds: certificateIds ?? this.certificateIds,
      totalPoints: totalPoints ?? this.totalPoints,
      streak: streak ?? this.streak,
    );
  }
}

enum UserRole { student, instructor, admin }
