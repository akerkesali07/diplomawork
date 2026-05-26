import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/notification_model.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/notification_tile.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationModel> _notifications = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await DataService().getNotifications();
      if (mounted) setState(() => _notifications = list);
    } catch (_) {}
  }

  Future<void> _markAllRead() async {
    setState(() {
      _notifications = _notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
    });
    try {
      await DataService().markAllNotificationsRead();
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Барлық хабарландырулар оқылды',
          style: GoogleFonts.inter(color: Colors.white),
        ),
        backgroundColor: AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _dismissNotification(String id) async {
    setState(() {
      _notifications.removeWhere((n) => n.id == id);
    });
    try {
      await DataService().deleteNotification(id);
    } catch (_) {}
  }

  Future<void> _markRead(String id) async {
    setState(() {
      _notifications = _notifications.map((n) {
        if (n.id == id) return n.copyWith(isRead: true);
        return n;
      }).toList();
    });
    try {
      await DataService().markNotificationRead(id);
    } catch (_) {}
  }

  bool get _hasUnread => _notifications.any((n) => !n.isRead);

  List<NotificationModel> get _todayNotifications {
    final now = DateTime.now();
    return _notifications.where((n) {
      final diff = now.difference(n.timestamp);
      return diff.inHours < 24;
    }).toList();
  }

  List<NotificationModel> get _yesterdayNotifications {
    final now = DateTime.now();
    return _notifications.where((n) {
      final diff = now.difference(n.timestamp);
      return diff.inHours >= 24 && diff.inHours < 48;
    }).toList();
  }

  List<NotificationModel> get _earlierNotifications {
    final now = DateTime.now();
    return _notifications.where((n) {
      final diff = now.difference(n.timestamp);
      return diff.inHours >= 48;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBg : AppTheme.lightBg;
    final textColor = isDark ? AppTheme.textWhite : AppTheme.textDark;

    final today = _todayNotifications;
    final yesterday = _yesterdayNotifications;
    final earlier = _earlierNotifications;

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
          'Хабарландырулар',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        actions: [
          if (_hasUnread)
            TextButton.icon(
              onPressed: _markAllRead,
              icon: const Icon(Icons.done_all_rounded,
                  color: AppTheme.primaryColor, size: 18),
              label: Text(
                'Барлығын оқу',
                style: GoogleFonts.inter(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: _notifications.isEmpty
          ? _EmptyState(isDark: isDark)
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                if (today.isNotEmpty) ...[
                  _GroupHeader(title: 'Бүгін', isDark: isDark)
                      .animate()
                      .fadeIn(duration: 300.ms),
                  ...today.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final n = entry.value;
                    return NotificationTile(
                      key: Key(n.id),
                      notification: n,
                      onTap: () => _markRead(n.id),
                      onDismiss: () => _dismissNotification(n.id),
                      onMarkRead: !n.isRead ? () => _markRead(n.id) : null,
                    )
                        .animate()
                        .fadeIn(
                          delay: Duration(milliseconds: 100 + idx * 60),
                          duration: 400.ms,
                        )
                        .slideX(begin: 0.1, end: 0);
                  }),
                ],
                if (yesterday.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _GroupHeader(title: 'Кеше', isDark: isDark)
                      .animate()
                      .fadeIn(
                        delay: Duration(
                            milliseconds: 100 + today.length * 60),
                        duration: 300.ms,
                      ),
                  ...yesterday.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final n = entry.value;
                    final baseDelay = 160 + today.length * 60;
                    return NotificationTile(
                      key: Key(n.id),
                      notification: n,
                      onTap: () => _markRead(n.id),
                      onDismiss: () => _dismissNotification(n.id),
                      onMarkRead: !n.isRead ? () => _markRead(n.id) : null,
                    )
                        .animate()
                        .fadeIn(
                          delay: Duration(
                              milliseconds: baseDelay + idx * 60),
                          duration: 400.ms,
                        )
                        .slideX(begin: 0.1, end: 0);
                  }),
                ],
                if (earlier.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _GroupHeader(title: 'Бұрын', isDark: isDark)
                      .animate()
                      .fadeIn(
                        delay: Duration(
                            milliseconds:
                                160 + (today.length + yesterday.length) * 60),
                        duration: 300.ms,
                      ),
                  ...earlier.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final n = entry.value;
                    final baseDelay =
                        220 + (today.length + yesterday.length) * 60;
                    return NotificationTile(
                      key: Key(n.id),
                      notification: n,
                      onTap: () => _markRead(n.id),
                      onDismiss: () => _dismissNotification(n.id),
                      onMarkRead: !n.isRead ? () => _markRead(n.id) : null,
                    )
                        .animate()
                        .fadeIn(
                          delay: Duration(
                              milliseconds: baseDelay + idx * 60),
                          duration: 400.ms,
                        )
                        .slideX(begin: 0.1, end: 0);
                  }),
                ],
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String title;
  final bool isDark;

  const _GroupHeader({required this.title, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isDark;
  const _EmptyState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor.withValues(alpha: 0.15),
                  AppTheme.secondaryColor.withValues(alpha: 0.1),
                ],
              ),
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 48,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
            ),
          )
              .animate()
              .scale(
                begin: const Offset(0.6, 0.6),
                duration: 500.ms,
                curve: Curves.elasticOut,
              )
              .fadeIn(duration: 400.ms),
          const SizedBox(height: 20),
          Text(
            'Хабарландырулар жоқ',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.textWhite : AppTheme.textDark,
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
          const SizedBox(height: 8),
          Text(
            'Барлық хабарландыруларыңыз\nосында көрсетіледі',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppTheme.textLight,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
        ],
      ),
    );
  }
}
