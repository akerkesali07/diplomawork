import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/app_theme.dart';
import '../../models/user_model.dart';
import '../../services/data_service.dart';
import 'settings_screen.dart';
import 'certificate_screen.dart';
import 'notifications_screen.dart';
import 'login_screen.dart';
import 'leaderboard_screen.dart';
import 'support_screen.dart';
import 'admin/admin_dashboard_screen.dart';
import '../../main.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DataService _dataService = DataService();
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final user = await _dataService.getCurrentUser();
      if (mounted) setState(() { _user = user; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Әкімші';
      case UserRole.instructor:
        return 'Оқытушы';
      case UserRole.student:
        return 'Студент';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryColor,
                strokeWidth: 3,
              ),
            )
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      // Header with gradient
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: AppTheme.gradientPrimary,
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(36),
                            bottomRight: Radius.circular(36),
                          ),
                        ),
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                                20, 20, 20, 36),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Профиль',
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.settings_rounded,
                                        color: Colors.white,
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => SettingsScreen(
                                              themeModeNotifier: EduSpaceApp.themeNotifier,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                // Avatar
                                Container(
                                  width: 88,
                                  height: 88,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                        Colors.white.withValues(alpha: 0.25),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.5),
                                      width: 2.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      (_user?.name.isNotEmpty == true)
                                          ? _user!.name[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        fontSize: 38,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ).animate().scale(
                                      delay: 100.ms,
                                      duration: 400.ms,
                                      curve: Curves.elasticOut,
                                    ),
                                const SizedBox(height: 14),
                                Text(
                                  _user?.name ?? '',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ).animate().fadeIn(delay: 150.ms),
                                const SizedBox(height: 4),
                                Text(
                                  _user?.email ?? '',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color:
                                        Colors.white.withValues(alpha: 0.8),
                                  ),
                                ).animate().fadeIn(delay: 200.ms),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 5),
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.white.withValues(alpha: 0.2),
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _roleLabel(
                                        _user?.role ?? UserRole.student),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ).animate().fadeIn(delay: 250.ms),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Admin panel button
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen())),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)]),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [BoxShadow(color: const Color(0xFF667eea).withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
                            ),
                            child: Row(children: [
                              const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 24),
                              const SizedBox(width: 12),
                              const Expanded(child: Text('Басқару тақтасы', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15))),
                              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
                            ]),
                          ),
                        ),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),

                      const SizedBox(height: 28),

                      // Stats row
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            _StatCard(
                              label: 'Курстар',
                              value:
                                  '${_user?.enrolledCourseIds.length ?? 0}',
                              icon: Icons.school_rounded,
                              gradient: AppTheme.gradientPrimary,
                              isDark: isDark,
                            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
                            const SizedBox(width: 12),
                            _StatCard(
                              label: 'Ұпай',
                              value: '${_user?.totalPoints ?? 0}',
                              icon: Icons.stars_rounded,
                              gradient: AppTheme.gradientWarm,
                              isDark: isDark,
                            ).animate().fadeIn(delay: 380.ms).slideY(begin: 0.2),
                            const SizedBox(width: 12),
                            _StatCard(
                              label: 'Сериясы',
                              value: '${_user?.streak ?? 0}к',
                              icon: Icons.local_fire_department_rounded,
                              gradient: AppTheme.gradientSunset,
                              isDark: isDark,
                            ).animate().fadeIn(delay: 460.ms).slideY(begin: 0.2),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Menu items
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Баптаулар',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppTheme.textWhite
                                    : AppTheme.textDark,
                              ),
                            ).animate().fadeIn(delay: 350.ms),
                            const SizedBox(height: 14),
                            ..._menuItems(isDark).asMap().entries.map(
                              (e) => _MenuItem(
                                item: e.value,
                                isDark: isDark,
                              ).animate().fadeIn(
                                    delay: Duration(
                                        milliseconds: 400 + e.key * 60),
                                  ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _showEditProfile() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        final nameCtrl = TextEditingController(text: _user?.name ?? '');
        final emailCtrl = TextEditingController(text: _user?.email ?? '');
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text('Профильді өңдеу', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Аты', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
            const SizedBox(height: 12),
            TextField(controller: emailCtrl, decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Профиль жаңартылды!'), backgroundColor: AppTheme.successColor));
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('Сақтау', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        );
      },
    );
  }

  Future<void> _showCertificates() async {
    final certs = await _dataService.getCertificates();
    if (!mounted) return;
    if (certs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Сертификаттарыңыз әлі жоқ')));
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => CertificateScreen(certificate: certs.first)));
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Шығу?', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Аккаунттан шынымен шыққыңыз келе ме?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Бас тарту')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
            },
            child: const Text('Шығу', style: TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  List<_MenuItemData> _menuItems(bool isDark) => [
        _MenuItemData(
          icon: Icons.person_outline_rounded,
          label: 'Профильді өңдеу',
          color: AppTheme.primaryColor,
          onTap: _showEditProfile,
        ),
        _MenuItemData(
          icon: Icons.notifications_outlined,
          label: 'Хабарландырулар',
          color: AppTheme.secondaryColor,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
        ),
        _MenuItemData(
          icon: Icons.workspace_premium_outlined,
          label: 'Менің сертификаттарым',
          color: AppTheme.warningColor,
          onTap: _showCertificates,
        ),
        _MenuItemData(
          icon: Icons.leaderboard_rounded,
          label: 'Рейтинг',
          color: AppTheme.warningColor,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
        ),
        _MenuItemData(
          icon: Icons.help_outline_rounded,
          label: 'Қолдау',
          color: Colors.blueGrey,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportScreen())),
        ),
        _MenuItemData(
          icon: Icons.logout_rounded,
          label: 'Шығу',
          color: AppTheme.accentColor,
          onTap: _showLogoutDialog,
          isDestructive: true,
        ),
      ];
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final List<Color> gradient;
  final bool isDark;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.gradient,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: gradient),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: isDark ? AppTheme.textWhite : AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color:
                    isDark ? Colors.grey.shade500 : AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItemData {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuItemData({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.isDestructive = false,
  });
}

class _MenuItem extends StatelessWidget {
  final _MenuItemData item;
  final bool isDark;

  const _MenuItem({required this.item, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, color: item.color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: item.isDestructive
                      ? AppTheme.accentColor
                      : (isDark ? AppTheme.textWhite : AppTheme.textDark),
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
