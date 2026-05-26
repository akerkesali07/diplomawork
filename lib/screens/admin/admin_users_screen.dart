import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _users = [
    {'name': 'Әлия Бекова', 'email': 'aliya@mail.kz', 'role': 'Студент', 'courses': 6, 'lastActive': '2 мин бұрын'},
    {'name': 'Әсет Нұрланов', 'email': 'aset@mail.kz', 'role': 'Оқытушы', 'courses': 3, 'lastActive': '1 сағат бұрын'},
    {'name': 'Жанар Сейітқали', 'email': 'zhanar@mail.kz', 'role': 'Оқытушы', 'courses': 2, 'lastActive': '3 сағат бұрын'},
    {'name': 'Бауыржан Ахметов', 'email': 'bauyrzhan@mail.kz', 'role': 'Оқытушы', 'courses': 1, 'lastActive': 'Кеше'},
    {'name': 'Камила Жүнісова', 'email': 'kamila@mail.kz', 'role': 'Студент', 'courses': 4, 'lastActive': '30 мин бұрын'},
    {'name': 'Данияр Сейтов', 'email': 'daniyar@mail.kz', 'role': 'Студент', 'courses': 5, 'lastActive': '1 сағат бұрын'},
    {'name': 'Арман Төлегенов', 'email': 'arman@mail.kz', 'role': 'Студент', 'courses': 2, 'lastActive': '5 сағат бұрын'},
    {'name': 'Динара Қасымова', 'email': 'dinara@mail.kz', 'role': 'Оқытушы', 'courses': 1, 'lastActive': 'Кеше'},
    {'name': 'Медет Бейсов', 'email': 'medet@mail.kz', 'role': 'Студент', 'courses': 3, 'lastActive': '2 күн бұрын'},
    {'name': 'Айдана Нұрмұхамбетова', 'email': 'aidana@mail.kz', 'role': 'Студент', 'courses': 7, 'lastActive': '15 мин бұрын'},
    {'name': 'Серік Омаров', 'email': 'serik@mail.kz', 'role': 'Әкімші', 'courses': 0, 'lastActive': 'Қазір'},
    {'name': 'Гүлнұр Төлеуова', 'email': 'gulnur@mail.kz', 'role': 'Студент', 'courses': 1, 'lastActive': '3 күн бұрын'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredUsers {
    var list = _users.where((u) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return u['name'].toString().toLowerCase().contains(q) || u['email'].toString().toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final tabIndex = _tabController.index;
    if (tabIndex == 1) list = list.where((u) => u['role'] == 'Студент').toList();
    if (tabIndex == 2) list = list.where((u) => u['role'] == 'Оқытушы' || u['role'] == 'Әкімші').toList();

    return list;
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'Әкімші': return AppTheme.accentColor;
      case 'Оқытушы': return AppTheme.primaryColor;
      default: return AppTheme.successColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text('Пайдаланушылар', style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        bottom: TabBar(
          controller: _tabController,
          onTap: (_) => setState(() {}),
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textLight,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [Tab(text: 'Барлығы'), Tab(text: 'Студенттер'), Tab(text: 'Команда')],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Пайдаланушыларды іздеу...',
                hintStyle: GoogleFonts.inter(color: Colors.grey.shade400),
                prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primaryColor),
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredUsers.length,
              itemBuilder: (context, i) {
                final user = _filteredUsers[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: _roleColor(user['role']).withValues(alpha: 0.1),
                      child: Text(user['name'][0], style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: _roleColor(user['role']))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(user['name'], style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
                      Text(user['email'], style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textLight)),
                    ])),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: _roleColor(user['role']).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(user['role'], style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: _roleColor(user['role']))),
                      ),
                      const SizedBox(height: 4),
                      Text(user['lastActive'], style: GoogleFonts.inter(fontSize: 10, color: AppTheme.textLight)),
                    ]),
                  ]),
                ).animate().fadeIn(delay: Duration(milliseconds: 30 * i), duration: 250.ms);
              },
            ),
          ),
        ],
      ),
    );
  }
}
