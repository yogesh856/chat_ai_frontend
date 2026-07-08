import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/chat_models.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final String? modelName;

  const MessageBubble({
    super.key,
    required this.message,
    this.modelName,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: message.isUser ? _buildUserMessage() : _buildAIMessage(),
    );
  }

  Widget _buildUserMessage() {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.userMessageBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: SelectableText(
            message.content,
            style: AppTypography.bodyMd.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildAIMessage() {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Model badge
            if (modelName != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Text(
                  modelName!,
                  style: AppTypography.monoSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            // AI response text
            SelectableText(
              message.content,
              style: AppTypography.monoMd.copyWith(
                color: AppColors.onSurface,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
