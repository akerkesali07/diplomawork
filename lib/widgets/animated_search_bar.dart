import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AnimatedSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final String hintText;
  final VoidCallback? onClear;
  final VoidCallback? onTap;

  const AnimatedSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Search courses...',
    this.onClear,
    this.onTap,
  });

  @override
  State<AnimatedSearchBar> createState() => _AnimatedSearchBarState();
}

class _AnimatedSearchBarState extends State<AnimatedSearchBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _borderAnimation;
  late FocusNode _focusNode;
  bool _isFocused = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _borderAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onTextChange);
  }

  void _onFocusChange() {
    setState(() => _isFocused = _focusNode.hasFocus);
    if (_focusNode.hasFocus) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _onTextChange() {
    setState(() => _hasText = widget.controller.text.isNotEmpty);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    widget.controller.removeListener(_onTextChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _borderAnimation,
      builder: (context, child) {
        return Container(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isDark
                ? AppTheme.darkCard
                : Colors.grey.shade50,
            border: Border.all(
              color: Color.lerp(
                isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                AppTheme.primaryColor,
                _borderAnimation.value,
              )!,
              width: 1.5 + (_borderAnimation.value * 0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor
                    .withValues(alpha: 0.15 * _borderAnimation.value),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        );
      },
      child: Row(
        children: [
          // Animated search icon
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return ShaderMask(
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      colors: [
                        Color.lerp(
                          AppTheme.textLight,
                          AppTheme.primaryColor,
                          _borderAnimation.value,
                        )!,
                        Color.lerp(
                          AppTheme.textLight,
                          AppTheme.secondaryColor,
                          _borderAnimation.value,
                        )!,
                      ],
                    ).createShader(bounds);
                  },
                  child: AnimatedRotation(
                    turns: _isFocused ? 0.05 : 0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.elasticOut,
                    child: const Icon(
                      Icons.search_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                );
              },
            ),
          ),
          // Text field
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              onChanged: widget.onChanged,
              onTap: widget.onTap,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppTheme.textWhite
                    : AppTheme.textDark,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  color: AppTheme.textLight,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
          // Clear button
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: child,
            ),
            child: _hasText
                ? GestureDetector(
                    key: const ValueKey('clear'),
                    onTap: () {
                      widget.controller.clear();
                      widget.onChanged('');
                      widget.onClear?.call();
                      _focusNode.unfocus();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.textLight.withValues(alpha: 0.2),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppTheme.textLight,
                      ),
                    ),
                  )
                : const SizedBox(key: ValueKey('empty'), width: 14),
          ),
        ],
      ),
    );
  }
}
