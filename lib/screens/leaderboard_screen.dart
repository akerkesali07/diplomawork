import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/app_theme.dart';
import '../../services/data_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final DataService _dataService = DataService();
  List<Map<String, dynamic>> _leaderboard = [];
  bool _isLoading = true;
  String _currentUserId = 'u1';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = await _dataService.getCurrentUser();
      final leaderboard = await _dataService.getLeaderboard();
      if (mounted) {
        setState(() {
          _currentUserId = user?.id ?? '';
          _leaderboard = leaderboard;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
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
                _buildAppBar(isDark),
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      _buildPodium(isDark),
                      const SizedBox(height: 28),
                      _buildFullList(isDark),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppTheme.gradientPrimary,
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
        ),
        child: FlexibleSpaceBar(
          centerTitle: true,
          title: Text(
            'Рейтинг',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textWhite,
            ),
          ),
          titlePadding: const EdgeInsets.only(bottom: 16),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.textWhite),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.emoji_events_outlined, color: AppTheme.textWhite),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildPodium(bool isDark) {
    if (_leaderboard.length < 3) return const SizedBox.shrink();

    final first = _leaderboard[0];
    final second = _leaderboard[1];
    final third = _leaderboard[2];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd place
          Expanded(
            child: _buildPodiumItem(
              data: second,
              rank: 2,
              height: 130,
              medalColor: const Color(0xFFC0C0C0),
              gradientColors: AppTheme.gradientOcean,
              isDark: isDark,
            )
                .animate()
                .fadeIn(delay: 300.ms, duration: 500.ms)
                .slideY(begin: 0.3, end: 0, delay: 300.ms, duration: 500.ms),
          ),
          const SizedBox(width: 8),
          // 1st place
          Expanded(
            child: _buildPodiumItem(
              data: first,
              rank: 1,
              height: 160,
              medalColor: const Color(0xFFFFD700),
              gradientColors: AppTheme.gradientWarm,
              isDark: isDark,
            )
                .animate()
                .fadeIn(delay: 100.ms, duration: 500.ms)
                .slideY(begin: 0.3, end: 0, delay: 100.ms, duration: 500.ms),
          ),
          const SizedBox(width: 8),
          // 3rd place
          Expanded(
            child: _buildPodiumItem(
              data: third,
              rank: 3,
              height: 110,
              medalColor: const Color(0xFFCD7F32),
              gradientColors: AppTheme.gradientSunset,
              isDark: isDark,
            )
                .animate()
                .fadeIn(delay: 500.ms, duration: 500.ms)
                .slideY(begin: 0.3, end: 0, delay: 500.ms, duration: 500.ms),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumItem({
    required Map<String, dynamic> data,
    required int rank,
    required double height,
    required Color medalColor,
    required List<Color> gradientColors,
    required bool isDark,
  }) {
    final bool isCurrentUser = data['userId'] == _currentUserId;
    final String rankEmoji = rank == 1
        ? '👑'
        : rank == 2
            ? '🥈'
            : '🥉';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Crown / Medal icon
        Text(
          rankEmoji,
          style: const TextStyle(fontSize: 28),
        ),
        const SizedBox(height: 4),
        // Avatar circle
        Container(
          width: rank == 1 ? 72 : 60,
          height: rank == 1 ? 72 : 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: gradientColors),
            border: Border.all(
              color: medalColor,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: gradientColors[0].withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              data['avatar'] ?? '?',
              style: GoogleFonts.spaceGrotesk(
                fontSize: rank == 1 ? 28 : 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.textWhite,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Name
        Text(
          data['name'] ?? '',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: isCurrentUser ? FontWeight.w700 : FontWeight.w600,
            color: isCurrentUser
                ? AppTheme.primaryColor
                : (isDark ? AppTheme.textWhite : AppTheme.textDark),
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        // Points
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: medalColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${data['points']} ұпай',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: medalColor == const Color(0xFFC0C0C0)
                  ? (isDark ? Colors.grey.shade300 : Colors.grey.shade700)
                  : medalColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Podium base
        Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                gradientColors[0].withValues(alpha: 0.8),
                gradientColors[1].withValues(alpha: 0.6),
              ],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            boxShadow: [
              BoxShadow(
                color: gradientColors[0].withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '#$rank',
              style: GoogleFonts.spaceGrotesk(
                fontSize: rank == 1 ? 32 : 26,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFullList(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Барлық қатысушылар',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? AppTheme.textWhite : AppTheme.textDark,
            ),
          ).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 12),
          ...List.generate(_leaderboard.length, (index) {
            final item = _leaderboard[index];
            final isCurrentUser = item['userId'] == _currentUserId;
            final rank = item['rank'] ?? (index + 1);

            return _buildListTile(
              data: item,
              rank: rank,
              isCurrentUser: isCurrentUser,
              isDark: isDark,
              index: index,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildListTile({
    required Map<String, dynamic> data,
    required int rank,
    required bool isCurrentUser,
    required bool isDark,
    required int index,
  }) {
    final Color rankColor = rank == 1
        ? const Color(0xFFFFD700)
        : rank == 2
            ? const Color(0xFFC0C0C0)
            : rank == 3
                ? const Color(0xFFCD7F32)
                : AppTheme.textLight;

    final List<Color> avatarGradient = AppTheme.cardGradients[index % AppTheme.cardGradients.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isCurrentUser
            ? LinearGradient(
                colors: [
                  AppTheme.gradientPrimary[0].withValues(alpha: 0.15),
                  AppTheme.gradientPrimary[1].withValues(alpha: 0.08),
                ],
              )
            : null,
        color: isCurrentUser
            ? null
            : (isDark ? AppTheme.darkCard : AppTheme.lightCard),
        border: isCurrentUser
            ? GradientBoxBorder(
                gradient: const LinearGradient(
                  colors: AppTheme.gradientPrimary,
                ),
                width: 2,
              )
            : Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.04),
                width: 1,
              ),
        boxShadow: [
          if (isCurrentUser)
            BoxShadow(
              color: AppTheme.primaryColor.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          else
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Rank number
            SizedBox(
              width: 32,
              child: rank <= 3
                  ? Text(
                      rank == 1
                          ? '🥇'
                          : rank == 2
                              ? '🥈'
                              : '🥉',
                      style: const TextStyle(fontSize: 22),
                      textAlign: TextAlign.center,
                    )
                  : Text(
                      '#$rank',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppTheme.textWhite : AppTheme.textDark,
                      ),
                      textAlign: TextAlign.center,
                    ),
            ),
            const SizedBox(width: 12),
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: avatarGradient),
                boxShadow: [
                  BoxShadow(
                    color: avatarGradient[0].withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  data['avatar'] ?? '?',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textWhite,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          data['name'] ?? '',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: isCurrentUser ? FontWeight.w700 : FontWeight.w600,
                            color: isCurrentUser
                                ? AppTheme.primaryColor
                                : (isDark ? AppTheme.textWhite : AppTheme.textDark),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCurrentUser) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Сіз',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (rank <= 3) ...[
                    const SizedBox(height: 2),
                    Text(
                      rank == 1
                          ? 'Рейтинг көшбасшысы'
                          : rank == 2
                              ? 'Күміс жүлдегер'
                              : 'Қола жүлдегер',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: rankColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Points
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isCurrentUser
                    ? AppTheme.primaryColor.withValues(alpha: 0.12)
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : Colors.grey.withValues(alpha: 0.08)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: isCurrentUser
                        ? AppTheme.primaryColor
                        : AppTheme.warningColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${data['points']}',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isCurrentUser
                          ? AppTheme.primaryColor
                          : (isDark ? AppTheme.textWhite : AppTheme.textDark),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(
          delay: Duration(milliseconds: 100 + (index * 80)),
          duration: 400.ms,
        )
        .slideY(
          begin: 0.15,
          end: 0,
          delay: Duration(milliseconds: 100 + (index * 80)),
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

/// A custom border that renders a gradient instead of a solid color.
class GradientBoxBorder extends BoxBorder {
  final Gradient gradient;
  final double width;

  const GradientBoxBorder({
    required this.gradient,
    this.width = 1.0,
  });

  @override
  BorderSide get top => BorderSide.none;

  @override
  BorderSide get bottom => BorderSide.none;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);

  @override
  bool get isUniform => true;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    final Paint paint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;

    final RRect rRect = borderRadius != null
        ? borderRadius.toRRect(rect).deflate(width / 2)
        : RRect.fromRectAndRadius(
            rect.deflate(width / 2),
            Radius.zero,
          );

    canvas.drawRRect(rRect, paint);
  }

  @override
  ShapeBorder scale(double t) => GradientBoxBorder(
        gradient: gradient,
        width: width * t,
      );
}
