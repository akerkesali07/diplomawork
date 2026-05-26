import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _messageCtrl = TextEditingController();
  String _selectedSubject = 'Техникалық сұрақ';
  int? _expandedFaq;

  static const List<Map<String, String>> _faqItems = [
    {
      'q': 'Курсқа қалай жазылуға болады?',
      'a':
          'Қажетті курсты ашып, «Жазылу» түймесін басыңыз. Тегін курстарға қол жеткізу бірден ашылады. Ақылы курстар үшін төлем қажет болады.',
    },
    {
      'q': 'Сертификатты қалай алуға болады?',
      'a':
          'Сертификат курстың барлық сабақтарынан өтіп, қорытынды тестті сәтті тапсырғаннан кейін автоматты түрде беріледі. Сертификаттарды «Профиль → Менің сертификаттарым» бөлімінен табуға болады.',
    },
    {
      'q': 'Өз қарқыныммен оқуға бола ма?',
      'a':
          'Иә! Барлық курстар кез келген уақытта қолжетімді. Сіз кез келген уақытта бастап, тоқтатып, жалғастыра аласыз. Ілгерілеу автоматты түрде сақталады.',
    },
    {
      'q': 'Тест жүйесі қалай жұмыс істейді?',
      'a':
          'Әр блоктан кейін бірнеше жауап нұсқалары бар тест күтеді. Өту үшін кемінде 60% жинау керек. Сәтсіз болған жағдайда шексіз қайта тапсыруға болады.',
    },
    {
      'q': 'Материалдан қате тапсам не істеуім керек?',
      'a':
          'Төмендегі кері байланыс формасы арқылы курс атауы мен қателі сабақты көрсете отырып бізге жазыңыз. Біз 2 жұмыс күні ішінде түзетеміз.',
    },
    {
      'q': 'Интерфейс тілін қалай өзгертуге болады?',
      'a':
          '«Профиль → Баптаулар → Тіл» бөліміне өтіп, қажетті тілді таңдаңыз. Өзгеріс бірден қолданылады.',
    },
    {
      'q': 'Бейне сабақтарды офлайн көру үшін жүктеуге бола ма?',
      'a':
          'Сабақтарды жүктеу функциясы Premium жоспарының жазылушыларына қолжетімді. Жүктелген сабақтар 30 күн сақталады.',
    },
  ];

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppTheme.darkBg : AppTheme.lightBg;
    final card = isDark ? AppTheme.darkCard : Colors.white;
    final text = isDark ? AppTheme.textWhite : AppTheme.textDark;

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Gradient header
          SliverAppBar(
            expandedHeight: 140,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.primaryColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppTheme.gradientCool,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -20,
                      right: -20,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                    const Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Қолдау',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Көмекке әрқашан дайынбыз',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Contact cards
                  _buildSectionHeader('Бізбен байланысу', Icons.contact_support_rounded, AppTheme.gradientPrimary, isDark)
                      .animate().fadeIn(delay: 50.ms).slideY(begin: 0.1),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _ContactCard(
                        icon: Icons.email_rounded,
                        label: 'Email',
                        value: 'support@\neduspace.kz',
                        gradient: AppTheme.gradientPrimary,
                        onTap: () => _showSnack(context, 'support@eduspace.kz'),
                      ).animate().fadeIn(delay: 100.ms).scale(begin: const Offset(0.9, 0.9)),
                      const SizedBox(width: 12),
                      _ContactCard(
                        icon: Icons.telegram,
                        label: 'Telegram',
                        value: '@eduspace_\nsupport',
                        gradient: [const Color(0xFF0088cc), const Color(0xFF29b6f6)],
                        onTap: () => _showSnack(context, '@eduspace_support'),
                      ).animate().fadeIn(delay: 150.ms).scale(begin: const Offset(0.9, 0.9)),
                      const SizedBox(width: 12),
                      _ContactCard(
                        icon: Icons.phone_rounded,
                        label: 'Телефон',
                        value: '+7 777\n123 45 67',
                        gradient: AppTheme.gradientWarm,
                        onTap: () => _showSnack(context, '+7 777 123 45 67'),
                      ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.9, 0.9)),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Working hours
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.successColor.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppTheme.successColor, Color(0xFF4CAF50)]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.access_time_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Қолдау қызметінің жұмыс уақыты',
                                style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14, color: text)),
                            Text('Дс–Жм: 9:00–18:00 (UTC+5)',
                                style: GoogleFonts.inter(fontSize: 12, color: isDark ? Colors.grey.shade400 : AppTheme.textLight)),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 250.ms),

                  const SizedBox(height: 28),

                  // FAQ
                  _buildSectionHeader('Жиі қойылатын сұрақтар', Icons.help_outline_rounded, AppTheme.gradientWarm, isDark)
                      .animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 12),
                  ..._faqItems.asMap().entries.map((e) {
                    final isExpanded = _expandedFaq == e.key;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isExpanded
                              ? AppTheme.primaryColor.withValues(alpha: 0.4)
                              : Colors.transparent,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => setState(() => _expandedFaq = isExpanded ? null : e.key),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(colors: AppTheme.gradientPrimary),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${e.key + 1}',
                                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          e.value['q']!,
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: text,
                                          ),
                                        ),
                                      ),
                                      AnimatedRotation(
                                        turns: isExpanded ? 0.5 : 0,
                                        duration: const Duration(milliseconds: 250),
                                        child: Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: isExpanded ? AppTheme.primaryColor : AppTheme.textLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (isExpanded) ...[
                                    const SizedBox(height: 12),
                                    const Divider(height: 1),
                                    const SizedBox(height: 12),
                                    Text(
                                      e.value['a']!,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        height: 1.6,
                                        color: isDark ? Colors.grey.shade400 : AppTheme.textLight,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: Duration(milliseconds: 320 + e.key * 50));
                  }),

                  const SizedBox(height: 28),

                  // Write a message form
                  _buildSectionHeader('Бізге жазу', Icons.send_rounded, AppTheme.gradientSunset, isDark)
                      .animate().fadeIn(delay: 400.ms),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Тақырып', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: text)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedSubject,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: isDark ? AppTheme.darkBg : Colors.grey.shade50,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          items: [
                            'Техникалық сұрақ',
                            'Курс бойынша сұрақ',
                            'Төлем мәселесі',
                            'Сертификат',
                            'Басқа',
                          ].map((s) => DropdownMenuItem(value: s, child: Text(s, style: GoogleFonts.inter(fontSize: 14)))).toList(),
                          onChanged: (v) => setState(() => _selectedSubject = v!),
                        ),
                        const SizedBox(height: 16),
                        Text('Хабарлама', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: text)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _messageCtrl,
                          maxLines: 5,
                          decoration: InputDecoration(
                            hintText: 'Сұрағыңызды толығырақ сипаттаңыз...',
                            hintStyle: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 13),
                            filled: true,
                            fillColor: isDark ? AppTheme.darkBg : Colors.grey.shade50,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: AppTheme.gradientPrimary),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
                            ),
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                              label: Text('Жіберу', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white)),
                              onPressed: () {
                                if (_messageCtrl.text.trim().isEmpty) {
                                  _showSnack(context, 'Хабарламаны енгізіңіз');
                                  return;
                                }
                                _messageCtrl.clear();
                                _showSnack(context, 'Хабарлама жіберілді! 24 сағат ішінде жауап береміз.');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.1),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, List<Color> gradient, bool isDark) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradient),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: isDark ? AppTheme.textWhite : AppTheme.textDark,
          ),
        ),
      ],
    );
  }

  void _showSnack(BuildContext ctx, String msg) {
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _ContactCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: gradient.first.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, height: 1.4),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
