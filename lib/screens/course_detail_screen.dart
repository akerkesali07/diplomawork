import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';
import '../../models/course_model.dart';
import '../../services/data_service.dart';
import 'lesson_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final CourseModel course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen>
    with TickerProviderStateMixin {
  final DataService _dataService = DataService();
  final ScrollController _scrollController = ScrollController();

  bool _isEnrolled = false;
  bool _isDescriptionExpanded = false;
  bool _isBookmarked = false;
  Set<String> _completedLessons = {};

  bool _hasUserReview = false;

  late AnimationController _enrollButtonController;
  late Animation<double> _enrollButtonScale;

  late List<Map<String, dynamic>> _reviews;

  @override
  void initState() {
    super.initState();
    _reviews = [
      {
        'name': 'Әсет Петров',
        'avatar': '👨\u200d💻',
        'rating': 5,
        'date': '15 қаңтар 2026',
        'text': 'Тамаша курс! Материал өте құрылымды және түсінікті берілген. Оқытушы күрделі тұжырымдамаларды қарапайым тілмен түсіндіреді. Барлық бастаушыларға ұсынамын!',
      },
      {
        'name': 'Мадина Сейітова',
        'avatar': '👩\u200d🎓',
        'rating': 5,
        'date': '3 ақпан 2026',
        'text': 'Курсты 2 аптада аяқтап, білімімді тәжірибеде қолданып жүрмін. Әсіресе тәжірибелік тапсырмалар мен тесттер ұнады. Курс өз ақшасына тұрарлық!',
      },
      {
        'name': 'Дәурен Қозыбаев',
        'avatar': '🧑\u200d🏫',
        'rating': 4,
        'date': '28 қаңтар 2026',
        'text': 'Жақсы курс, пайдалы ақпарат көп. Нақты тәжірибеден мысалдар көбірек болса екен, бірақ жалпы алғанда оқуға өте ризамын.',
      },
      {
        'name': 'Айгерім Нұрбекова',
        'avatar': '👩\u200d💼',
        'rating': 5,
        'date': '10 ақпан 2026',
        'text': 'Менің оқыған ең үздік курсым! Барлығы реттелген, кураторлық қолдау ең жоғары деңгейде. Осы оқытушының келесі курсына да жазылдым.',
      },
    ];
    _enrollButtonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _enrollButtonScale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _enrollButtonController, curve: Curves.easeInOut),
    );
    _loadData();
  }

  Future<void> _loadData() async {
    final courseId = widget.course.id;
    _isEnrolled = _dataService.isEnrolledInCourse(courseId);
    _isBookmarked = _dataService.isBookmarked(courseId);
    // Warm progress cache to populate completed lessons
    await _dataService.getCourseProgress(courseId);
    _completedLessons = _dataService.getCompletedLessons(courseId).toSet();
    if (mounted) setState(() {});
  }

  Future<void> _toggleBookmark() async {
    setState(() => _isBookmarked = !_isBookmarked);
    try {
      await _dataService.toggleBookmark(widget.course.id);
    } catch (_) {
      if (mounted) setState(() => _isBookmarked = !_isBookmarked);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isBookmarked ? 'Сақталғандарға қосылды' : 'Сақталғандардан жойылды',
          style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        backgroundColor: _isBookmarked ? AppTheme.primaryColor : AppTheme.textLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Color _parseHexColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '$hсағ $mмин';
    return '$mмин';
  }

  String _levelLabel(CourseLevel level) {
    switch (level) {
      case CourseLevel.beginner:
        return 'Бастаушы';
      case CourseLevel.intermediate:
        return 'Орташа';
      case CourseLevel.advanced:
        return 'Жоғары';
    }
  }

  Color _levelColor(CourseLevel level) {
    switch (level) {
      case CourseLevel.beginner:
        return AppTheme.successColor;
      case CourseLevel.intermediate:
        return AppTheme.warningColor;
      case CourseLevel.advanced:
        return AppTheme.accentColor;
    }
  }

  IconData _lessonTypeIcon(LessonType type) {
    switch (type) {
      case LessonType.video:
        return Icons.play_circle_rounded;
      case LessonType.article:
        return Icons.article_rounded;
      case LessonType.quiz:
        return Icons.quiz_rounded;
      case LessonType.assignment:
        return Icons.assignment_rounded;
    }
  }

  Color _lessonTypeColor(LessonType type) {
    switch (type) {
      case LessonType.video:
        return AppTheme.primaryColor;
      case LessonType.article:
        return AppTheme.secondaryColor;
      case LessonType.quiz:
        return AppTheme.warningColor;
      case LessonType.assignment:
        return AppTheme.accentColor;
    }
  }

  String _lessonTypeName(LessonType type) {
    switch (type) {
      case LessonType.video:
        return 'Бейне';
      case LessonType.article:
        return 'Мақала';
      case LessonType.quiz:
        return 'Тест';
      case LessonType.assignment:
        return 'Тапсырма';
    }
  }

  Future<void> _handleEnroll() async {
    _enrollButtonController.forward().then((_) => _enrollButtonController.reverse());
    HapticFeedback.mediumImpact();
    try {
      await _dataService.enrollInCourse(widget.course.id);
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() => _isEnrolled = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(
              'Сіз курсқа сәтті жазылдыңыз!',
              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _enrollButtonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradStart = _parseHexColor(widget.course.gradientStart);
    final gradEnd = _parseHexColor(widget.course.gradientEnd);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.darkCard : AppTheme.lightCard;
    final textPrimary = isDark ? AppTheme.textWhite : AppTheme.textDark;
    final textSecondary = isDark ? Colors.grey.shade400 : AppTheme.textLight;
    final surfaceBg = isDark ? AppTheme.darkBg : AppTheme.lightBg;

    return Scaffold(
      backgroundColor: surfaceBg,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: _buildHeroHeader(context, gradStart, gradEnd),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -28),
                  child: Container(
                    decoration: BoxDecoration(
                      color: surfaceBg,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        _buildInstructorRow(cardBg, textPrimary, textSecondary, gradStart, gradEnd)
                            .animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.2, end: 0),
                        _buildStatsRow(context, textPrimary, textSecondary)
                            .animate().fadeIn(duration: 400.ms, delay: 180.ms).slideY(begin: 0.2, end: 0),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                          child: _buildLevelBadge(context),
                        ).animate().fadeIn(duration: 400.ms, delay: 240.ms),
                        _buildAboutSection(textPrimary, textSecondary)
                            .animate().fadeIn(duration: 400.ms, delay: 300.ms),
                        _buildTagsSection()
                            .animate().fadeIn(duration: 400.ms, delay: 350.ms),
                        _buildCurriculumSection(context, textPrimary, textSecondary, cardBg, isDark, gradStart, gradEnd)
                            .animate().fadeIn(duration: 400.ms, delay: 400.ms),
                        _buildReviewsSection(textPrimary, textSecondary, cardBg)
                            .animate().fadeIn(duration: 400.ms, delay: 450.ms),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomBar(context, cardBg, textPrimary, textSecondary, gradStart, gradEnd),
          ),
        ],
      ),
    );
  }

  // ── HERO HEADER ────────────────────────────────────────────────────────────
  Widget _buildHeroHeader(BuildContext context, Color gradStart, Color gradEnd) {
    return SizedBox(
      height: 340,
      child: Stack(
        children: [
          // Gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [gradStart, gradEnd],
              ),
            ),
          ),
          // Decorative circles
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            left: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            top: 80,
            right: 60,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          // Grid pattern
          CustomPaint(
            size: const Size(double.infinity, 340),
            painter: _GridPatternPainter(),
          ),
          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              ),
            ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.3, end: 0),
          ),
          // Bookmark button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 16,
            child: GestureDetector(
              onTap: _toggleBookmark,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _isBookmarked
                      ? Colors.white.withValues(alpha: 0.35)
                      : Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: Icon(
                  _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.3, end: 0),
          ),
          // Course icon + title
          Positioned(
            top: MediaQuery.of(context).padding.top + 60,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(widget.course.icon, style: const TextStyle(fontSize: 44)),
                  ),
                ).animate().scale(duration: 500.ms, curve: Curves.elasticOut, delay: 100.ms),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    widget.course.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.2,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.3, end: 0),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    widget.course.category,
                    style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── LEVEL BADGE ────────────────────────────────────────────────────────────
  Widget _buildLevelBadge(BuildContext context) {
    final color = _levelColor(widget.course.level);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.signal_cellular_alt_rounded, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                _levelLabel(widget.course.level),
                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── INSTRUCTOR ROW ─────────────────────────────────────────────────────────
  Widget _buildInstructorRow(Color cardBg, Color textPrimary, Color textSecondary, Color gradStart, Color gradEnd) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [gradStart, gradEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  widget.course.instructorName.isNotEmpty
                      ? widget.course.instructorName[0].toUpperCase()
                      : 'О',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Оқытушы',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: textSecondary,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.course.instructorName,
                    style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: textPrimary),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [gradStart, gradEnd]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    widget.course.rating.toStringAsFixed(1),
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── STATS ROW ──────────────────────────────────────────────────────────────
  Widget _buildStatsRow(BuildContext context, Color textPrimary, Color textSecondary) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.darkCard : AppTheme.lightCard;

    final stats = [
      {'icon': Icons.people_alt_rounded, 'value': '${widget.course.studentCount}', 'label': 'Студенттер', 'color': AppTheme.primaryColor},
      {'icon': Icons.play_lesson_rounded, 'value': '${widget.course.lessonCount}', 'label': 'Сабақтар', 'color': AppTheme.secondaryColor},
      {'icon': Icons.schedule_rounded, 'value': _formatDuration(widget.course.totalDuration), 'label': 'Ұзақтығы', 'color': AppTheme.accentColor},
      {'icon': Icons.rate_review_rounded, 'value': '${widget.course.reviewCount}', 'label': 'Пікірлер', 'color': AppTheme.warningColor},
    ];

    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        itemCount: stats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final stat = stats[i];
          final color = stat['color'] as Color;
          return Container(
            width: 110,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(stat['icon'] as IconData, size: 16, color: color),
                ),
                const SizedBox(height: 6),
                Text(
                  stat['value'] as String,
                  style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary),
                ),
                Text(
                  stat['label'] as String,
                  style: GoogleFonts.inter(fontSize: 10, color: textSecondary, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ).animate(delay: (i * 80).ms).fadeIn(duration: 350.ms).slideX(begin: 0.2, end: 0);
        },
      ),
    );
  }

  // ── ABOUT SECTION ──────────────────────────────────────────────────────────
  Widget _buildAboutSection(Color textPrimary, Color textSecondary) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Курс туралы', textPrimary),
          const SizedBox(height: 12),
          AnimatedCrossFade(
            firstChild: Text(
              widget.course.description,
              style: GoogleFonts.inter(fontSize: 14, color: textSecondary, height: 1.6),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
            secondChild: Text(
              widget.course.description,
              style: GoogleFonts.inter(fontSize: 14, color: textSecondary, height: 1.6),
            ),
            crossFadeState: _isDescriptionExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => setState(() => _isDescriptionExpanded = !_isDescriptionExpanded),
            child: Text(
              _isDescriptionExpanded ? 'Жабу' : 'Толық оқу',
              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primaryColor),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── TAGS SECTION ───────────────────────────────────────────────────────────
  Widget _buildTagsSection() {
    if (widget.course.tags.isEmpty) return const SizedBox.shrink();
    final tagColors = [
      AppTheme.primaryColor,
      AppTheme.secondaryColor,
      AppTheme.accentColor,
      AppTheme.warningColor,
      AppTheme.successColor,
    ];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppTheme.textWhite : AppTheme.textDark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Тегтер', textPrimary),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.course.tags.asMap().entries.map((entry) {
              final color = tagColors[entry.key % tagColors.length];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '#${entry.value}',
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: color),
                ),
              ).animate(delay: (entry.key * 60).ms)
                  .fadeIn(duration: 300.ms)
                  .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1));
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── CURRICULUM SECTION ─────────────────────────────────────────────────────
  Widget _buildCurriculumSection(
    BuildContext context,
    Color textPrimary,
    Color textSecondary,
    Color cardBg,
    bool isDark,
    Color gradStart,
    Color gradEnd,
  ) {
    final lessons = widget.course.lessons;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _sectionTitle('Курс бағдарламасы', textPrimary)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${lessons.length} сабақ',
                  style: GoogleFonts.inter(fontSize: 12, color: AppTheme.primaryColor, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (lessons.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Сабақтар әлі қосылмаған', style: GoogleFonts.inter(color: textSecondary)),
              ),
            )
          else
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: lessons.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final lesson = lessons[i];
                final isCompleted = _completedLessons.contains(lesson.id);
                final isLocked = lesson.isLocked && !_isEnrolled;
                final typeColor = _lessonTypeColor(lesson.type);

                return GestureDetector(
                  onTap: () {
                    if (isLocked) {
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Icons.lock_rounded, color: Colors.white, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Бұл сабақты ашу үшін курсқа жазылыңыз',
                                  style: GoogleFonts.inter(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: AppTheme.accentColor,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                      return;
                    }
                    HapticFeedback.selectionClick();
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, animation, __) => LessonScreen(
                          lesson: lesson,
                          courseId: widget.course.id,
                        ),
                        transitionsBuilder: (_, animation, __, child) => SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic)),
                          child: child,
                        ),
                        transitionDuration: const Duration(milliseconds: 350),
                      ),
                    ).then((_) => _loadData());
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isCompleted
                            ? AppTheme.successColor.withValues(alpha: 0.3)
                            : isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade100,
                        width: isCompleted ? 1.5 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Order number / check circle
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isCompleted
                                  ? [AppTheme.successColor, AppTheme.successColor.withValues(alpha: 0.7)]
                                  : isLocked
                                      ? [Colors.grey.shade400, Colors.grey.shade500]
                                      : [gradStart, gradEnd],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Center(
                            child: isCompleted
                                ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
                                : Text(
                                    '${lesson.orderIndex}',
                                    style: GoogleFonts.spaceGrotesk(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lesson.title,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isLocked ? textSecondary : textPrimary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(_lessonTypeIcon(lesson.type), size: 12, color: typeColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    _lessonTypeName(lesson.type),
                                    style: GoogleFonts.inter(fontSize: 11, color: typeColor, fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(Icons.schedule_rounded, size: 11, color: textSecondary),
                                  const SizedBox(width: 3),
                                  Text(
                                    _formatDuration(lesson.duration),
                                    style: GoogleFonts.inter(fontSize: 11, color: textSecondary),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (isLocked)
                          Icon(Icons.lock_rounded, color: textSecondary, size: 18)
                        else if (isCompleted)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppTheme.successColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.check_circle_rounded, color: AppTheme.successColor, size: 18),
                          )
                        else
                          Icon(Icons.chevron_right_rounded, color: textSecondary, size: 22),
                      ],
                    ),
                  ),
                ).animate(delay: (i * 60).ms).fadeIn(duration: 300.ms).slideX(begin: 0.1, end: 0);
              },
            ),
        ],
      ),
    );
  }

  // ── REVIEWS SECTION ────────────────────────────────────────────────────────
  Widget _buildReviewsSection(Color textPrimary, Color textSecondary, Color cardBg) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _sectionTitle('Пікірлер', textPrimary)),
              TextButton(
                onPressed: () => _showAllReviews(textPrimary, textSecondary, cardBg),
                child: Text(
                  'Барлық пікірлер',
                  style: GoogleFonts.inter(fontSize: 13, color: AppTheme.primaryColor, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Rating summary card
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Column(
                  children: [
                    Text(
                      widget.course.rating.toStringAsFixed(1),
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryColor,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildStars(widget.course.rating, 18),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.course.reviewCount} пікір',
                      style: GoogleFonts.inter(fontSize: 11, color: textSecondary),
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    children: [5, 4, 3, 2, 1].map((stars) {
                      final pct = stars == 5 ? 0.68 : stars == 4 ? 0.22 : stars == 3 ? 0.07 : stars == 2 ? 0.02 : 0.01;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Text('$stars', style: GoogleFonts.inter(fontSize: 11, color: textSecondary)),
                            const SizedBox(width: 4),
                            Icon(Icons.star_rounded, size: 12, color: AppTheme.warningColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: pct,
                                  minHeight: 6,
                                  backgroundColor: Colors.grey.shade200,
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${(pct * 100).round()}%',
                              style: GoogleFonts.inter(fontSize: 10, color: textSecondary),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          // Review cards
          ..._reviews.asMap().entries.map((entry) {
            final review = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.cardGradients[entry.key % AppTheme.cardGradients.length][0],
                                AppTheme.cardGradients[entry.key % AppTheme.cardGradients.length][1],
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(review['avatar'] as String, style: const TextStyle(fontSize: 22)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                review['name'] as String,
                                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary),
                              ),
                              Text(
                                review['date'] as String,
                                style: GoogleFonts.inter(fontSize: 11, color: textSecondary),
                              ),
                            ],
                          ),
                        ),
                        _buildStars((review['rating'] as int).toDouble(), 14),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      review['text'] as String,
                      style: GoogleFonts.inter(fontSize: 13, color: textSecondary, height: 1.5),
                    ),
                  ],
                ),
              ),
            ).animate(delay: (entry.key * 80).ms).fadeIn(duration: 350.ms).slideY(begin: 0.15, end: 0);
          }),
          if (_isEnrolled && !_hasUserReview)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: GestureDetector(
                onTap: _showWriteReviewSheet,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.rate_review_rounded, color: AppTheme.primaryColor, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Пікір жазу',
                        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 300.ms),
            ),
        ],
      ),
    );
  }

  Widget _buildStars(double rating, double size) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        if (i < rating.floor()) {
          return Icon(Icons.star_rounded, color: AppTheme.warningColor, size: size);
        } else if (i < rating) {
          return Icon(Icons.star_half_rounded, color: AppTheme.warningColor, size: size);
        } else {
          return Icon(Icons.star_outline_rounded, color: Colors.grey.shade300, size: size);
        }
      }),
    );
  }

  // ── BOTTOM BAR ─────────────────────────────────────────────────────────────
  Widget _buildBottomBar(
    BuildContext context,
    Color cardBg,
    Color textPrimary,
    Color textSecondary,
    Color gradStart,
    Color gradEnd,
  ) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.course.isFree
                      ? 'Тегін'
                      : '${widget.course.price.toStringAsFixed(0)} ₸',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: widget.course.isFree ? AppTheme.successColor : textPrimary,
                  ),
                ),
                if (!widget.course.isFree)
                  Text(
                    'толық қолжетімділік үшін',
                    style: GoogleFonts.inter(fontSize: 11, color: textSecondary),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ScaleTransition(
            scale: _enrollButtonScale,
            child: GestureDetector(
              onTap: _isEnrolled ? null : _handleEnroll,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isEnrolled
                        ? [AppTheme.successColor, AppTheme.secondaryColor]
                        : [gradStart, gradEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: (_isEnrolled ? AppTheme.successColor : gradStart).withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isEnrolled ? Icons.play_arrow_rounded : Icons.rocket_launch_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isEnrolled ? 'Жалғастыру' : 'Жазылу',
                      style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 500.ms).slideY(begin: 0.3, end: 0);
  }

  void _showWriteReviewSheet() {
    int selectedRating = 5;
    final reviewCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(height: 20),
                  Text('Пікір жазу', style: GoogleFonts.spaceGrotesk(fontSize: 22, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(widget.course.title, style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textLight), textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  // Star rating selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      return GestureDetector(
                        onTap: () => setSheetState(() => selectedRating = i + 1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            i < selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: AppTheme.warningColor,
                            size: 40,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    selectedRating == 5 ? 'Тамаша!' : selectedRating == 4 ? 'Жақсы' : selectedRating == 3 ? 'Қалыпты' : selectedRating == 2 ? 'Нашар' : 'Өте нашар',
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.warningColor),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: reviewCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Тәжірибеңіз туралы айтып беріңіз...',
                      hintStyle: GoogleFonts.inter(color: Colors.grey.shade400),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppTheme.primaryColor, AppTheme.secondaryColor]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          if (reviewCtrl.text.trim().isEmpty) return;
                          Navigator.pop(ctx);
                          setState(() {
                            _reviews.insert(0, {
                              'name': 'Әлия Бекова',
                              'avatar': '👩‍🎓',
                              'rating': selectedRating,
                              'date': 'Жаңа ғана',
                              'text': reviewCtrl.text.trim(),
                            });
                            _hasUserReview = true;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(children: [
                                const Icon(Icons.check_circle, color: Colors.white),
                                const SizedBox(width: 8),
                                Text('Пікір жарияланды!', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                              ]),
                              backgroundColor: AppTheme.successColor,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text('Жариялау', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAllReviews(Color textPrimary, Color textSecondary, Color cardBg) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          expand: false,
          builder: (_, scrollCtrl) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text('Барлық пікірлер', style: GoogleFonts.spaceGrotesk(fontSize: 22, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text('${_reviews.length}', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _reviews.length,
                    itemBuilder: (_, i) {
                      final review = _reviews[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 3))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(
                                width: 44, height: 44,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: AppTheme.cardGradients[i % AppTheme.cardGradients.length]),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Center(child: Text(review['avatar'] as String, style: const TextStyle(fontSize: 22))),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(review['name'] as String, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                                  Text(review['date'] as String, style: GoogleFonts.inter(fontSize: 11, color: textSecondary)),
                                ],
                              )),
                              _buildStars((review['rating'] as int).toDouble(), 14),
                            ]),
                            const SizedBox(height: 12),
                            Text(review['text'] as String, style: GoogleFonts.inter(fontSize: 13, color: textSecondary, height: 1.5)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _sectionTitle(String title, Color textColor) {
    return Text(
      title,
      style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w700, color: textColor),
    );
  }
}

// ── Grid pattern painter ────────────────────────────────────────────────────
class _GridPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1;
    const spacing = 30.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPatternPainter oldDelegate) => false;
}
