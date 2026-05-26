import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/data_service.dart';
import '../../models/course_model.dart';
import 'create_course_screen.dart';

class AdminCoursesScreen extends StatefulWidget {
  const AdminCoursesScreen({super.key});

  @override
  State<AdminCoursesScreen> createState() => _AdminCoursesScreenState();
}

class _AdminCoursesScreenState extends State<AdminCoursesScreen> {
  List<CourseModel> _courses = [];
  final Map<String, bool> _activeStates = {};

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final courses = await DataService().getAllCourses();
    setState(() {
      _courses = courses;
      for (final c in courses) {
        _activeStates[c.id] = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text('Курстарды басқару', style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateCourseScreen())),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Жаңа курс', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _courses.length,
        itemBuilder: (context, i) {
          final course = _courses[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(colors: [AppTheme.primaryColor.withValues(alpha: 0.1), AppTheme.secondaryColor.withValues(alpha: 0.1)]),
                  ),
                  child: Center(child: Text(course.icon, style: const TextStyle(fontSize: 24))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.title, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Row(children: [
                        Icon(Icons.people, size: 14, color: AppTheme.textLight),
                        const SizedBox(width: 4),
                        Text('${course.studentCount}', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textLight)),
                        const SizedBox(width: 12),
                        Icon(Icons.star_rounded, size: 14, color: AppTheme.warningColor),
                        const SizedBox(width: 4),
                        Text('${course.rating}', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textLight)),
                      ]),
                    ],
                  ),
                ),
                Switch(
                  value: _activeStates[course.id] ?? true,
                  onChanged: (v) => setState(() => _activeStates[course.id] = v),
                  activeColor: AppTheme.successColor,
                ),
                IconButton(
                  icon: const Icon(Icons.edit_rounded, size: 20, color: AppTheme.primaryColor),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CreateCourseScreen(course: course))),
                ),
                IconButton(
                  icon: Icon(Icons.delete_rounded, size: 20, color: AppTheme.accentColor),
                  onPressed: () => _confirmDelete(course),
                ),
              ],
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: 50 * i), duration: 300.ms);
        },
      ),
    );
  }

  void _confirmDelete(CourseModel course) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Курсты жою?', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
        content: Text('"${course.title}" курсын шынымен жойғыңыз келе ме?', style: GoogleFonts.inter()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Бас тарту', style: GoogleFonts.inter())),
          TextButton(
            onPressed: () {
              setState(() => _courses.removeWhere((c) => c.id == course.id));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Курс жойылды'), backgroundColor: AppTheme.accentColor, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              );
            },
            child: Text('Жою', style: GoogleFonts.inter(color: AppTheme.accentColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
