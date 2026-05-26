import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/course_model.dart';
import '../../services/api_client.dart';
import '../../services/data_service.dart';

class CreateCourseScreen extends StatefulWidget {
  final CourseModel? course;
  const CreateCourseScreen({super.key, this.course});

  @override
  State<CreateCourseScreen> createState() => _CreateCourseScreenState();
}

class _CreateCourseScreenState extends State<CreateCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;

  String _selectedCategory = 'Бағдарламалау';
  int _selectedLevel = 0;
  bool _isFree = true;
  String _selectedIcon = '📚';
  int _selectedGradient = 0;
  final List<Map<String, String>> _lessons = [];

  bool get _isEditing => widget.course != null;

  final _emojis = ['📚', '📱', '🎨', '🐍', '💼', '🇬🇧', '📐', '⚛️', '⚗️', '🖼️', '🎵', '📸', '🧠', '💻', '🎮', '🌐'];
  final _gradients = [
    [const Color(0xFF6C63FF), const Color(0xFF4ECDC4)],
    [const Color(0xFFFF6B6B), const Color(0xFFFFBE0B)],
    [const Color(0xFF667eea), const Color(0xFF764ba2)],
    [const Color(0xFFf093fb), const Color(0xFFf5576c)],
    [const Color(0xFF4facfe), const Color(0xFF00f2fe)],
    [const Color(0xFF43e97b), const Color(0xFF38f9d7)],
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.course?.title ?? '');
    _descriptionController = TextEditingController(text: widget.course?.description ?? '');
    _priceController = TextEditingController(text: widget.course?.price.toString() ?? '0');
    if (widget.course != null) {
      _selectedCategory = widget.course!.category;
      _selectedIcon = widget.course!.icon;
      _isFree = widget.course!.isFree;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(_isEditing ? 'Курсты өңдеу' : 'Курс жасау', style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Негізгі ақпарат'),
              const SizedBox(height: 12),
              _buildField('Курс атауы', _titleController, 'Атауын енгізіңіз', validator: (v) => v!.isEmpty ? 'Міндетті өріс' : null),
              const SizedBox(height: 16),
              _buildField('Сипаттама', _descriptionController, 'Курс сипаттамасы', maxLines: 4),
              const SizedBox(height: 16),

              // Category dropdown
              Text('Санат', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              FutureBuilder(
                future: DataService().getCategories(),
                builder: (context, snapshot) {
                  final categories = snapshot.data ?? [];
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade200)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: categories.any((c) => c.name == _selectedCategory) ? _selectedCategory : (categories.isNotEmpty ? categories.first.name : null),
                        isExpanded: true,
                        items: categories.map((c) => DropdownMenuItem(value: c.name, child: Text(c.name, style: GoogleFonts.inter(fontSize: 14)))).toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v!),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Level
              Text('Деңгей', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: ['Бастаушы', 'Орташа', 'Жоғары'].asMap().entries.map((e) {
                  final selected = _selectedLevel == e.key;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedLevel = e.key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: EdgeInsets.only(right: e.key < 2 ? 8 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: selected ? const LinearGradient(colors: AppTheme.gradientPrimary) : null,
                          color: selected ? null : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: selected ? Colors.transparent : Colors.grey.shade200),
                        ),
                        child: Center(child: Text(e.value, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? Colors.white : AppTheme.textLight))),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Price
              Row(children: [
                Text('Тегін', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
                const Spacer(),
                Switch(value: _isFree, onChanged: (v) => setState(() => _isFree = v), activeColor: AppTheme.successColor),
              ]),
              if (!_isFree) ...[
                const SizedBox(height: 8),
                _buildField('Баға (₸)', _priceController, '0', keyboardType: TextInputType.number),
              ],
              const SizedBox(height: 20),

              // Icon selector
              _sectionTitle('Курс белгішесі'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _emojis.map((e) {
                  final selected = _selectedIcon == e;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIcon = e),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primaryColor.withValues(alpha: 0.1) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: selected ? AppTheme.primaryColor : Colors.grey.shade200, width: selected ? 2 : 1),
                      ),
                      child: Center(child: Text(e, style: const TextStyle(fontSize: 24))),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Gradient selector
              _sectionTitle('Градиент түсі'),
              const SizedBox(height: 12),
              Row(
                children: _gradients.asMap().entries.map((e) {
                  final selected = _selectedGradient == e.key;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedGradient = e.key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 40,
                        margin: EdgeInsets.only(right: e.key < _gradients.length - 1 ? 8 : 0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: e.value),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: selected ? Colors.white : Colors.transparent, width: 3),
                          boxShadow: selected ? [BoxShadow(color: e.value[0].withValues(alpha: 0.4), blurRadius: 8)] : [],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Lessons
              _sectionTitle('Сабақтар (${_lessons.length})'),
              const SizedBox(height: 12),
              ..._lessons.asMap().entries.map((e) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: _gradients[_selectedGradient])),
                    child: Center(child: Text('${e.key + 1}', style: GoogleFonts.inter(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.value['title']!, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
                    Text(e.value['type']!, style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textLight)),
                  ])),
                  IconButton(icon: Icon(Icons.delete_outline, size: 18, color: AppTheme.accentColor), onPressed: () => setState(() => _lessons.removeAt(e.key))),
                ]),
              )),
              OutlinedButton.icon(
                onPressed: _addLesson,
                icon: const Icon(Icons.add),
                label: Text('Сабақ қосу', style: GoogleFonts.inter()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                  side: BorderSide(color: AppTheme.primaryColor.withValues(alpha: 0.3)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                ),
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: AppTheme.gradientPrimary),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: Text(_isEditing ? 'Сақтау' : 'Курс жасау', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.w700));
  }

  Widget _buildField(String label, TextEditingController controller, String hint, {int maxLines = 1, TextInputType? keyboardType, String? Function(String?)? validator}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: GoogleFonts.inter(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint, hintStyle: GoogleFonts.inter(color: Colors.grey.shade400),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2)),
        ),
      ),
    ]);
  }

  void _addLesson() {
    final titleCtrl = TextEditingController();
    String type = 'Бейне';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text('Жаңа сабақ', style: GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(hintText: 'Сабақ атауы', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: ['Бейне', 'Мақала', 'Тест', 'Тапсырма'].map((t) {
              final sel = type == t;
              return ChoiceChip(
                label: Text(t),
                selected: sel,
                selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                onSelected: (_) => setSheetState(() => type = t),
              );
            }).toList()),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (titleCtrl.text.isNotEmpty) {
                    setState(() => _lessons.add({'title': titleCtrl.text, 'type': type}));
                    Navigator.pop(ctx);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: Text('Қосу', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'category': _selectedCategory,
      'level': ['beginner', 'intermediate', 'advanced'][_selectedLevel],
      'price': _isFree ? 0 : (double.tryParse(_priceController.text) ?? 0),
      'isFree': _isFree,
      'icon': _selectedIcon,
      'gradientStart':
          '#${_gradients[_selectedGradient][0].toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      'gradientEnd':
          '#${_gradients[_selectedGradient][1].toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      'lessons': _lessons.asMap().entries.map((e) {
        final typeMap = {'Бейне': 'video', 'Мақала': 'article', 'Тест': 'quiz', 'Тапсырма': 'assignment'};
        return {
          'title': e.value['title'],
          'type': typeMap[e.value['type']] ?? 'video',
          'orderIndex': e.key,
          'durationMinutes': 15,
          'content': '',
        };
      }).toList(),
      'instructorName': 'Оқытушы',
    };

    try {
      if (_isEditing) {
        await DataService().updateCourse(widget.course!.id, data);
      } else {
        await DataService().createCourse(data);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Курс жаңартылды!' : 'Курс жасалды!', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
          backgroundColor: AppTheme.successColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppTheme.accentColor),
      );
    }
  }
}
