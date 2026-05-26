import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'change_password_screen.dart';
import 'support_screen.dart';

class SettingsScreen extends StatefulWidget {
  final ValueNotifier<ThemeMode>? themeModeNotifier;

  const SettingsScreen({super.key, this.themeModeNotifier});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _studyReminders = true;
  bool _darkTheme = false;

  @override
  void initState() {
    super.initState();
    if (widget.themeModeNotifier != null) {
      _darkTheme =
          widget.themeModeNotifier!.value == ThemeMode.dark;
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showPolicyDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 18)),
        content: SingleChildScrollView(
          child: Text(content, style: GoogleFonts.inter(fontSize: 14, height: 1.6, color: AppTheme.textLight)),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Түсінікті', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog() {
    final languages = ['Қазақша', 'Русский', 'English'];
    String selected = 'Қазақша';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Тілді таңдаңыз', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: languages.map((lang) => RadioListTile<String>(
              title: Text(lang, style: GoogleFonts.inter()),
              value: lang,
              groupValue: selected,
              activeColor: AppTheme.primaryColor,
              onChanged: (v) => setS(() => selected = v!),
            )).toList(),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Бас тарту', style: GoogleFonts.inter(color: AppTheme.textLight))),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _showSnackBar('Тіл өзгертілді: $selected');
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: Text('Сақтау', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showLogoutDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Аккаунттан шығу?',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Шынымен шыққыңыз келе ме? Ілгерілеуіңіз сақталады.',
          style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textLight),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Бас тарту',
              style: GoogleFonts.inter(color: AppTheme.textLight),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              'Шығу',
              style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBg : AppTheme.lightBg;
    final cardColor = isDark ? AppTheme.darkCard : Colors.white;
    final textColor = isDark ? AppTheme.textWhite : AppTheme.textDark;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
        ),
        title: Text(
          'Баптаулар',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // Account section
          _SectionHeader(
            icon: Icons.person_rounded,
            title: 'Аккаунт',
            gradient: AppTheme.gradientPrimary,
            isDark: isDark,
          ).animate().fadeIn(delay: 50.ms, duration: 400.ms),
          _SettingsCard(
            isDark: isDark,
            cardColor: cardColor,
            children: [
              _SettingsTile(
                icon: Icons.edit_rounded,
                title: 'Профильді өңдеу',
                iconColor: AppTheme.primaryColor,
                isDark: isDark,
                onTap: () => _showSnackBar('Өңдеу үшін профильді ашыңыз'),
              ),
              _Divider(isDark: isDark),
              _SettingsTile(
                icon: Icons.lock_outline_rounded,
                title: 'Құпиясөзді өзгерту',
                iconColor: AppTheme.secondaryColor,
                isDark: isDark,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
              ),
              _Divider(isDark: isDark),
              _SettingsTile(
                icon: Icons.language_rounded,
                title: 'Тіл',
                iconColor: AppTheme.warningColor,
                trailing: Text(
                  'Қазақша',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppTheme.textLight,
                  ),
                ),
                isDark: isDark,
                onTap: () => _showLanguageDialog(),
              ),
            ],
          ).animate().fadeIn(delay: 100.ms, duration: 400.ms),

          const SizedBox(height: 20),

          // Notifications section
          _SectionHeader(
            icon: Icons.notifications_rounded,
            title: 'Хабарландырулар',
            gradient: AppTheme.gradientWarm,
            isDark: isDark,
          ).animate().fadeIn(delay: 150.ms, duration: 400.ms),
          _SettingsCard(
            isDark: isDark,
            cardColor: cardColor,
            children: [
              _SwitchTile(
                icon: Icons.notifications_active_rounded,
                title: 'Push-хабарландырулар',
                iconColor: AppTheme.accentColor,
                value: _pushNotifications,
                isDark: isDark,
                onChanged: (v) => setState(() => _pushNotifications = v),
              ),
              _Divider(isDark: isDark),
              _SwitchTile(
                icon: Icons.email_rounded,
                title: 'Email-хабарландырулар',
                iconColor: AppTheme.primaryColor,
                value: _emailNotifications,
                isDark: isDark,
                onChanged: (v) => setState(() => _emailNotifications = v),
              ),
              _Divider(isDark: isDark),
              _SwitchTile(
                icon: Icons.alarm_rounded,
                title: 'Оқу туралы еске салулар',
                iconColor: AppTheme.warningColor,
                value: _studyReminders,
                isDark: isDark,
                onChanged: (v) => setState(() => _studyReminders = v),
              ),
            ],
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

          const SizedBox(height: 20),

          // Appearance section
          _SectionHeader(
            icon: Icons.palette_rounded,
            title: 'Сыртқы түрі',
            gradient: AppTheme.gradientCool,
            isDark: isDark,
          ).animate().fadeIn(delay: 250.ms, duration: 400.ms),
          _SettingsCard(
            isDark: isDark,
            cardColor: cardColor,
            children: [
              _SwitchTile(
                icon: Icons.dark_mode_rounded,
                title: 'Қараңғы режим',
                iconColor: const Color(0xFF667eea),
                value: _darkTheme,
                isDark: isDark,
                onChanged: (v) {
                  setState(() => _darkTheme = v);
                  if (widget.themeModeNotifier != null) {
                    widget.themeModeNotifier!.value =
                        v ? ThemeMode.dark : ThemeMode.light;
                  }
                },
              ),
            ],
          ).animate().fadeIn(delay: 300.ms, duration: 400.ms),

          const SizedBox(height: 20),

          // Support section
          _SectionHeader(
            icon: Icons.help_outline_rounded,
            title: 'Қолдау',
            gradient: AppTheme.gradientSunset,
            isDark: isDark,
          ).animate().fadeIn(delay: 325.ms, duration: 400.ms),
          _SettingsCard(
            isDark: isDark,
            cardColor: cardColor,
            children: [
              _SettingsTile(
                icon: Icons.support_agent_rounded,
                title: 'Қолдау орталығы',
                iconColor: AppTheme.accentColor,
                isDark: isDark,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportScreen())),
              ),
            ],
          ).animate().fadeIn(delay: 350.ms, duration: 400.ms),

          const SizedBox(height: 20),

          // About section
          _SectionHeader(
            icon: Icons.info_outline_rounded,
            title: 'Қолданба туралы',
            gradient: [AppTheme.secondaryColor, AppTheme.successColor],
            isDark: isDark,
          ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
          _SettingsCard(
            isDark: isDark,
            cardColor: cardColor,
            children: [
              _SettingsTile(
                icon: Icons.verified_rounded,
                title: 'Нұсқа',
                iconColor: AppTheme.successColor,
                trailing: Text(
                  '1.0.0',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppTheme.textLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                isDark: isDark,
                onTap: null,
              ),
              _Divider(isDark: isDark),
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Құпиялылық саясаты',
                iconColor: AppTheme.primaryColor,
                isDark: isDark,
                onTap: () => _showPolicyDialog('Құпиялылық саясаты',
                    'EduSpace қолданбаның жұмысын қамтамасыз ету үшін қажетті деректерді ғана жинайды. Біз сіздің деректеріңізді сіздің келісіміңізсіз үшінші тұлғаларға бермейміз. Деректер ҚР заңнамасына сәйкес қорғалған серверлерде сақталады.'),
              ),
              _Divider(isDark: isDark),
              _SettingsTile(
                icon: Icons.description_outlined,
                title: 'Пайдалану шарттары',
                iconColor: AppTheme.secondaryColor,
                isDark: isDark,
                onTap: () => _showPolicyDialog('Пайдалану шарттары',
                    'EduSpace қолданбасын пайдалана отырып, сіз біздің ережелерімізге келісесіз. Оқу материалдарын рұқсатсыз тарату тыйым салынады. Сертификаттар жарамды және платформа арқылы тексерілуі мүмкін. Біз пайдаланушыларға хабарлай отырып шарттарды өзгерту құқығын өзімізге қалдырамыз.'),
              ),
            ],
          ).animate().fadeIn(delay: 400.ms, duration: 400.ms),

          const SizedBox(height: 24),

          // Logout button
          GestureDetector(
            onTap: _showLogoutDialog,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppTheme.accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.accentColor.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.logout_rounded,
                      color: AppTheme.accentColor, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    'Шығу',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accentColor,
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 450.ms, duration: 400.ms),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Color> gradient;
  final bool isDark;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.gradient,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.textWhite : AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;
  final Color cardColor;

  const _SettingsCard({
    required this.children,
    required this.isDark,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color iconColor;
  final Widget? trailing;
  final bool isDark;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.iconColor,
    this.trailing,
    required this.isDark,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: isDark ? AppTheme.textWhite : AppTheme.textDark,
        ),
      ),
      trailing: trailing ??
          (onTap != null
              ? Icon(Icons.chevron_right_rounded,
                  color: AppTheme.textLight, size: 20)
              : null),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color iconColor;
  final bool value;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.iconColor,
    required this.value,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: isDark ? AppTheme.textWhite : AppTheme.textDark,
        ),
      ),
      trailing: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 52,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: value
              ? const LinearGradient(colors: AppTheme.gradientPrimary)
              : null,
          color: value ? null : Colors.grey.shade300,
        ),
        child: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.white,
          activeTrackColor: Colors.transparent,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: Colors.transparent,
          trackOutlineColor:
              const WidgetStatePropertyAs<Color>(Colors.transparent),
        ),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}

class _Divider extends StatelessWidget {
  final bool isDark;
  const _Divider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 68,
      endIndent: 16,
      color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.grey.shade100,
    );
  }
}

// Helper class for WidgetStateProperty
class WidgetStatePropertyAs<T> implements WidgetStateProperty<T> {
  final T value;
  const WidgetStatePropertyAs(this.value);

  @override
  T resolve(Set<WidgetState> states) => value;
}
