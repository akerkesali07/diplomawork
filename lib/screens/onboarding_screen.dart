import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../theme/app_theme.dart';
import 'login_screen.dart';

// ---------------------------------------------------------------------------
// Data model for each onboarding page
// ---------------------------------------------------------------------------
class _OnboardingPage {
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final List<_FloatingIcon> icons;

  const _OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.icons,
  });
}

class _FloatingIcon {
  final IconData icon;
  final double size;
  final double top;
  final double left;
  final Color color;
  final double floatAmplitude;
  final int floatDurationMs;
  final double rotationTurns;

  const _FloatingIcon({
    required this.icon,
    required this.size,
    required this.top,
    required this.left,
    required this.color,
    this.floatAmplitude = 12,
    this.floatDurationMs = 2000,
    this.rotationTurns = 0,
  });
}

// ---------------------------------------------------------------------------
// Page definitions
// ---------------------------------------------------------------------------
const List<_OnboardingPage> _pages = [
  _OnboardingPage(
    title: 'Білім әлемін ашыңыз',
    subtitle:
        'Әлемнің үздік оқытушыларынан мыңдаған курстар сізді күтуде. '
        'Білім жолыңызды бүгін бастаңыз.',
    gradientColors: [Color(0xFF6C63FF), Color(0xFF9B59B6), Color(0xFF3498DB)],
    icons: [
      _FloatingIcon(
        icon: Icons.auto_stories_rounded,
        size: 90,
        top: 0.10,
        left: 0.50,
        color: Colors.white,
        floatAmplitude: 14,
        floatDurationMs: 2400,
      ),
      _FloatingIcon(
        icon: Icons.lightbulb_rounded,
        size: 52,
        top: 0.05,
        left: 0.10,
        color: Color(0xFFFFD700),
        floatAmplitude: 10,
        floatDurationMs: 1900,
        rotationTurns: 0.05,
      ),
      _FloatingIcon(
        icon: Icons.science_rounded,
        size: 44,
        top: 0.30,
        left: 0.75,
        color: Color(0xFF4ECDC4),
        floatAmplitude: 16,
        floatDurationMs: 2100,
        rotationTurns: -0.04,
      ),
      _FloatingIcon(
        icon: Icons.calculate_rounded,
        size: 38,
        top: 0.55,
        left: 0.08,
        color: Color(0xFFFF6B6B),
        floatAmplitude: 8,
        floatDurationMs: 2600,
      ),
      _FloatingIcon(
        icon: Icons.psychology_rounded,
        size: 48,
        top: 0.60,
        left: 0.72,
        color: Color(0xFFFFC3A0),
        floatAmplitude: 12,
        floatDurationMs: 2200,
        rotationTurns: 0.06,
      ),
      _FloatingIcon(
        icon: Icons.language_rounded,
        size: 34,
        top: 0.18,
        left: 0.25,
        color: Colors.white60,
        floatAmplitude: 9,
        floatDurationMs: 1700,
      ),
    ],
  ),
  _OnboardingPage(
    title: 'Өз қарқыныңызбен оқыңыз',
    subtitle:
        'Дәрістерді көріңіз, тесттерден өтіп, тапсырмаларды өзіңізге қолайлы '
        'уақытта орындаңыз — мерзім мен шектеулерсіз.',
    gradientColors: [Color(0xFF4ECDC4), Color(0xFF2ECC71), Color(0xFF1ABC9C)],
    icons: [
      _FloatingIcon(
        icon: Icons.play_circle_filled_rounded,
        size: 90,
        top: 0.10,
        left: 0.48,
        color: Colors.white,
        floatAmplitude: 12,
        floatDurationMs: 2300,
      ),
      _FloatingIcon(
        icon: Icons.timer_rounded,
        size: 50,
        top: 0.06,
        left: 0.12,
        color: Color(0xFFFFD700),
        floatAmplitude: 14,
        floatDurationMs: 2000,
        rotationTurns: -0.05,
      ),
      _FloatingIcon(
        icon: Icons.headphones_rounded,
        size: 46,
        top: 0.32,
        left: 0.76,
        color: Color(0xFFFF6B6B),
        floatAmplitude: 10,
        floatDurationMs: 2500,
      ),
      _FloatingIcon(
        icon: Icons.laptop_mac_rounded,
        size: 42,
        top: 0.54,
        left: 0.06,
        color: Colors.white70,
        floatAmplitude: 8,
        floatDurationMs: 1800,
        rotationTurns: 0.03,
      ),
      _FloatingIcon(
        icon: Icons.bar_chart_rounded,
        size: 38,
        top: 0.60,
        left: 0.70,
        color: Color(0xFFFFC3A0),
        floatAmplitude: 11,
        floatDurationMs: 2100,
      ),
      _FloatingIcon(
        icon: Icons.star_rounded,
        size: 30,
        top: 0.20,
        left: 0.28,
        color: Color(0xFFFFD700),
        floatAmplitude: 7,
        floatDurationMs: 1600,
        rotationTurns: 0.1,
      ),
    ],
  ),
  _OnboardingPage(
    title: 'Сертификат алыңыз',
    subtitle:
        'Курстарды аяқтап, ресми сертификаттар алыңыз. Олар сіздің түйіндемеңіз '
        'бен мансаптық мүмкіндіктеріңіздің құнын арттырады.',
    gradientColors: [Color(0xFFFF6B6B), Color(0xFFFF8E53), Color(0xFFFFC107)],
    icons: [
      _FloatingIcon(
        icon: Icons.workspace_premium_rounded,
        size: 90,
        top: 0.10,
        left: 0.48,
        color: Colors.white,
        floatAmplitude: 13,
        floatDurationMs: 2200,
      ),
      _FloatingIcon(
        icon: Icons.emoji_events_rounded,
        size: 54,
        top: 0.05,
        left: 0.10,
        color: Color(0xFFFFD700),
        floatAmplitude: 11,
        floatDurationMs: 2000,
        rotationTurns: -0.06,
      ),
      _FloatingIcon(
        icon: Icons.verified_rounded,
        size: 44,
        top: 0.32,
        left: 0.76,
        color: Color(0xFF4ECDC4),
        floatAmplitude: 15,
        floatDurationMs: 2400,
      ),
      _FloatingIcon(
        icon: Icons.military_tech_rounded,
        size: 40,
        top: 0.55,
        left: 0.07,
        color: Colors.white70,
        floatAmplitude: 9,
        floatDurationMs: 1900,
        rotationTurns: 0.04,
      ),
      _FloatingIcon(
        icon: Icons.card_membership_rounded,
        size: 38,
        top: 0.60,
        left: 0.72,
        color: Color(0xFFFFC3A0),
        floatAmplitude: 10,
        floatDurationMs: 2100,
      ),
      _FloatingIcon(
        icon: Icons.grade_rounded,
        size: 32,
        top: 0.19,
        left: 0.24,
        color: Color(0xFFFFD700),
        floatAmplitude: 7,
        floatDurationMs: 1700,
        rotationTurns: 0.08,
      ),
    ],
  ),
];

