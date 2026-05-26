import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/app_theme.dart';
import 'admin_courses_screen.dart';
import 'admin_users_screen.dart';
import 'create_course_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text('Басқару тақтасы', style: GoogleFonts.spaceGrotesk(fontSize: 22, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _StatTile(title: 'Студенттер', value: '1,234', icon: Icons.people_rounded, gradient: AppTheme.gradientPrimary),
                const _StatTile(title: 'Курстар', value: '9', icon: Icons.school_rounded, gradient: AppTheme.gradientCool),
                _StatTile(title: 'Кіріс', value: '₸ 2.4M', icon: Icons.trending_up_rounded, gradient: AppTheme.gradientWarm),
                _StatTile(title: 'Онлайн', value: '847', icon: Icons.wifi_rounded, gradient: AppTheme.gradientOcean),
              ],
            ).animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 24),

            // User growth chart
            Text('Пайдаланушылар өсімі', style: GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          const days = ['Дс', 'Сс', 'Ср', 'Бс', 'Жм', 'Сб', 'Жс'];
                          return Text(days[v.toInt() % 7], style: GoogleFonts.inter(fontSize: 10, color: AppTheme.textLight));
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 120), FlSpot(1, 150), FlSpot(2, 180), FlSpot(3, 160),
                        FlSpot(4, 220), FlSpot(5, 250), FlSpot(6, 280),
                      ],
                      isCurved: true,
                      gradient: const LinearGradient(colors: AppTheme.gradientPrimary),
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppTheme.primaryColor.withValues(alpha: 0.3), AppTheme.primaryColor.withValues(alpha: 0.0)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
            const SizedBox(height: 24),

            // Quick actions
            Row(children: [
              Expanded(child: _ActionCard(
                title: 'Курстар',
                icon: Icons.school_rounded,
                gradient: AppTheme.gradientPrimary,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminCoursesScreen())),
              )),
              const SizedBox(width: 12),
              Expanded(child: _ActionCard(
                title: 'Пайдаланушылар',
                icon: Icons.people_rounded,
                gradient: AppTheme.gradientWarm,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminUsersScreen())),
              )),
              const SizedBox(width: 12),
              Expanded(child: _ActionCard(
                title: 'Жасау',
                icon: Icons.add_circle_rounded,
                gradient: AppTheme.gradientOcean,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateCourseScreen())),
              )),
            ]).animate().fadeIn(delay: 150.ms, duration: 400.ms),
            const SizedBox(height: 24),

            // Recent registrations
            Text('Соңғы тіркелулер', style: GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...[
              {'name': 'Арман Сейтов', 'email': 'arman@mail.kz', 'date': '2 сағат бұрын'},
              {'name': 'Гүлнұр Қасымова', 'email': 'gulnur@mail.kz', 'date': '5 сағат бұрын'},
              {'name': 'Бекзат Оразов', 'email': 'bekzat@mail.kz', 'date': 'Кеше'},
              {'name': 'Динара Ахметова', 'email': 'dinara@mail.kz', 'date': 'Кеше'},
              {'name': 'Нұрсұлтан Жақсыбаев', 'email': 'nursultan@mail.kz', 'date': '2 күн бұрын'},
            ].map((u) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                  child: Text(u['name']![0], style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u['name']!, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(u['email']!, style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textLight)),
                ])),
                Text(u['date']!, style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textLight)),
              ]),
            )),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _ActionCard({required this.title, required this.icon, required this.gradient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: gradient[0].withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 8),
          Text(title, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final List<Color> gradient;

  const _StatTile({required this.title, required this.value, required this.icon, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: gradient[0].withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: GoogleFonts.spaceGrotesk(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
            Text(title, style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
          ]),
        ],
      ),
    );
  }
}
