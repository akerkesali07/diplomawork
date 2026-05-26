import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import '../models/course_model.dart';
import '../services/data_service.dart';
import 'course_detail_screen.dart';

class AllCoursesScreen extends StatefulWidget {
  final String title;
  final String? category;

  const AllCoursesScreen({super.key, required this.title, this.category});

  @override
  State<AllCoursesScreen> createState() => _AllCoursesScreenState();
}

class _AllCoursesScreenState extends State<AllCoursesScreen> {
  final DataService _dataService = DataService();
  List<CourseModel> _allCourses = [];
  List<CourseModel> _filtered = [];
  bool _isLoading = true;

  String _priceFilter = 'Барлығы';
  String _levelFilter = 'Барлығы';
  String _sortBy = 'Рейтинг';

  static const _priceOptions = ['Барлығы', 'Тегін', 'Ақылы'];
  static const _levelOptions = ['Барлығы', 'Бастаушы', 'Орташа', 'Жоғары'];
  static const _sortOptions = ['Рейтинг', 'Танымал', 'Жаңа'];

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() => _isLoading = true);
    List<CourseModel> courses;
    if (widget.category != null) {
      courses = await _dataService.getCoursesByCategory(widget.category!);
    } else {
      courses = await _dataService.getAllCourses();
    }
    if (mounted) {
      setState(() {
        _allCourses = courses;
        _applyFilters();
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    List<CourseModel> result = List.from(_allCourses);

    // Price filter
    if (_priceFilter == 'Тегін') result = result.where((c) => c.isFree).toList();
    if (_priceFilter == 'Ақылы') result = result.where((c) => !c.isFree).toList();

    // Level filter
    if (_levelFilter == 'Бастаушы') result = result.where((c) => c.level == CourseLevel.beginner).toList();
    if (_levelFilter == 'Орташа') result = result.where((c) => c.level == CourseLevel.intermediate).toList();
    if (_levelFilter == 'Жоғары') result = result.where((c) => c.level == CourseLevel.advanced).toList();

    // Sort
    if (_sortBy == 'Рейтинг') result.sort((a, b) => b.rating.compareTo(a.rating));
    if (_sortBy == 'Танымал') result.sort((a, b) => b.studentCount.compareTo(a.studentCount));
    // 'Жаңа' — reverse of default order, already fine

    _filtered = result;
  }

  Color _parseHex(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  String _levelLabel(CourseLevel level) {
    switch (level) {
      case CourseLevel.beginner: return 'Бастаушы';
      case CourseLevel.intermediate: return 'Орташа';
      case CourseLevel.advanced: return 'Жоғары';
    }
  }

  Color _levelColor(CourseLevel level) {
    switch (level) {
      case CourseLevel.beginner: return AppTheme.successColor;
      case CourseLevel.intermediate: return AppTheme.warningColor;
      case CourseLevel.advanced: return AppTheme.accentColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppTheme.darkBg : AppTheme.lightBg;
    final cardBg = isDark ? AppTheme.darkCard : Colors.white;
    final textColor = isDark ? AppTheme.textWhite : AppTheme.textDark;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.title,
          style: GoogleFonts.spaceGrotesk(fontSize: 22, fontWeight: FontWeight.w700, color: textColor),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppTheme.gradientPrimary),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_filtered.length}',
                style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter row
          _buildFilters(isDark),
          // Courses list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor, strokeWidth: 3))
                : _filtered.isEmpty
                    ? _buildEmptyState(isDark)
                    : AnimationLimiter(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                          physics: const BouncingScrollPhysics(),
                          itemCount: _filtered.length,
                          itemBuilder: (context, i) {
                            final course = _filtered[i];
                            final g1 = _parseHex(course.gradientStart);
                            final g2 = _parseHex(course.gradientEnd);
                            return AnimationConfiguration.staggeredList(
                              position: i,
                              delay: const Duration(milliseconds: 60),
                              child: SlideAnimation(
                                verticalOffset: 30,
                                child: FadeInAnimation(
                                  child: _CourseListTile(
                                    course: course,
                                    g1: g1,
                                    g2: g2,
                                    levelLabel: _levelLabel(course.level),
                                    levelColor: _levelColor(course.level),
                                    cardBg: cardBg,
                                    textColor: textColor,
                                    isDark: isDark,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course)),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          // Price + Level chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _FilterLabel('Баға:'),
                ..._priceOptions.map((o) => _Chip(
                  label: o,
                  selected: _priceFilter == o,
                  onTap: () => setState(() { _priceFilter = o; _applyFilters(); }),
                )),
                const SizedBox(width: 12),
                _FilterLabel('Деңгей:'),
                ..._levelOptions.map((o) => _Chip(
                  label: o == 'Барлығы' ? 'Кез келген' : o,
                  selected: _levelFilter == o,
                  onTap: () => setState(() { _levelFilter = o; _applyFilters(); }),
                )),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Sort chips
          Row(
            children: [
              _FilterLabel('Сұрыптау:'),
              ..._sortOptions.map((o) => _Chip(
                label: o,
                selected: _sortBy == o,
                onTap: () => setState(() { _sortBy = o; _applyFilters(); }),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 80, color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Курстар табылмады', style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.textWhite : AppTheme.textDark)),
          const SizedBox(height: 8),
          Text('Сүзгілерді өзгертіп көріңіз', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textLight)),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () => setState(() {
              _priceFilter = 'Барлығы'; _levelFilter = 'Барлығы'; _sortBy = 'Рейтинг'; _applyFilters();
            }),
            child: Text('Сүзгілерді тазалау', style: GoogleFonts.inter(color: AppTheme.primaryColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _FilterLabel extends StatelessWidget {
  final String text;
  const _FilterLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Text(text, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textLight)),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: AppTheme.gradientPrimary) : null,
          color: selected ? null : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppTheme.textLight,
          ),
        ),
      ),
    );
  }
}

class _CourseListTile extends StatelessWidget {
  final CourseModel course;
  final Color g1, g2;
  final String levelLabel;
  final Color levelColor;
  final Color cardBg, textColor;
  final bool isDark;
  final VoidCallback onTap;

  const _CourseListTile({
    required this.course,
    required this.g1,
    required this.g2,
    required this.levelLabel,
    required this.levelColor,
    required this.cardBg,
    required this.textColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            // Gradient icon
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [g1, g2], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
              child: Center(child: Text(course.icon, style: const TextStyle(fontSize: 38))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: levelColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(levelLabel, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: levelColor)),
                        ),
                        const Spacer(),
                        if (course.isFree)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.successColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text('Тегін', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.successColor)),
                          )
                        else
                          Text(
                            '${course.price.toStringAsFixed(0)} ₸',
                            style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: textColor),
                          ),
                        const SizedBox(width: 14),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: textColor, height: 1.3),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: AppTheme.warningColor, size: 14),
                        const SizedBox(width: 3),
                        Text(course.rating.toStringAsFixed(1), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
                        const SizedBox(width: 8),
                        Icon(Icons.people_rounded, size: 13, color: isDark ? Colors.grey.shade500 : AppTheme.textLight),
                        const SizedBox(width: 3),
                        Text('${course.studentCount}', style: GoogleFonts.inter(fontSize: 12, color: isDark ? Colors.grey.shade500 : AppTheme.textLight)),
                      ],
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
