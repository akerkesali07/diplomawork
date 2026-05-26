import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/app_theme.dart';
import '../../models/user_model.dart';
import '../../services/data_service.dart';
import 'home_screen.dart';
import 'my_courses_screen.dart';
import 'search_screen.dart';
import 'profile_screen.dart';
import 'admin/create_course_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  UserModel? _currentUser;

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.home_rounded, label: 'Басты бет'),
    _NavItem(icon: Icons.school_rounded, label: 'Менің курстарым'),
    _NavItem(icon: Icons.search_rounded, label: 'Іздеу'),
    _NavItem(icon: Icons.person_rounded, label: 'Профиль'),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await DataService().getCurrentUser();
    if (mounted) setState(() => _currentUser = user);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    HapticFeedback.lightImpact();
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  bool get _isAdminOrInstructor {
    return _currentUser?.role == UserRole.admin ||
        _currentUser?.role == UserRole.instructor;
  }

  void _onFabTap() {
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateCourseScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          HomeScreen(),
          MyCoursesScreen(),
          SearchScreen(),
          ProfileScreen(),
        ],
      ),
      floatingActionButton: _isAdminOrInstructor
          ? _AnimatedFab(onTap: _onFabTap)
                .animate()
                .scale(
                  delay: 400.ms,
                  duration: 500.ms,
                  curve: Curves.elasticOut,
                )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _CustomBottomNavBar(
        currentIndex: _currentIndex,
        items: _navItems,
        onTap: _onNavTap,
        isDark: isDark,
        hasFloatingButton: _isAdminOrInstructor,
      ),
    );
  }
}

class _AnimatedFab extends StatefulWidget {
  final VoidCallback onTap;

  const _AnimatedFab({required this.onTap});

  @override
  State<_AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<_AnimatedFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (_, child) => Transform.scale(
          scale: _scaleAnim.value,
          child: child,
        ),
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppTheme.gradientPrimary,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withValues(alpha: 0.45),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}

class _CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;
  final bool isDark;
  final bool hasFloatingButton;

  const _CustomBottomNavBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
    required this.isDark,
    required this.hasFloatingButton,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? AppTheme.darkCard : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 68,
          child: Row(
            children: _buildChildren(),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildChildren() {
    Widget itemAt(int i) => Expanded(
          child: _NavBarItem(
            item: items[i],
            isSelected: currentIndex == i,
            isDark: isDark,
            onTap: () => onTap(i),
          ),
        );

    if (!hasFloatingButton) {
      return List.generate(items.length, itemAt);
    }
    // Split items into halves around centered FAB gap.
    final mid = items.length ~/ 2;
    return [
      for (int i = 0; i < mid; i++) itemAt(i),
      const SizedBox(width: 58),
      for (int i = mid; i < items.length; i++) itemAt(i),
    ];
  }
}

class _NavBarItem extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.item,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              width: isSelected ? 44 : 24,
              height: 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: isSelected
                    ? const LinearGradient(colors: AppTheme.gradientPrimary)
                    : null,
                color: isSelected ? null : Colors.transparent,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedScale(
              scale: isSelected ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: Icon(
                item.icon,
                size: 24,
                color: isSelected
                    ? AppTheme.primaryColor
                    : (isDark ? Colors.grey.shade500 : AppTheme.textLight),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected
                    ? AppTheme.primaryColor
                    : (isDark ? Colors.grey.shade500 : AppTheme.textLight),
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
