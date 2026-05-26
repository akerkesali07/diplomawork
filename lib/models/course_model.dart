class CourseModel {
  final String id;
  final String title;
  final String description;
  final String instructorName;
  final String instructorAvatar;
  final String thumbnailUrl;
  final String category;
  final double rating;
  final int reviewCount;
  final int studentCount;
  final int lessonCount;
  final Duration totalDuration;
  final CourseLevel level;
  final double price;
  final bool isFree;
  final bool isFeatured;
  final List<String> tags;
  final List<LessonModel> lessons;
  final DateTime createdAt;
  final String gradientStart;
  final String gradientEnd;
  final String icon;

  const CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.instructorName,
    this.instructorAvatar = '',
    this.thumbnailUrl = '',
    required this.category,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.studentCount = 0,
    this.lessonCount = 0,
    this.totalDuration = Duration.zero,
    this.level = CourseLevel.beginner,
    this.price = 0.0,
    this.isFree = true,
    this.isFeatured = false,
    this.tags = const [],
    this.lessons = const [],
    required this.createdAt,
    this.gradientStart = '#6C63FF',
    this.gradientEnd = '#4ECDC4',
    this.icon = '📚',
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    CourseLevel parseLevel(String? l) {
      switch (l) {
        case 'intermediate':
          return CourseLevel.intermediate;
        case 'advanced':
          return CourseLevel.advanced;
        default:
          return CourseLevel.beginner;
      }
    }

    final lessonsJson = (json['lessons'] as List?) ?? const [];
    final lessons = lessonsJson
        .map((e) => LessonModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return CourseModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      instructorName: json['instructorName'] ?? '',
      instructorAvatar: json['instructorAvatar'] ?? '',
      thumbnailUrl: json['thumbnailUrl'] ?? '',
      category: json['category'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      reviewCount: (json['reviewCount'] ?? 0) as int,
      studentCount: (json['studentCount'] ?? 0) as int,
      lessonCount: (json['lessonCount'] ?? lessons.length) as int,
      totalDuration: Duration(minutes: (json['totalDurationMinutes'] ?? 0) as int),
      level: parseLevel(json['level'] as String?),
      price: (json['price'] ?? 0).toDouble(),
      isFree: json['isFree'] ?? true,
      isFeatured: json['isFeatured'] ?? false,
      tags: ((json['tags'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      lessons: lessons,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      gradientStart: json['gradientStart'] ?? '#6C63FF',
      gradientEnd: json['gradientEnd'] ?? '#4ECDC4',
      icon: json['icon'] ?? '📚',
    );
  }
}

class LessonModel {
  final String id;
  final String title;
  final String description;
  final Duration duration;
  final LessonType type;
  final String content;
  final bool isLocked;
  final int orderIndex;
  final List<QuizQuestion>? quiz;

  const LessonModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.duration,
    this.type = LessonType.video,
    this.content = '',
    this.isLocked = false,
    required this.orderIndex,
    this.quiz,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    LessonType parseType(String? t) {
      switch (t) {
        case 'article':
          return LessonType.article;
        case 'quiz':
          return LessonType.quiz;
        case 'assignment':
          return LessonType.assignment;
        default:
          return LessonType.video;
      }
    }

    final quizJson = json['quiz'] as List?;
    final quiz = quizJson
        ?.map((e) =>
            QuizQuestion.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return LessonModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      duration: Duration(minutes: (json['durationMinutes'] ?? 0) as int),
      type: parseType(json['type'] as String?),
      content: json['content'] ?? '',
      isLocked: json['isLocked'] ?? false,
      orderIndex: (json['orderIndex'] ?? 0) as int,
      quiz: (quiz != null && quiz.isNotEmpty) ? quiz : null,
    );
  }
}

class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String? explanation;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      question: json['question'] ?? '',
      options: ((json['options'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      correctIndex: (json['correctIndex'] ?? 0) as int,
      explanation: json['explanation'] as String?,
    );
  }
}

enum CourseLevel { beginner, intermediate, advanced }

enum LessonType { video, article, quiz, assignment }
