import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../theme/app_theme.dart';
import '../../models/user_model.dart';
import '../../models/course_model.dart';
import '../../models/category_model.dart';
import '../../models/progress_model.dart';
import '../../services/data_service.dart';
import '../../widgets/course_card.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/progress_card.dart';
import 'notifications_screen.dart';
import 'course_detail_screen.dart';
import 'all_courses_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DataService _dataService = DataService();
  final ScrollController _scrollController = ScrollController();

  UserModel? _user;
  List<CourseModel> _featuredCourses = [];
  List<CategoryModel> _categories = [];
  List<CourseModel> _popularCourses = [];
  List<CourseModel> _enrolledCourses = [];
  Map<String, CourseProgress> _progressMap = {};
  int _notificationCount = 0;
  String? _selectedCategoryId;
  bool _isLoading = true;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!_isRefreshing) setState(() => _isLoading = true);
    try {
      final results = await Future.wait<dynamic>([
        _dataService.getCurrentUser(),
        _dataService.getFeaturedCourses(),
        _dataService.getCategories(),
        _dataService.getAllCourses(),
      ]);

      final user = results[0] as UserModel?;
      final featured = results[1] as List<CourseModel>;
      final categories = results[2] as List<CategoryModel>;
      final popular = results[3] as List<CourseModel>;
      final enrolled = await _dataService.getEnrolledCourses();
      final notifications = await _dataService.getNotifications();

      final progressMap = <String, CourseProgress>{};
      for (final course in enrolled) {
        progressMap[course.id] = await _dataService.getCourseProgress(course.id);
      }

      if (mounted) {
        setState(() {
          _user = user;
          _featuredCourses = featured;
          _categories = categories;
          _popularCourses = popular;
          _enrolledCourses = enrolled;
          _progressMap = progressMap;
          _notificationCount = notifications.length;
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    setState(() => _isRefreshing = true);
    await _loadData();
  }

  Future<void> _onCategoryTap(CategoryModel category) async {
    final newId =
        _selectedCategoryId == category.id ? null : category.id;
    setState(() => _selectedCategoryId = newId);

    if (newId == null) {
      final all = await _dataService.getAllCourses();
      if (mounted) setState(() => _popularCourses = all);
    } else {
      final filtered =
          await _dataService.getCoursesByCategory(category.name);
      if (mounted) setState(() => _popularCourses = filtered);
    }
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Қайырлы таң';
    if (hour < 17) return 'Қайырлы күн';
    return 'Қайырлы кеш';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: _isLoading
          ? _buildShimmer(isDark)
          : RefreshIndicator(
              onRefresh: _onRefresh,
              color: AppTheme.primaryColor,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  _buildAppBar(isDark),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        _buildFeaturedSection(isDark),
                        const SizedBox(height: 28),
                        _buildCategoriesSection(isDark),
                        const SizedBox(height: 28),
                        if (_enrolledCourses.isNotEmpty) ...[
                          _buildContinueLearningSection(isDark),
                          const SizedBox(height: 28),
                        ],
                        _buildPopularSection(isDark),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      snap: true,
      backgroundColor:
          isDark ? AppTheme.darkBg : AppTheme.lightBg,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$_greeting! 👋',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? Colors.grey.shade400
                              : AppTheme.textLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _user?.name ?? 'Студент',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppTheme.textWhite
                              : AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
                _NotificationBell(
                  count: _notificationCount,
                  isDark: isDark,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      toolbarHeight: 80,
    );
  }

  Widget _buildFeaturedSection(bool isDark) {
    if (_featuredCourses.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Ұсынамыз',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.textWhite : AppTheme.textDark,
            ),
          ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            physics: const BouncingScrollPhysics(),
            itemCount: _featuredCourses.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, i) {
              final course = _featuredCourses[i];
              return _FeaturedCourseCard(
                course: course,
                index: i,
                onTap: () => _navigateToCourse(course),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Санаттар',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.textWhite : AppTheme.textDark,
            ),
          ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            physics: const BouncingScrollPhysics(),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final cat = _categories[i];
              return CategoryChip(
                category: cat,
                isSelected: _selectedCategoryId == cat.id,
                onTap: () => _onCategoryTap(cat),
              ).animate().fadeIn(
                    delay: Duration(milliseconds: 200 + i * 60),
                  );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContinueLearningSection(bool isDark) {
    final inProgress = _enrolledCourses
        .where((c) =>
            _progressMap.containsKey(c.id) &&
            _progressMap[c.id]!.overallProgress < 1.0)
        .toList();

    if (inProgress.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Оқуды жалғастыру',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color:
                      isDark ? AppTheme.textWhite : AppTheme.textDark,
                ),
              ).animate().fadeIn(delay: 300.ms),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const AllCoursesScreen(title: 'Менің курстарым'),
                )),
                child: const Text(
                  'Барлығы',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AnimationLimiter(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: inProgress.take(3).length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final course = inProgress[i];
              final progress = _progressMap[course.id]!;
              return AnimationConfiguration.staggeredList(
                position: i,
                delay: const Duration(milliseconds: 80),
                child: SlideAnimation(
                  verticalOffset: 30,
                  child: FadeInAnimation(
                    child: ProgressCard(
                      course: course,
                      progress: progress,
                      onTap: () => _navigateToCourse(course),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPopularSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Танымал курстар',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color:
                      isDark ? AppTheme.textWhite : AppTheme.textDark,
                ),
              ).animate().fadeIn(delay: 400.ms),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => AllCoursesScreen(
                    title: 'Танымал курстар',
                    category: _selectedCategoryId != null
                        ? _categories.firstWhere((c) => c.id == _selectedCategoryId, orElse: () => _categories.first).name
                        : null,
                  ),
                )),
                child: const Text(
                  'Барлығы',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_popularCourses.isEmpty)
          _buildEmptyState(isDark)
        else
          AnimationLimiter(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _popularCourses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                final course = _popularCourses[i];
                return AnimationConfiguration.staggeredList(
                  position: i,
                  delay: const Duration(milliseconds: 80),
                  child: SlideAnimation(
                    verticalOffset: 30,
                    child: FadeInAnimation(
                      child: CourseCard(
                        course: course,
                        onTap: () => _navigateToCourse(course),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: isDark
                  ? Colors.grey.shade700
                  : Colors.grey.shade300,
            ),
            const SizedBox(height: 12),
            Text(
              'Курстар табылмады',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? Colors.grey.shade400
                    : AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer(bool isDark) {
    return const Center(
      child: CircularProgressIndicator(
        color: AppTheme.primaryColor,
        strokeWidth: 3,
      ),
    );
  }

  void _navigateToCourse(CourseModel course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseDetailScreen(course: course),
      ),
    );
  }
}

// ─── Featured course card ───────────────────────────────────────────────────

class _FeaturedCourseCard extends StatelessWidget {
  final CourseModel course;
  final int index;
  final VoidCallback onTap;

  const _FeaturedCourseCard({
    required this.course,
    required this.index,
    required this.onTap,
  });

  List<Color> get _gradient {
    final g = AppTheme.cardGradients;
    return g[index % g.length];
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _gradient,
          ),
          boxShadow: [
            BoxShadow(
              color: _gradient.first.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background decoration circles
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              left: -10,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          course.category,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (course.isFree)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Тегін',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    course.icon,
                    style: const TextStyle(fontSize: 36),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 15),
                      const SizedBox(width: 4),
                      Text(
                        course.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.people_rounded,
                        color: Colors.white.withValues(alpha: 0.8),
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${course.studentCount}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(delay: Duration(milliseconds: 100 + index * 80))
          .slideX(begin: 0.15, curve: Curves.easeOut),
    );
  }
}

// ─── Notification bell ──────────────────────────────────────────────────────

class _NotificationBell extends StatelessWidget {
  final int count;
  final bool isDark;
  final VoidCallback onTap;

  const _NotificationBell({
    required this.count,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isDark
              ? AppTheme.darkCard
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.notifications_rounded,
              size: 22,
              color: isDark ? AppTheme.textWhite : AppTheme.textDark,
            ),
            if (count > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: AppTheme.gradientWarm,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
