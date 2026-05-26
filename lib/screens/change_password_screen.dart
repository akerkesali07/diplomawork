import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;
  bool _isLoading = false;

  _PasswordStrength _passwordStrength = _PasswordStrength.none;

  @override
  void initState() {
    super.initState();
    _newPasswordController.addListener(_evaluatePasswordStrength);
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _evaluatePasswordStrength() {
    final password = _newPasswordController.text;
    if (password.isEmpty) {
      setState(() => _passwordStrength = _PasswordStrength.none);
      return;
    }

    int score = 0;
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) score++;

    setState(() {
      if (score <= 2) {
        _passwordStrength = _PasswordStrength.weak;
      } else if (score <= 4) {
        _passwordStrength = _PasswordStrength.medium;
      } else {
        _passwordStrength = _PasswordStrength.strong;
      }
    });
  }

  Color _strengthColor() {
    switch (_passwordStrength) {
      case _PasswordStrength.none:
        return Colors.grey.shade300;
      case _PasswordStrength.weak:
        return AppTheme.accentColor;
      case _PasswordStrength.medium:
        return AppTheme.warningColor;
      case _PasswordStrength.strong:
        return AppTheme.successColor;
    }
  }

  String _strengthLabel() {
    switch (_passwordStrength) {
      case _PasswordStrength.none:
        return '';
      case _PasswordStrength.weak:
        return 'Әлсіз';
      case _PasswordStrength.medium:
        return 'Орташа';
      case _PasswordStrength.strong:
        return 'Күшті';
    }
  }

  double _strengthProgress() {
    switch (_passwordStrength) {
      case _PasswordStrength.none:
        return 0.0;
      case _PasswordStrength.weak:
        return 0.33;
      case _PasswordStrength.medium:
        return 0.66;
      case _PasswordStrength.strong:
        return 1.0;
    }
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Құпиясөз сәтті өзгертілді!',
          style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) Navigator.of(context).pop();
    });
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
          'Құпиясөзді өзгерту',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lock icon header
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: AppTheme.gradientPrimary,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ).animate().scale(delay: 100.ms, duration: 400.ms, curve: Curves.elasticOut),

              const SizedBox(height: 12),

              Center(
                child: Text(
                  'Сенімді құпиясөз жасаңыз',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppTheme.textLight,
                  ),
                ),
              ).animate().fadeIn(delay: 150.ms, duration: 400.ms),

              const SizedBox(height: 28),

              // Current password
              _buildPasswordField(
                controller: _currentPasswordController,
                label: 'Қазіргі құпиясөз',
                icon: Icons.lock_outline_rounded,
                isVisible: _showCurrentPassword,
                onToggle: () => setState(() => _showCurrentPassword = !_showCurrentPassword),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Қазіргі құпиясөзді енгізіңіз';
                  }
                  return null;
                },
                isDark: isDark,
                cardColor: cardColor,
                textColor: textColor,
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideX(begin: -0.05),

              const SizedBox(height: 16),

              // New password
              _buildPasswordField(
                controller: _newPasswordController,
                label: 'Жаңа құпиясөз',
                icon: Icons.lock_rounded,
                isVisible: _showNewPassword,
                onToggle: () => setState(() => _showNewPassword = !_showNewPassword),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Жаңа құпиясөзді енгізіңіз';
                  }
                  if (value.length < 8) {
                    return 'Кемінде 8 таңба';
                  }
                  return null;
                },
                isDark: isDark,
                cardColor: cardColor,
                textColor: textColor,
              ).animate().fadeIn(delay: 250.ms, duration: 400.ms).slideX(begin: -0.05),

              const SizedBox(height: 12),

              // Password strength indicator
              if (_passwordStrength != _PasswordStrength.none) ...[
                Container(
                  padding: const EdgeInsets.all(16),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Құпиясөздің сенімділігі',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textLight,
                            ),
                          ),
                          Text(
                            _strengthLabel(),
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _strengthColor(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                          height: 8,
                          child: Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              AnimatedFractionallySizedBox(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeInOut,
                                widthFactor: _strengthProgress(),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _strengthColor(),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildRequirement(
                        'Кемінде 8 таңба',
                        _newPasswordController.text.length >= 8,
                        isDark,
                      ),
                      const SizedBox(height: 4),
                      _buildRequirement(
                        'Бас және кіші әріптер',
                        RegExp(r'[A-Z]').hasMatch(_newPasswordController.text) &&
                            RegExp(r'[a-z]').hasMatch(_newPasswordController.text),
                        isDark,
                      ),
                      const SizedBox(height: 4),
                      _buildRequirement(
                        'Сандар бар',
                        RegExp(r'[0-9]').hasMatch(_newPasswordController.text),
                        isDark,
                      ),
                      const SizedBox(height: 4),
                      _buildRequirement(
                        'Арнайы таңбалар (!@#\$%...)',
                        RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(_newPasswordController.text),
                        isDark,
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms),
                const SizedBox(height: 16),
              ],

              // Confirm password
              _buildPasswordField(
                controller: _confirmPasswordController,
                label: 'Жаңа құпиясөзді растаңыз',
                icon: Icons.lock_reset_rounded,
                isVisible: _showConfirmPassword,
                onToggle: () => setState(() => _showConfirmPassword = !_showConfirmPassword),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Жаңа құпиясөзді растаңыз';
                  }
                  if (value != _newPasswordController.text) {
                    return 'Құпиясөздер сәйкес келмейді';
                  }
                  return null;
                },
                isDark: isDark,
                cardColor: cardColor,
                textColor: textColor,
              ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideX(begin: -0.05),

              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: AppTheme.gradientPrimary,
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withValues(alpha: 0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _onSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            'Сақтау',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ).animate().fadeIn(delay: 350.ms, duration: 400.ms).slideY(begin: 0.1),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isVisible,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
    required bool isDark,
    required Color cardColor,
    required Color textColor,
  }) {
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
      child: TextFormField(
        controller: controller,
        obscureText: !isVisible,
        validator: validator,
        style: GoogleFonts.inter(
          fontSize: 15,
          color: textColor,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(
            fontSize: 14,
            color: AppTheme.textLight,
          ),
          prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 22),
          suffixIcon: IconButton(
            icon: Icon(
              isVisible ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: AppTheme.textLight,
              size: 22,
            ),
            onPressed: onToggle,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.accentColor, width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.accentColor, width: 2),
          ),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildRequirement(String text, bool met, bool isDark) {
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 16,
          color: met ? AppTheme.successColor : AppTheme.textLight,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: met
                ? (isDark ? AppTheme.textWhite : AppTheme.textDark)
                : AppTheme.textLight,
            fontWeight: met ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

enum _PasswordStrength { none, weak, medium, strong }
