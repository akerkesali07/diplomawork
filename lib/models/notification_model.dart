class NotificationModel {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? courseId;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.courseId,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    NotificationType parseType(String? t) {
      switch (t) {
        case 'courseUpdate':
          return NotificationType.courseUpdate;
        case 'achievement':
          return NotificationType.achievement;
        case 'reminder':
          return NotificationType.reminder;
        default:
          return NotificationType.system;
      }
    }

    return NotificationModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: parseType(json['type'] as String?),
      timestamp: DateTime.tryParse(
            json['createdAt']?.toString() ??
                json['timestamp']?.toString() ??
                '',
          ) ??
          DateTime.now(),
      isRead: json['isRead'] ?? false,
      courseId: json['courseId']?.toString(),
    );
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      message: message,
      type: type,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      courseId: courseId,
    );
  }
}

enum NotificationType { courseUpdate, achievement, reminder, system }
