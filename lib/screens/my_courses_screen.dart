import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../theme/app_theme.dart';
import '../../models/course_model.dart';
import '../../models/progress_model.dart';
import '../../services/data_service.dart';
import '../../widgets/progress_card.dart';
import 'course_detail_screen.dart';

class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key});

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen>
    with SingleTickerProviderStateMixin {
  final DataService _dataService = DataService();
  late TabController _tabController;

  List<CourseModel> _enrolledCourses = [];
  List<CourseModel> _bookmarkedCourses = [];
  Map<String, CourseProgress> _progressMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _dataService.changes.addListener(_onDataChanged);
    _loadData();
  }

  void _onDataChanged() {
    if (mounted) _loadData();
  }

  @override
  void dispose() {
    _dataService.changes.removeListener(_onDataChanged);
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final enrolled = await _dataService.getEnrolledCourses();
      final progressMap = <String, CourseProgress>{};
      for (final course in enrolled) {
        progressMap[course.id] = await _dataService.getCourseProgress(course.id);
      }
      final bookmarks = await _dataService.getBookmarkedCourses();
      if (mounted) {
        setState(() {
          _enrolledCourses = enrolled;
          _bookmarkedCourses = bookmarks;
          _progressMap = progressMap;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<CourseModel> get _inProgressCourses => _enrolledCourses
      .where((c) =>
          _progressMap.containsKey(c.id) &&
          _progressMap[c.id]!.overallProgress > 0 &&
          _progressMap[c.id]!.overallProgress < 1.0)
      .toList();

  List<CourseModel> get _completedCourses => _enrolledCourses
      .where((c) =>
          _progressMap.containsKey(c.id) &&
          _progressMap[c.id]!.overallProgress >= 1.0)
      .toList();

  void _navigateToCourse(CourseModel course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseDetailScreen(course: course),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppTheme.darkBg : AppTheme.lightBg;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Менің курстарым',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppTheme.textWhite : AppTheme.textDark,
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.3),
              ),
            ),
            Container(
              color: bg,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TabBar(
                controller: _tabController,
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor:
                    isDark ? Colors.grey.shade500 : AppTheme.textLight,
                labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(colors: AppTheme.gradientPrimary),
                ),
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: 'Жүруде'),
                  Tab(text: 'Аяқталған'),
                  Tab(text: 'Сақталған'),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryColor,
                        strokeWidth: 3,
                      ),
                    )
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _InProgressTab(
                          courses: _inProgressCourses,
                          progressMap: _progressMap,
                          isDark: isDark,
                          onCourseTap: _navigateToCourse,
                        ),
                        _CompletedTab(
                          courses: _completedCourses,
                          progressMap: _progressMap,
                          isDark: isDark,
                          onCourseTap: _navigateToCourse,
                        ),
                        _BookmarkedTab(
                          courses: _bookmarkedCourses,
                          isDark: isDark,
                          onCourseTap: _navigateToCourse,
                          onRefresh: _loadData,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── In Progress tab ────────────────────────────────────────────────────────

class _InProgressTab extends StatelessWidget {
  final List<CourseModel> courses;
  final Map<String, CourseProgress> progressMap;
  final bool isDark;
  final ValueChanged<CourseModel> onCourseTap;

  const _InProgressTab({
    required this.courses,
    required this.progressMap,
    required this.isDark,
    required this.onCourseTap,
  });

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return _EmptyState(
        icon: Icons.school_outlined,
        title: 'Белсенді курстар жоқ',
        subtitle: 'Оқуды бастау үшін курсқа жазылыңыз',
        isDark: isDark,
      );
    }

    return AnimationLimiter(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        physics: const BouncingScrollPhysics(),
        itemCount: courses.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, i) {
          final course = courses[i];
          final progress = progressMap[course.id]!;
          return AnimationConfiguration.staggeredList(
            position: i,
            delay: const Duration(milliseconds: 80),
            child: SlideAnimation(
              verticalOffset: 30,
              child: FadeInAnimation(
                child: ProgressCard(
                  course: course,
                  progress: progress,
                  onTap: () => onCourseTap(course),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Completed tab ──────────────────────────────────────────────────────────

class _CompletedTab extends StatelessWidget {
  final List<CourseModel> courses;
  final Map<String, CourseProgress> progressMap;
  final bool isDark;
  final ValueChanged<CourseModel> onCourseTap;

  const _CompletedTab({
    required this.courses,
    required this.progressMap,
    required this.isDark,
    required this.onCourseTap,
  });

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return _EmptyState(
        icon: Icons.emoji_events_outlined,
        title: 'Аяқталған курстар жоқ',
        subtitle:
            'Курсты аяқтағаннан кейін сертификат аласыз',
        isDark: isDark,
      );
    }

    return AnimationLimiter(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        physics: const BouncingScrollPhysics(),
        itemCount: courses.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, i) {
          final course = courses[i];
          final progress = progressMap[course.id];
          return AnimationConfiguration.staggeredList(
            position: i,
            delay: const Duration(milliseconds: 80),
            child: SlideAnimation(
              verticalOffset: 30,
              child: FadeInAnimation(
                child: _CompletedCourseCard(
                  course: course,
                  progress: progress,
                  isDark: isDark,
                  onTap: () => onCourseTap(course),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Completed course card ──────────────────────────────────────────────────

class _CompletedCourseCard extends StatelessWidget {
  final CourseModel course;
  final CourseProgress? progress;
  final bool isDark;
  final VoidCallback onTap;

  const _CompletedCourseCard({
    required this.course,
    required this.progress,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkCard : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Course icon with gradient
            Container(
              width: 90,
              height: 90,
              margin: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppTheme.gradientPrimary,
                ),
              ),
              child: Center(
                child: Text(
                  course.icon,
                  style: const TextStyle(fontSize: 36),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 14, top: 14, bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppTheme.textWhite : AppTheme.textDark,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      course.instructorName,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? Colors.grey.shade500
                            : AppTheme.textLight,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Certificate badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: AppTheme.gradientWarm,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.workspace_premium_rounded,
                              color: Colors.white, size: 14),
                          SizedBox(width: 5),
                          Text(
                            'Сертификат алынды',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Bookmarked tab ─────────────────────────────────────────────────────────

class _BookmarkedTab extends StatelessWidget {
  final List<CourseModel> courses;
  final bool isDark;
  final ValueChanged<CourseModel> onCourseTap;
  final VoidCallback onRefresh;

  const _BookmarkedTab({
    required this.courses,
    required this.isDark,
    required this.onCourseTap,
    required this.onRefresh,
  });

  Color _parseHex(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return _EmptyState(
        icon: Icons.bookmark_border_rounded,
        title: 'Сақталған курстар жоқ',
        subtitle: 'Курсты сақтау үшін курс бетіндегі бетбелгіні басыңыз',
        isDark: isDark,
      );
    }

    final cardBg = isDark ? AppTheme.darkCard : Colors.white;
    final textColor = isDark ? AppTheme.textWhite : AppTheme.textDark;

    return AnimationLimiter(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        physics: const BouncingScrollPhysics(),
        itemCount: courses.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, i) {
          final course = courses[i];
          final g1 = _parseHex(course.gradientStart);
          final g2 = _parseHex(course.gradientEnd);
          return AnimationConfiguration.staggeredList(
            position: i,
            delay: const Duration(milliseconds: 80),
            child: SlideAnimation(
              verticalOffset: 30,
              child: FadeInAnimation(
                child: GestureDetector(
                  onTap: () => onCourseTap(course),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [g1, g2], begin: Alignment.topLeft, end: Alignment.bottomRight),
                            borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
                          ),
                          child: Center(child: Text(course.icon, style: const TextStyle(fontSize: 38))),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(course.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textColor, height: 1.3)),
                                const SizedBox(height: 4),
                                Text(course.instructorName, style: TextStyle(fontSize: 12, color: isDark ? Colors.grey.shade500 : AppTheme.textLight)),
                                const SizedBox(height: 8),
                                Row(children: [
                                  const Icon(Icons.star_rounded, color: AppTheme.warningColor, size: 14),
                                  const SizedBox(width: 3),
                                  Text(course.rating.toStringAsFixed(1), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
                                  const SizedBox(width: 8),
                                  Text(course.isFree ? 'Тегін' : '${course.price.toStringAsFixed(0)} ₸',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                                          color: course.isFree ? AppTheme.successColor : textColor)),
                                ]),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: GestureDetector(
                            onTap: () async {
                              await DataService().toggleBookmark(course.id);
                              onRefresh();
                            },
                            child: const Icon(Icons.bookmark_rounded, color: AppTheme.primaryColor, size: 24),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Empty state ────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor.withValues(alpha: 0.12),
                    AppTheme.secondaryColor.withValues(alpha: 0.08),
                  ],
                ),
              ),
              child: Icon(
                icon,
                size: 52,
                color: AppTheme.primaryColor.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? AppTheme.textWhite : AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey.shade500 : AppTheme.textLight,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .scale(begin: const Offset(0.9, 0.9)),
      ),
    );
  }
}
