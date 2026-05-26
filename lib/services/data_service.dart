import 'package:flutter/foundation.dart';

import '../models/category_model.dart';
import '../models/certificate_model.dart';
import '../models/course_model.dart';
import '../models/notification_model.dart';
import '../models/progress_model.dart';
import '../models/user_model.dart';
import 'api_client.dart';
import 'auth_service.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  final ApiClient _api = ApiClient();
  final AuthService _auth = AuthService();

  /// Notifies listeners after enroll / bookmark / lesson-complete so dependent
  /// screens (e.g. MyCoursesScreen) can refresh without manual pull-to-refresh.
  final ValueNotifier<int> changes = ValueNotifier<int>(0);
  void _emitChange() => changes.value++;

  // ── Cached data ────────────────────────────────────────────────────────────
  List<CourseModel> _allCoursesCache = [];
  List<CategoryModel> _categoriesCache = [];
  final Map<String, CourseProgress> _progressCache = {};

  // ── User ───────────────────────────────────────────────────────────────────
  Future<UserModel?> getCurrentUser() async {
    if (_auth.currentUser != null) return _auth.currentUser;
    return await _auth.tryRestoreSession();
  }

  // ── Categories ─────────────────────────────────────────────────────────────
  Future<List<CategoryModel>> getCategories({bool forceRefresh = false}) async {
    if (!forceRefresh && _categoriesCache.isNotEmpty) return _categoriesCache;
    final list = await _api.get('/categories') as List;
    _categoriesCache = list
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return _categoriesCache;
  }

  // ── Courses ────────────────────────────────────────────────────────────────
  Future<List<CourseModel>> getAllCourses({bool forceRefresh = false}) async {
    if (!forceRefresh && _allCoursesCache.isNotEmpty) return _allCoursesCache;
    final list = await _api.get('/courses') as List;
    _allCoursesCache = list
        .map((e) => CourseModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return _allCoursesCache;
  }

  Future<List<CourseModel>> getFeaturedCourses() async {
    final list = await _api.get('/courses', query: {'featured': 'true'}) as List;
    return list
        .map((e) => CourseModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<CourseModel>> getCoursesByCategory(String category) async {
    final list = await _api.get('/courses', query: {'category': category}) as List;
    return list
        .map((e) => CourseModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<CourseModel>> searchCourses(String query) async {
    if (query.trim().isEmpty) return getAllCourses();
    final list = await _api.get('/courses', query: {'q': query}) as List;
    return list
        .map((e) => CourseModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<CourseModel?> getCourseById(String id) async {
    try {
      final res = await _api.get('/courses/$id');
      return CourseModel.fromJson(Map<String, dynamic>.from(res as Map));
    } on ApiException {
      return null;
    }
  }

  // ── Enrollment & bookmarks (sync reads from cached user) ──────────────────
  bool isEnrolledInCourse(String courseId) {
    final u = _auth.currentUser;
    if (u == null) return false;
    return u.enrolledCourseIds.contains(courseId);
  }

  bool isBookmarked(String courseId) {
    final u = _auth.currentUser;
    if (u == null) return false;
    return u.bookmarkedCourseIds.contains(courseId);
  }

  Future<void> enrollInCourse(String courseId) async {
    final res = await _api.post('/users/me/enroll/$courseId');
    _auth.applyUser(Map<String, dynamic>.from(res as Map));
    _emitChange();
  }

  Future<void> toggleBookmark(String courseId) async {
    final res = await _api.post('/users/me/bookmark/$courseId');
    final u = _auth.currentUser;
    if (u == null) return;
    final bookmarks = ((res['bookmarks'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    _auth.applyUser({
      'id': u.id,
      'name': u.name,
      'email': u.email,
      'avatarUrl': u.avatarUrl,
      'role': u.role.name,
      'joinedDate': u.joinedDate.toIso8601String(),
      'enrolledCourseIds': u.enrolledCourseIds,
      'completedCourseIds': u.completedCourseIds,
      'bookmarkedCourseIds': bookmarks,
      'totalPoints': u.totalPoints,
      'streak': u.streak,
    });
    _emitChange();
  }

  Future<void> _refreshCurrentUser() async {
    try {
      await _auth.tryRestoreSession();
    } catch (_) {}
  }

  Future<List<CourseModel>> getEnrolledCourses() async {
    final u = _auth.currentUser;
    if (u == null || u.enrolledCourseIds.isEmpty) return [];
    final all = await getAllCourses();
    final set = u.enrolledCourseIds.toSet();
    return all.where((c) => set.contains(c.id)).toList();
  }

  Future<List<CourseModel>> getBookmarkedCourses() async {
    final u = _auth.currentUser;
    if (u == null || u.bookmarkedCourseIds.isEmpty) return [];
    final all = await getAllCourses();
    final set = u.bookmarkedCourseIds.toSet();
    return all.where((c) => set.contains(c.id)).toList();
  }

  // ── Progress ───────────────────────────────────────────────────────────────
  Future<CourseProgress> getCourseProgress(String courseId) async {
    if (_progressCache.containsKey(courseId)) return _progressCache[courseId]!;
    final course = await getCourseById(courseId);
    final total = course?.lessons.length ?? 0;
    try {
      final res = await _api.get('/progress/$courseId');
      final p = CourseProgress.fromJson(
        Map<String, dynamic>.from(res as Map),
        totalLessons: total,
      );
      _progressCache[courseId] = p;
      return p;
    } on ApiException {
      final empty = CourseProgress(
        courseId: courseId,
        completedLessonIds: const [],
        completedLessons: 0,
        totalLessons: total,
        overallProgress: 0,
        lastAccessed: DateTime.now(),
      );
      _progressCache[courseId] = empty;
      return empty;
    }
  }

  List<String> getCompletedLessons(String courseId) {
    final p = _progressCache[courseId];
    return p?.completedLessonIds ?? const [];
  }

  Future<void> markLessonComplete(String courseId, String lessonId) async {
    final res =
        await _api.post('/progress/$courseId/complete-lesson/$lessonId');
    final progressData = Map<String, dynamic>.from(res['progress'] as Map);
    final course = await getCourseById(courseId);
    final total = course?.lessons.length ?? 0;
    _progressCache[courseId] = CourseProgress.fromJson(
      progressData,
      totalLessons: total,
    );
    await _refreshCurrentUser();
    _emitChange();
  }

  // ── Certificates ───────────────────────────────────────────────────────────
  Future<List<CertificateModel>> getCertificates() async {
    try {
      final list = await _api.get('/certificates') as List;
      return list
          .map((e) => CertificateModel.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList();
    } on ApiException {
      return const [];
    }
  }

  // ── Notifications ──────────────────────────────────────────────────────────
  Future<List<NotificationModel>> getNotifications() async {
    try {
      final list = await _api.get('/notifications') as List;
      return list
          .map((e) => NotificationModel.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList();
    } on ApiException {
      return const [];
    }
  }

  Future<void> markNotificationRead(String id) async {
    await _api.patch('/notifications/$id/read');
  }

  Future<void> markAllNotificationsRead() async {
    await _api.patch('/notifications/read-all');
  }

  Future<void> deleteNotification(String id) async {
    await _api.delete('/notifications/$id');
  }

  // ── Leaderboard ────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    try {
      final list = await _api.get('/users/leaderboard') as List;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } on ApiException {
      return const [];
    }
  }

  // ── Admin: create/update courses ───────────────────────────────────────────
  Future<CourseModel> createCourse(Map<String, dynamic> data) async {
    final res = await _api.post('/courses', data);
    final course = CourseModel.fromJson(Map<String, dynamic>.from(res as Map));
    _allCoursesCache = [];
    return course;
  }

  Future<CourseModel> updateCourse(String id, Map<String, dynamic> data) async {
    final res = await _api.patch('/courses/$id', data);
    final course = CourseModel.fromJson(Map<String, dynamic>.from(res as Map));
    _allCoursesCache = [];
    return course;
  }

  Future<void> deleteCourse(String id) async {
    await _api.delete('/courses/$id');
    _allCoursesCache = [];
  }

  void clearCache() {
    _allCoursesCache = [];
    _categoriesCache = [];
    _progressCache.clear();
  }
}
