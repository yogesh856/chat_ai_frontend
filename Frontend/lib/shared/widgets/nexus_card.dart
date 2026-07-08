import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class NexusCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool hoverable;
  final VoidCallback? onTap;

  const NexusCard({
    super.key,
    required this.child,
    this.padding,
    this.hoverable = false,
    this.onTap,
  });

  @override
  State<NexusCard> createState() => _NexusCardState();
}

class _NexusCardState extends State<NexusCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        if (widget.hoverable) setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (widget.hoverable) setState(() => _isHovered = false);
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: widget.padding ?? const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: _isHovered ? AppColors.borderHover : AppColors.border,
              width: 1,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
