import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../theme/app_theme.dart';
import '../../models/course_model.dart';
import '../../models/category_model.dart';
import '../../services/data_service.dart';
import '../../widgets/course_card.dart';
import '../../widgets/animated_search_bar.dart';
import 'course_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final DataService _dataService = DataService();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<CategoryModel> _categories = [];
  List<CourseModel> _searchResults = [];
  List<String> _recentSearches = [];
  String? _selectedCategoryId;
  bool _isSearching = false;
  bool _isLoadingCategories = true;
  bool _isLoadingResults = false;
  String _currentQuery = '';

  static const _trendingTags = [
    'Flutter',
    'Python',
    'UI/UX',
    'Machine Learning',
    'JavaScript',
    'Kotlin',
    'React',
    'Data Science',
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _searchController.addListener(() {
      final q = _searchController.text.trim();
      if (q != _currentQuery) {
        _currentQuery = q;
        if (q.isEmpty) {
          setState(() {
            _isSearching = false;
            _searchResults = [];
            _selectedCategoryId = null;
          });
        } else {
          _debounceSearch(q);
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await _dataService.getCategories();
      if (mounted) {
        setState(() {
          _categories = cats;
          _isLoadingCategories = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingCategories = false);
    }
  }

  Future<void> _debounceSearch(String query) async {
    setState(() => _isLoadingResults = true);
    await Future.delayed(const Duration(milliseconds: 350));
    if (_currentQuery != query || !mounted) return;
    await _performSearch(query);
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) return;
    setState(() {
      _isSearching = true;
      _isLoadingResults = true;
    });
    try {
      final results = await _dataService.searchCourses(query);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isLoadingResults = false;
          _selectedCategoryId = null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingResults = false);
    }
  }

  void _onSearchSubmit(String query) {
    query = query.trim();
    if (query.isEmpty) return;
    if (!_recentSearches.contains(query)) {
      setState(() {
        _recentSearches = [query, ..._recentSearches.take(4)];
      });
    }
    _performSearch(query);
  }

  Future<void> _onCategoryTap(CategoryModel category) async {
    final newId =
        _selectedCategoryId == category.id ? null : category.id;
    setState(() {
      _selectedCategoryId = newId;
      _isSearching = newId != null;
      _isLoadingResults = newId != null;
    });

    _searchController.clear();
    _currentQuery = '';

    if (newId == null) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    try {
      final results =
          await _dataService.getCoursesByCategory(category.name);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isLoadingResults = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingResults = false);
    }
  }

  void _onTagTap(String tag) {
    _searchController.text = tag;
    _onSearchSubmit(tag);
  }

  void _onRecentSearchTap(String query) {
    _searchController.text = query;
    _onSearchSubmit(query);
  }

  void _removeRecentSearch(String query) {
    setState(() => _recentSearches.remove(query));
  }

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

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Іздеу',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color:
                            isDark ? AppTheme.textWhite : AppTheme.textDark,
                      ),
                    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2),
                    const SizedBox(height: 4),
                    Text(
                      'Өзіңізге сай курсты табыңыз',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? Colors.grey.shade500
                            : AppTheme.textLight,
                      ),
                    ).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 18),
                    AnimatedSearchBar(
                      controller: _searchController,
                      onChanged: (v) {},
                      hintText: 'Курс, тақырып, оқытушы іздеу...',
                    ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1),
                  ],
                ),
              ),
            ),

            if (_isSearching) ...[
              // Search results header
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isLoadingResults
                              ? 'Ізделуде...'
                              : 'Табылғаны: ${_searchResults.length}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppTheme.textWhite
                                : AppTheme.textDark,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          _focusNode.unfocus();
                        },
                        child: const Text(
                          'Тазалау',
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
              ),

              if (_isLoadingResults)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryColor,
                        strokeWidth: 3,
                      ),
                    ),
                  ),
                )
              else if (_searchResults.isEmpty)
                SliverToBoxAdapter(
                  child: _NoResultsState(isDark: isDark),
                )
              else
                SliverPadding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final course = _searchResults[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: AnimationConfiguration.staggeredList(
                            position: i,
                            delay: const Duration(milliseconds: 60),
                            child: SlideAnimation(
                              verticalOffset: 24,
                              child: FadeInAnimation(
                                child: CourseCard(
                                  course: course,
                                  onTap: () => _navigateToCourse(course),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: _searchResults.length,
                    ),
                  ),
                ),
            ] else ...[
              // Recent searches
              if (_recentSearches.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Соңғы іздеулер',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppTheme.textWhite
                                : AppTheme.textDark,
                          ),
                        ),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _recentSearches.clear()),
                          child: const Text(
                            'Өшіру',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    children: _recentSearches.map((q) {
                      return _RecentSearchItem(
                        query: q,
                        isDark: isDark,
                        onTap: () => _onRecentSearchTap(q),
                        onRemove: () => _removeRecentSearch(q),
                      );
                    }).toList(),
                  ),
                ),
              ],

              // Trending tags
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Text(
                    'Танымал тегтер',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color:
                          isDark ? AppTheme.textWhite : AppTheme.textDark,
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _trendingTags.asMap().entries.map((e) {
                      return _TrendingTag(
                        label: e.value,
                        index: e.key,
                        isDark: isDark,
                        onTap: () => _onTagTap(e.value),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // All categories
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                  child: Text(
                    'Барлық санаттар',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color:
                          isDark ? AppTheme.textWhite : AppTheme.textDark,
                    ),
                  ).animate().fadeIn(delay: 250.ms),
                ),
              ),
              if (_isLoadingCategories)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryColor,
                        strokeWidth: 3,
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.3,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final cat = _categories[i];
                        return AnimationConfiguration.staggeredGrid(
                          position: i,
                          columnCount: 2,
                          delay: const Duration(milliseconds: 60),
                          child: ScaleAnimation(
                            child: FadeInAnimation(
                              child: _CategoryGridCard(
                                category: cat,
                                isSelected:
                                    _selectedCategoryId == cat.id,
                                isDark: isDark,
                                onTap: () => _onCategoryTap(cat),
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: _categories.length,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Category grid card ─────────────────────────────────────────────────────

class _CategoryGridCard extends StatelessWidget {
  final CategoryModel category;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _CategoryGridCard({
    required this.category,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  List<Color> _parseGradient() {
    try {
      Color c1 = _hexToColor(category.gradient1);
      Color c2 = _hexToColor(category.gradient2);
      return [c1, c2];
    } catch (_) {
      return AppTheme.gradientPrimary;
    }
  }

  Color _hexToColor(String hex) {
    final cleaned = hex.replaceAll('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _parseGradient();

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? gradient
                : [
                    gradient.first.withValues(alpha: 0.15),
                    gradient.last.withValues(alpha: 0.1),
                  ],
          ),
          border: Border.all(
            color: isSelected
                ? gradient.first
                : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: gradient.first.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                category.icon,
                size: 28,
                color: isSelected ? Colors.white : gradient.first,
              ),
              const Spacer(),
              Text(
                category.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? Colors.white
                      : (isDark
                          ? AppTheme.textWhite
                          : AppTheme.textDark),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                '${category.courseCount} курс',
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.8)
                      : (isDark
                          ? Colors.grey.shade500
                          : AppTheme.textLight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Trending tag chip ──────────────────────────────────────────────────────

class _TrendingTag extends StatelessWidget {
  final String label;
  final int index;
  final bool isDark;
  final VoidCallback onTap;

  const _TrendingTag({
    required this.label,
    required this.index,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isDark
              ? AppTheme.darkCard
              : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.trending_up_rounded,
              size: 14,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? AppTheme.textWhite : AppTheme.textDark,
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(delay: Duration(milliseconds: 200 + index * 50))
          .slideX(begin: -0.1),
    );
  }
}

// ─── Recent search item ─────────────────────────────────────────────────────

class _RecentSearchItem extends StatelessWidget {
  final String query;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _RecentSearchItem({
    required this.query,
    required this.isDark,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.history_rounded,
              size: 18,
              color: isDark ? Colors.grey.shade500 : AppTheme.textLight,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                query,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color:
                      isDark ? AppTheme.textWhite : AppTheme.textDark,
                ),
              ),
            ),
            GestureDetector(
              onTap: onRemove,
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: isDark ? Colors.grey.shade600 : AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── No results state ───────────────────────────────────────────────────────

class _NoResultsState extends StatelessWidget {
  final bool isDark;
  const _NoResultsState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primaryColor.withValues(alpha: 0.08),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Ештеңе табылмады',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.textWhite : AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Сұрауды өзгертіп көріңіз\nнемесе басқа санатты таңдаңыз',
            style: TextStyle(
              fontSize: 14,
              color:
                  isDark ? Colors.grey.shade500 : AppTheme.textLight,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      )
          .animate()
          .fadeIn(duration: 400.ms)
          .scale(begin: const Offset(0.9, 0.9)),
    );
  }
}
