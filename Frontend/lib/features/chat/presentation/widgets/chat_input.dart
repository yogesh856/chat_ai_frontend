import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class ChatInput extends StatefulWidget {
  final void Function(String message) onSend;
  final bool isWaiting;

  const ChatInput({
    super.key,
    required this.onSend,
    this.isWaiting = false,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasText = false;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _hasText = _controller.text.trim().isNotEmpty);
    });
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isWaiting) return;
    widget.onSend(text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isFocused ? AppColors.primaryAction : AppColors.border,
                width: 1,
              ),
              boxShadow: _isFocused
                  ? [
                      BoxShadow(
                        color: AppColors.primaryAction.withValues(alpha: 0.15),
                        blurRadius: 0,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            child: Stack(
              children: [
                KeyboardListener(
                  focusNode: FocusNode(),
                  onKeyEvent: (event) {
                    if (event is KeyDownEvent &&
                        event.logicalKey == LogicalKeyboardKey.enter &&
                        !HardwareKeyboard.instance.isShiftPressed) {
                      _handleSend();
                    }
                  },
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    maxLines: 5,
                    minLines: 1,
                    style: AppTypography.monoMd.copyWith(
                      color: AppColors.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: 'INPUT COMMAND OR PROMPT...',
                      hintStyle: AppTypography.monoMd.copyWith(
                        color: AppColors.onSurface.withValues(alpha: 0.3),
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.fromLTRB(16, 14, 56, 14),
                    ),
                  ),
                ),
                // Send button
                Positioned(
                  top: 6,
                  right: 6,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _hasText && !widget.isWaiting ? 1.0 : 0.4,
                    child: Material(
                      color: AppColors.primaryAction,
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        onTap: _hasText && !widget.isWaiting
                            ? _handleSend
                            : null,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          child: widget.isWaiting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.send,
                                  color: Colors.white,
                                  size: 18,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Footer
          Row(
            children: [
              Text(
                'System: Ready',
                style: AppTypography.monoSm.copyWith(
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.4),
                ),
              ),
              Text(
                '  |  ',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.2),
                ),
              ),
              Text(
                'Context: 14% used',
                style: AppTypography.monoSm.copyWith(
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.4),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.attach_file, size: 16),
                onPressed: () {},
                color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              IconButton(
                icon: const Icon(Icons.mic, size: 16),
                onPressed: () {},
                color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