// ---------------------------------------------------------------------------
// OnboardingScreen
// ---------------------------------------------------------------------------
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Full-screen PageView
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, index) =>
                _OnboardingPageView(page: _pages[index], pageIndex: index),
          ),

          // Top skip button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 16),
                child: TextButton(
                  onPressed: _complete,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    'Өткізіп жіберу',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Bottom controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomControls(
              currentPage: _currentPage,
              pageCount: _pages.length,
              pageController: _pageController,
              onNext: _nextPage,
              onSkip: _complete,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Individual onboarding page
// ---------------------------------------------------------------------------
class _OnboardingPageView extends StatelessWidget {
  final _OnboardingPage page;
  final int pageIndex;

  const _OnboardingPageView({required this.page, required this.pageIndex});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: page.gradientColors,
        ),
      ),
      child: Stack(
        children: [
          // Decorative background arcs
          _BackgroundArcs(colors: page.gradientColors),

          // Floating icons
          ...page.icons.map(
            (fi) => _FloatingIconWidget(fi: fi, size: size),
          ),

          // Central large semi-transparent circle behind main icon
          Positioned(
            top: size.height * 0.08,
            left: size.width * 0.5 - 80,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            )
                .animate(key: ValueKey('bg_circle_$pageIndex'))
                .fadeIn(duration: 500.ms)
                .scaleXY(begin: 0.7, end: 1.0, duration: 600.ms, curve: Curves.easeOut),
          ),

          // Text content at the bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 160,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    page.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.2,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.20),
                          offset: const Offset(0, 3),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  )
                      .animate(key: ValueKey('title_$pageIndex'))
                      .fadeIn(delay: 200.ms, duration: 500.ms)
                      .slideY(
                        begin: 0.4,
                        end: 0,
                        delay: 200.ms,
                        duration: 500.ms,
                        curve: Curves.easeOut,
                      ),
                  const SizedBox(height: 16),
                  Text(
                    page.subtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.88),
                      height: 1.6,
                    ),
                  )
                      .animate(key: ValueKey('sub_$pageIndex'))
                      .fadeIn(delay: 350.ms, duration: 500.ms)
                      .slideY(
                        begin: 0.4,
                        end: 0,
                        delay: 350.ms,
                        duration: 500.ms,
                        curve: Curves.easeOut,
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Floating icon widget with independent animation
// ---------------------------------------------------------------------------
class _FloatingIconWidget extends StatelessWidget {
  final _FloatingIcon fi;
  final Size size;

  const _FloatingIconWidget({required this.fi, required this.size});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: size.height * fi.top,
      left: size.width * fi.left - fi.size / 2,
      child: Icon(fi.icon, size: fi.size, color: fi.color)
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(
            begin: 0,
            end: -fi.floatAmplitude,
            duration: Duration(milliseconds: fi.floatDurationMs),
            curve: Curves.easeInOut,
          )
          .then()
          .moveY(
            begin: -fi.floatAmplitude,
            end: 0,
            duration: Duration(milliseconds: fi.floatDurationMs),
            curve: Curves.easeInOut,
          ),
    );
  }
}

