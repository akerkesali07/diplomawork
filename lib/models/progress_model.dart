class ProgressModel {
  final String courseId;
  final String lessonId;
  final double progress;
  final bool isCompleted;
  final DateTime lastAccessed;
  final Map<String, int> quizScores;

  const ProgressModel({
    required this.courseId,
    required this.lessonId,
    this.progress = 0.0,
    this.isCompleted = false,
    required this.lastAccessed,
    this.quizScores = const {},
  });
}

class CourseProgress {
  final String courseId;
  final List<String> completedLessonIds;
  final int completedLessons;
  final int totalLessons;
  final double overallProgress;
  final DateTime lastAccessed;

  const CourseProgress({
    required this.courseId,
    this.completedLessonIds = const [],
    required this.completedLessons,
    required this.totalLessons,
    required this.overallProgress,
    required this.lastAccessed,
  });

  factory CourseProgress.fromJson(Map<String, dynamic> json, {int totalLessons = 0}) {
    final completed = ((json['completedLessonIds'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final overall = totalLessons > 0
        ? completed.length / totalLessons
        : ((json['overallProgress'] ?? 0) as num).toDouble();
    return CourseProgress(
      courseId: (json['courseId'] ?? '').toString(),
      completedLessonIds: completed,
      completedLessons: completed.length,
      totalLessons: totalLessons,
      overallProgress: overall.clamp(0.0, 1.0),
      lastAccessed:
          DateTime.tryParse(json['lastAccessed']?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}
