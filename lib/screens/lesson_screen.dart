import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/course_model.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';

class LessonScreen extends StatefulWidget {
  final LessonModel lesson;
  final String courseId;

  const LessonScreen({super.key, required this.lesson, required this.courseId});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool _isCompleted = false;

  // Quiz state
  int _currentQuestionIndex = 0;
  int? _selectedAnswer;
  bool _answered = false;
  int _correctAnswers = 0;
  bool _quizFinished = false;

  // Video state
  bool _isPlaying = false;
  double _videoProgress = 0.0;

  // Assignment state
  final _assignmentController = TextEditingController();

  @override
  void dispose() {
    _assignmentController.dispose();
    super.dispose();
  }

  Future<void> _completeLesson() async {
    try {
      await DataService().markLessonComplete(widget.courseId, widget.lesson.id);
    } catch (_) {}
    if (!mounted) return;
    setState(() => _isCompleted = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.check_circle, color: Colors.white),
          const SizedBox(width: 8),
          Text('Сабақ аяқталды!', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        ]),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(widget.lesson.title, style: GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
        actions: [
          if (_isCompleted)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(Icons.check_circle, color: AppTheme.successColor),
            ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: AppTheme.gradientPrimary),
            ),
          ),
          Expanded(child: _buildContent()),
          if (!_isCompleted && !_quizFinished) _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (widget.lesson.type) {
      case LessonType.video:
        return _buildVideoContent();
      case LessonType.article:
        return _buildArticleContent();
      case LessonType.quiz:
        return _quizFinished ? _buildQuizResults() : _buildQuizContent();
      case LessonType.assignment:
        return _buildAssignmentContent();
    }
  }

  // ─── VIDEO ──────────────────────────────────────────────────────────────
  Widget _buildVideoContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fake video player
          Container(
            height: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _isPlaying = !_isPlaying;
                        if (_isPlaying) _simulateProgress();
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: _isPlaying ? 0.0 : 0.2),
                      ),
                      child: Icon(
                        _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                ),
                // Time stamps
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _videoProgress,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                          minHeight: 4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDuration(Duration(seconds: (_videoProgress * widget.lesson.duration.inSeconds).round())),
                            style: GoogleFonts.inter(color: Colors.white70, fontSize: 12),
                          ),
                          Row(
                            children: [
                              Icon(Icons.speed_rounded, color: Colors.white70, size: 16),
                              const SizedBox(width: 4),
                              Text('1x', style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
                              const SizedBox(width: 16),
                              Icon(Icons.fullscreen_rounded, color: Colors.white70, size: 20),
                            ],
                          ),
                          Text(
                            _formatDuration(widget.lesson.duration),
                            style: GoogleFonts.inter(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_isPlaying)
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('LIVE', style: GoogleFonts.inter(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                  ).animate().fadeIn(),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
          const SizedBox(height: 24),
          Text(widget.lesson.title, style: GoogleFonts.spaceGrotesk(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'Ұзақтығы: ${_formatDuration(widget.lesson.duration)}',
            style: GoogleFonts.inter(color: AppTheme.textLight, fontSize: 14),
          ),
          const SizedBox(height: 16),
          if (widget.lesson.content.isNotEmpty)
            Text(widget.lesson.content, style: GoogleFonts.inter(fontSize: 15, height: 1.6, color: AppTheme.textDark)),
        ],
      ),
    );
  }

  void _simulateProgress() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted || !_isPlaying) return false;
      setState(() {
        _videoProgress = (_videoProgress + 0.005).clamp(0.0, 1.0);
      });
      return _videoProgress < 1.0;
    });
  }

  // ─── ARTICLE ────────────────────────────────────────────────────────────
  Widget _buildArticleContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppTheme.primaryColor.withValues(alpha: 0.1), AppTheme.secondaryColor.withValues(alpha: 0.05)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Icon(Icons.article_rounded, color: AppTheme.primaryColor),
              const SizedBox(width: 12),
              Text('Мақала', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
              const Spacer(),
              Text(_formatDuration(widget.lesson.duration), style: GoogleFonts.inter(color: AppTheme.textLight, fontSize: 13)),
            ]),
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 20),
          ...widget.lesson.content.split('\n').map((line) {
            if (line.startsWith('# ')) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12, top: 8),
                child: Text(line.substring(2), style: GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              );
            } else if (line.startsWith('## ')) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8, top: 16),
                child: Text(line.substring(3), style: GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
              );
            } else if (line.isEmpty) {
              return const SizedBox(height: 8);
            } else {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(line, style: GoogleFonts.inter(fontSize: 15, height: 1.7, color: AppTheme.textDark)),
              );
            }
          }),
        ],
      ),
    );
  }

  // ─── QUIZ ───────────────────────────────────────────────────────────────
  Widget _buildQuizContent() {
    final questions = widget.lesson.quiz ?? [];
    if (questions.isEmpty) {
      return Center(child: Text('Сұрақтар жоқ', style: GoogleFonts.inter(color: AppTheme.textLight)));
    }
    final q = questions[_currentQuestionIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress
          Row(children: [
            Text('Сұрақ ${_currentQuestionIndex + 1} / ${questions.length}',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.primaryColor)),
            const Spacer(),
            Text('$_correctAnswers дұрыс', style: GoogleFonts.inter(fontSize: 13, color: AppTheme.successColor)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / questions.length,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 24),
          // Question
          Text(q.question, style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w700))
              .animate(key: ValueKey('q_$_currentQuestionIndex'))
              .fadeIn(duration: 300.ms)
              .slideX(begin: 0.1),
          const SizedBox(height: 20),
          // Options
          ...List.generate(q.options.length, (i) {
            final isSelected = _selectedAnswer == i;
            final isCorrect = i == q.correctIndex;
            Color bgColor = Colors.white;
            Color borderColor = Colors.grey.shade200;
            Color textColor = AppTheme.textDark;

            if (_answered) {
              if (isCorrect) {
                bgColor = AppTheme.successColor.withValues(alpha: 0.1);
                borderColor = AppTheme.successColor;
              } else if (isSelected && !isCorrect) {
                bgColor = AppTheme.accentColor.withValues(alpha: 0.1);
                borderColor = AppTheme.accentColor;
              }
            } else if (isSelected) {
              bgColor = AppTheme.primaryColor.withValues(alpha: 0.1);
              borderColor = AppTheme.primaryColor;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: _answered ? null : () => setState(() => _selectedAnswer = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor, width: 2),
                  ),
                  child: Row(children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? AppTheme.primaryColor : Colors.grey.shade100,
                      ),
                      child: Center(child: Text(
                        String.fromCharCode(65 + i),
                        style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: isSelected ? Colors.white : AppTheme.textLight),
                      )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(q.options[i], style: GoogleFonts.inter(fontSize: 15, color: textColor))),
                    if (_answered && isCorrect) Icon(Icons.check_circle, color: AppTheme.successColor),
                    if (_answered && isSelected && !isCorrect) Icon(Icons.cancel, color: AppTheme.accentColor),
                  ]),
                ),
              ).animate(key: ValueKey('opt_${_currentQuestionIndex}_$i'))
                  .fadeIn(delay: Duration(milliseconds: 100 * i), duration: 300.ms)
                  .slideX(begin: 0.05),
            );
          }),
          if (_answered && q.explanation != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.lightbulb_outline, color: AppTheme.warningColor, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(q.explanation!, style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textDark, height: 1.4))),
              ]),
            ).animate().fadeIn(duration: 300.ms),
          ],
          const SizedBox(height: 20),
          if (!_answered && _selectedAnswer != null)
            _buildGradientButton('Жауап беру', () {
              setState(() {
                _answered = true;
                if (_selectedAnswer == q.correctIndex) _correctAnswers++;
              });
            })
          else if (_answered)
            _buildGradientButton(
              _currentQuestionIndex < questions.length - 1 ? 'Келесі сұрақ' : 'Нәтижені көрсету',
              () {
                if (_currentQuestionIndex < questions.length - 1) {
                  setState(() {
                    _currentQuestionIndex++;
                    _selectedAnswer = null;
                    _answered = false;
                  });
                } else {
                  setState(() => _quizFinished = true);
                  _completeLesson();
                }
              },
            ),
        ],
      ),
    );
  }

  Widget _buildQuizResults() {
    final total = widget.lesson.quiz?.length ?? 1;
    final pct = (_correctAnswers / total * 100).round();
    final passed = pct >= 60;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: passed ? AppTheme.gradientPrimary : [AppTheme.accentColor, AppTheme.warningColor]),
                boxShadow: [BoxShadow(color: (passed ? AppTheme.primaryColor : AppTheme.accentColor).withValues(alpha: 0.3), blurRadius: 30, spreadRadius: 5)],
              ),
              child: Center(
                child: Text('$pct%', style: GoogleFonts.spaceGrotesk(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ).animate().scale(begin: const Offset(0.5, 0.5), duration: 500.ms, curve: Curves.elasticOut),
            const SizedBox(height: 24),
            Text(
              passed ? 'Тамаша!' : 'Тағы да көріңіз',
              style: GoogleFonts.spaceGrotesk(fontSize: 28, fontWeight: FontWeight.w700),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 8),
            Text(
              'Дұрыс жауаптар: $_correctAnswers / $total',
              style: GoogleFonts.inter(fontSize: 16, color: AppTheme.textLight),
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 32),
            if (!passed)
              _buildGradientButton('Қайта өту', () {
                setState(() {
                  _currentQuestionIndex = 0;
                  _selectedAnswer = null;
                  _answered = false;
                  _correctAnswers = 0;
                  _quizFinished = false;
                  _isCompleted = false;
                });
              }),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Курсқа оралу', style: GoogleFonts.inter(color: AppTheme.primaryColor, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  // ─── ASSIGNMENT ─────────────────────────────────────────────────────────
  Widget _buildAssignmentContent() {
    final wordCount = _assignmentController.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppTheme.warningColor.withValues(alpha: 0.1), AppTheme.accentColor.withValues(alpha: 0.05)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Icon(Icons.assignment_rounded, color: AppTheme.warningColor),
              const SizedBox(width: 12),
              Text('Тәжірибелік тапсырма', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppTheme.warningColor)),
            ]),
          ),
          const SizedBox(height: 20),
          Text(widget.lesson.title, style: GoogleFonts.spaceGrotesk(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Text(widget.lesson.content, style: GoogleFonts.inter(fontSize: 15, height: 1.6, color: AppTheme.textDark)),
          const SizedBox(height: 24),
          Text('Жауабыңыз:', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 12),
          TextField(
            controller: _assignmentController,
            maxLines: 8,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Жауабыңызды осында жазыңыз...',
              hintStyle: GoogleFonts.inter(color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2)),
            ),
          ),
          const SizedBox(height: 8),
          Text('Сөздер саны: $wordCount', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textLight)),
          const SizedBox(height: 20),
          _buildGradientButton('Жіберу', wordCount < 3 ? null : () {
            _completeLesson();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Тапсырма жіберілді!', style: GoogleFonts.inter()),
                backgroundColor: AppTheme.successColor,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── BOTTOM BAR ─────────────────────────────────────────────────────────
  Widget _buildBottomBar() {
    if (widget.lesson.type == LessonType.quiz) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: _buildGradientButton('Сабақты аяқтау', _completeLesson),
      ),
    );
  }

  Widget _buildGradientButton(String label, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: onPressed != null
              ? const LinearGradient(colors: [AppTheme.primaryColor, AppTheme.secondaryColor])
              : LinearGradient(colors: [Colors.grey.shade300, Colors.grey.shade300]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: onPressed != null ? [BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))] : [],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          child: Text(label, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
