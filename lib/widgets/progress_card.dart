import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../models/course_model.dart';
import '../models/progress_model.dart';
import '../theme/app_theme.dart';

Color _hexToColor(String hex) {
  final buffer = StringBuffer();
  if (hex.length == 7) buffer.write('ff');
  buffer.write(hex.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}

class ProgressCard extends StatelessWidget {
  final CourseModel course;
  final CourseProgress progress;
  final VoidCallback onTap;

  const ProgressCard({
    super.key,
    required this.course,
    required this.progress,
    required this.onTap,
  });

  String _formatLastAccessed(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final gradStart = _hexToColor(course.gradientStart);
    final gradEnd = _hexToColor(course.gradientEnd);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final percent = progress.overallProgress.clamp(0.0, 1.0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDark ? AppTheme.darkCard : Colors.white,
          boxShadow: [
            BoxShadow(
              color: gradStart.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            children: [
              // Colored top accent line
              Container(
                height: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [gradStart, gradEnd],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Circular progress with emoji
                    CircularPercentIndicator(
                      radius: 38,
                      lineWidth: 5,
                      percent: percent,
                      animation: true,
                      animationDuration: 800,
                      animateFromLastPercent: true,
                      backgroundColor: gradStart.withValues(alpha: 0.15),
                      linearGradient: LinearGradient(
                        colors: [gradStart, gradEnd],
                      ),
                      circularStrokeCap: CircularStrokeCap.round,
                      center: Text(
                        course.icon,
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Course info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 13,
                                color: AppTheme.textLight,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Last accessed ${_formatLastAccessed(progress.lastAccessed)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textLight,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // Lessons progress text
                          Row(
                            children: [
                              Text(
                                '${progress.completedLessons}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: gradStart,
                                ),
                              ),
                              Text(
                                ' / ${progress.totalLessons} lessons',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textLight,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${(percent * 100).toInt()}%',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: gradStart,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          // Linear progress bar
                          LinearPercentIndicator(
                            padding: EdgeInsets.zero,
                            percent: percent,
                            lineHeight: 6,
                            animation: true,
                            animationDuration: 800,
                            animateFromLastPercent: true,
                            backgroundColor: gradStart.withValues(alpha: 0.12),
                            linearGradient: LinearGradient(
                              colors: [gradStart, gradEnd],
                            ),
                            barRadius: const Radius.circular(10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Continue button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: GestureDetector(
                  onTap: onTap,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [gradStart, gradEnd],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: gradStart.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Continue Learning',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
