import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

class AchievementBadge extends StatefulWidget {
  final String title;
  final IconData icon;
  final bool isUnlocked;
  final Color color;
  final double size;
  final bool showGlow;

  const AchievementBadge({
    super.key,
    required this.title,
    required this.icon,
    required this.isUnlocked,
    required this.color,
    this.size = 72,
    this.showGlow = true,
  });

  @override
  State<AchievementBadge> createState() => _AchievementBadgeState();
}

class _AchievementBadgeState extends State<AchievementBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    if (widget.isUnlocked && widget.showGlow) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(AchievementBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isUnlocked && widget.showGlow) {
      _glowController.repeat(reverse: true);
    } else {
      _glowController.stop();
      _glowController.reset();
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeSize = widget.size;
    final iconSize = badgeSize * 0.42;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            return Container(
              width: badgeSize + 16,
              height: badgeSize + 16,
              decoration: widget.isUnlocked && widget.showGlow
                  ? BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: widget.color
                              .withValues(alpha: 0.35 * _glowAnimation.value),
                          blurRadius: 20 * _glowAnimation.value,
                          spreadRadius: 4 * _glowAnimation.value,
                        ),
                        BoxShadow(
                          color: widget.color
                              .withValues(alpha: 0.15 * _glowAnimation.value),
                          blurRadius: 40 * _glowAnimation.value,
                          spreadRadius: 8,
                        ),
                      ],
                    )
                  : null,
              child: child,
            );
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer ring for unlocked badges
              if (widget.isUnlocked)
                Container(
                  width: badgeSize + 16,
                  height: badgeSize + 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.color.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                ),
              // Main badge circle
              Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: widget.isUnlocked
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            widget.color,
                            widget.color.withValues(alpha: 0.7),
                            HSLColor.fromColor(widget.color)
                                .withLightness(
                                  (HSLColor.fromColor(widget.color).lightness -
                                          0.1)
                                      .clamp(0.0, 1.0),
                                )
                                .toColor(),
                          ],
                        )
                      : null,
                  color: widget.isUnlocked
                      ? null
                      : (isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                  boxShadow: widget.isUnlocked
                      ? [
                          BoxShadow(
                            color: widget.color.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  children: [
                    // Shine highlight for unlocked badges
                    if (widget.isUnlocked)
                      Positioned(
                        top: badgeSize * 0.08,
                        left: badgeSize * 0.12,
                        child: Container(
                          width: badgeSize * 0.3,
                          height: badgeSize * 0.15,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                      ),
                    // Icon
                    Center(
                      child: Icon(
                        widget.isUnlocked
                            ? widget.icon
                            : Icons.lock_outline_rounded,
                        size: widget.isUnlocked ? iconSize : iconSize * 0.85,
                        color: widget.isUnlocked
                            ? Colors.white
                            : (isDark
                                ? Colors.grey.shade600
                                : Colors.grey.shade400),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
            .animate()
            .scale(
              begin: const Offset(0.7, 0.7),
              end: const Offset(1.0, 1.0),
              duration: 500.ms,
              curve: Curves.elasticOut,
            )
            .fadeIn(duration: 300.ms),
        const SizedBox(height: 10),
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight:
                widget.isUnlocked ? FontWeight.w700 : FontWeight.w500,
            color: widget.isUnlocked
                ? (isDark ? AppTheme.textWhite : AppTheme.textDark)
                : AppTheme.textLight,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (widget.isUnlocked)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Unlocked',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: widget.color,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