// ---------------------------------------------------------------------------
// Decorative background arcs
// ---------------------------------------------------------------------------
class _BackgroundArcs extends StatelessWidget {
  final List<Color> colors;
  const _BackgroundArcs({required this.colors});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ArcPainter(colors: colors),
      child: const SizedBox.expand(),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final List<Color> colors;
  _ArcPainter({required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Top-right decorative arc
    paint.color = Colors.white.withValues(alpha: 0.06);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width + 40, -40),
        width: size.width * 0.9,
        height: size.width * 0.9,
      ),
      math.pi * 0.6,
      math.pi * 0.9,
      false,
      paint,
    );

    // Bottom-left decorative blob
    paint.color = Colors.white.withValues(alpha: 0.05);
    canvas.drawCircle(
      Offset(-size.width * 0.1, size.height * 0.9),
      size.width * 0.4,
      paint,
    );

    // Small accent dot top-left
    paint.color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.25),
      40,
      paint,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Bottom controls bar
// ---------------------------------------------------------------------------
class _BottomControls extends StatelessWidget {
  final int currentPage;
  final int pageCount;
  final PageController pageController;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const _BottomControls({
    required this.currentPage,
    required this.pageCount,
    required this.pageController,
    required this.onNext,
    required this.onSkip,
  });

  bool get _isLast => currentPage == pageCount - 1;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 40),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Page indicator
          SmoothPageIndicator(
            controller: pageController,
            count: pageCount,
            effect: ExpandingDotsEffect(
              activeDotColor: Colors.white,
              dotColor: Colors.white.withValues(alpha: 0.40),
              dotHeight: 8,
              dotWidth: 8,
              expansionFactor: 3.5,
              spacing: 6,
            ),
          ),

          const SizedBox(height: 28),

          // Next / Get Started button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isLast ? 'Бастау' : 'Келесі',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isLast
                        ? Icons.rocket_launch_rounded
                        : Icons.arrow_forward_rounded,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
