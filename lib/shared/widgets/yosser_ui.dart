import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/cart/cart_page.dart';
import '../../features/cart/provider/cart_provider.dart';

import '../../core/theme/app_theme.dart';

class YosserCartButton extends StatelessWidget {
  const YosserCartButton({super.key, this.dark = false});
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final count = cartProvider.totalItems;
    final color = dark ? Colors.white : AppColors.green;

    return Stack(
      children: [
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartPage()),
          ),
          icon: Icon(Icons.shopping_cart_outlined, color: color),
        ),
        if (count > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class YosserTopBar extends StatelessWidget {
  const YosserTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.dark = false,
    this.showBack = true,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool dark;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? Colors.white : AppColors.green;
    final background = dark ? AppColors.darkSurface : Colors.white;
    final borderColor =
    dark ? const Color(0xFF313140) : const Color(0xFFEDEDED);

    return Container(
      height: 74,
      padding: const EdgeInsets.fromLTRB(4, 12, 16, 8),
      decoration: BoxDecoration(
        color: background,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              icon: Icon(Icons.chevron_left, color: foreground),
            )
          else
            const SizedBox(width: 14),

          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.35,
            ),
          ),

          const Spacer(),

          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class YosserSearchField extends StatefulWidget {
  const YosserSearchField({
    super.key,
    this.hint = 'Rechercher',
    this.dark = false,
    this.onChanged,
  });

  final String hint;
  final bool dark;
  final ValueChanged<String>? onChanged;

  @override
  State<YosserSearchField> createState() => _YosserSearchFieldState();
}

class _YosserSearchFieldState extends State<YosserSearchField> {
  final TextEditingController _controller = TextEditingController();
  bool _hasFocus = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.dark;
    final backgroundColor = isDark
        ? const Color(0xFF2B2B3B)
        : const Color(0xFFF8F8F8); // légèrement grisé, plus doux
    final borderColor = _hasFocus
        ? AppColors.green
        : (isDark ? const Color(0xFF3E3E50) : const Color(0xFFEEEEEE));
    final textColor = isDark ? const Color(0xFFB9B9C8) : AppColors.mutedText;
    final iconColor = _hasFocus ? AppColors.green : textColor;

    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _hasFocus
                ? AppColors.green.withValues(alpha: 0.15)
                : Colors.black.withValues(alpha: 0.03),
            blurRadius: _hasFocus ? 12 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        onTapOutside: (_) => setState(() => _hasFocus = false),
        onTap: () => setState(() => _hasFocus = true),
        style: TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: TextStyle(
            color: textColor.withValues(alpha: 0.6),
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 22,
            color: iconColor,
          ),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.clear, size: 18, color: textColor),
            onPressed: () {
              _controller.clear();
              widget.onChanged?.call('');
              setState(() {});
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          )
              : null,
          filled: true,
          fillColor: backgroundColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: borderColor, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.green, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class YosserCard extends StatelessWidget {
  const YosserCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.dark = false,
    this.borderRadius = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool dark;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: dark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: dark ? const Color(0xFF373747) : const Color(0xFFEDEDED),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.18 : 0.07),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class YosserFilterChip extends StatelessWidget {
  const YosserFilterChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
  });

  final String label;
  final IconData? icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: selected ? AppColors.green : Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: selected ? AppColors.green : const Color(0xFFE6E6E6),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : AppColors.green,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.mutedText,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class YosserMiniButton extends StatelessWidget {
  const YosserMiniButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = true,
    this.color = AppColors.green,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: FilledButton.icon(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: filled ? color : Colors.white,
          foregroundColor: filled ? Colors.white : color,
          side: filled ? BorderSide.none : BorderSide(color: color),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: Icon(icon, size: 13),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const Spacer(),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              action!,
              style: const TextStyle(
                color: AppColors.green,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }
}

class BottomNavSpacer extends StatelessWidget {
  const BottomNavSpacer({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(height: 24);
  }
}