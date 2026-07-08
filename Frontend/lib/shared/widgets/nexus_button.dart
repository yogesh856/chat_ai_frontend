import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum NexusButtonVariant { primary, outlined, ghost }

class NexusButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final NexusButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  const NexusButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = NexusButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  @override
  State<NexusButton> createState() => _NexusButtonState();
}

class _NexusButtonState extends State<NexusButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          transform: _isPressed
              ? Matrix4.diagonal3Values(0.98, 0.98, 1.0)
              : Matrix4.identity(),
          transformAlignment: Alignment.center,
          child: SizedBox(
            width: widget.fullWidth ? double.infinity : null,
            child: _buildButton(),
          ),
        ),
      ),
    );
  }

  Widget _buildButton() {
    switch (widget.variant) {
      case NexusButtonVariant.primary:
        return ElevatedButton(
          onPressed: widget.isLoading ? null : widget.onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: _isHovered
                ? AppColors.primaryAction.withValues(alpha: 0.9)
                : AppColors.primaryAction,
          ),
          child: _buildChild(Colors.white),
        );
      case NexusButtonVariant.outlined:
        return OutlinedButton(
          onPressed: widget.isLoading ? null : widget.onPressed,
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: _isHovered ? AppColors.borderHover : AppColors.border,
            ),
            backgroundColor: _isHovered
                ? AppColors.surfaceContainerHigh
                : Colors.transparent,
          ),
          child: _buildChild(AppColors.onSurface),
        );
      case NexusButtonVariant.ghost:
        return TextButton(
          onPressed: widget.isLoading ? null : widget.onPressed,
          style: TextButton.styleFrom(
            foregroundColor: _isHovered ? Colors.white : AppColors.onSurfaceVariant,
          ),
          child: _buildChild(
            _isHovered ? Colors.white : AppColors.onSurfaceVariant,
          ),
        );
    }
  }

  Widget _buildChild(Color textColor) {
    if (widget.isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(textColor),
        ),
      );
    }

    final textWidget = Text(
      widget.label.toUpperCase(),
      style: AppTypography.label.copyWith(color: textColor),
    );

    if (widget.icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, size: 18, color: textColor),
          const SizedBox(width: 8),
          textWidget,
        ],
      );
    }

    return textWidget;
  }
}
