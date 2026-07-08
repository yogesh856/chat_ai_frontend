import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum NexusBadgeVariant { admin, user, live, offline, pro }

class NexusBadge extends StatelessWidget {
  final String text;
  final NexusBadgeVariant variant;

  const NexusBadge({
    super.key,
    required this.text,
    this.variant = NexusBadgeVariant.user,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: _dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            text.toUpperCase(),
            style: AppTypography.label.copyWith(
              color: _textColor,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  bool get _showDot =>
      variant == NexusBadgeVariant.live || variant == NexusBadgeVariant.offline;

  Color get _backgroundColor {
    switch (variant) {
      case NexusBadgeVariant.admin:
        return AppColors.primaryContainer.withValues(alpha: 0.2);
      case NexusBadgeVariant.user:
        return AppColors.secondaryContainer;
      case NexusBadgeVariant.live:
        return AppColors.success.withValues(alpha: 0.15);
      case NexusBadgeVariant.offline:
        return AppColors.surfaceContainerHigh;
      case NexusBadgeVariant.pro:
        return AppColors.tertiaryContainer.withValues(alpha: 0.2);
    }
  }

  Color get _borderColor {
    switch (variant) {
      case NexusBadgeVariant.admin:
        return AppColors.primaryAction.withValues(alpha: 0.3);
      case NexusBadgeVariant.user:
        return AppColors.border;
      case NexusBadgeVariant.live:
        return AppColors.success.withValues(alpha: 0.3);
      case NexusBadgeVariant.offline:
        return AppColors.border;
      case NexusBadgeVariant.pro:
        return AppColors.tertiary.withValues(alpha: 0.3);
    }
  }

  Color get _textColor {
    switch (variant) {
      case NexusBadgeVariant.admin:
        return AppColors.primary;
      case NexusBadgeVariant.user:
        return AppColors.onSurfaceVariant;
      case NexusBadgeVariant.live:
        return AppColors.success;
      case NexusBadgeVariant.offline:
        return AppColors.offline;
      case NexusBadgeVariant.pro:
        return AppColors.tertiary;
    }
  }

  Color get _dotColor {
    switch (variant) {
      case NexusBadgeVariant.live:
        return AppColors.success;
      case NexusBadgeVariant.offline:
        return AppColors.offline;
      default:
        return Colors.transparent;
    }
  }
}
