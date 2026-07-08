import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/nexus_badge.dart';
import '../../data/chat_models.dart';
import '../../providers/chat_provider.dart';
import '../../../auth/providers/auth_provider.dart';

class ChatSidebar extends ConsumerWidget {
  final VoidCallback? onNewChat;
  final void Function(Conversation)? onSelectConversation;

  const ChatSidebar({
    super.key,
    this.onNewChat,
    this.onSelectConversation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(conversationsProvider);
    final activeId = ref.watch(activeConversationIdProvider);
    final authState = ref.watch(authProvider);

    return Container(
      width: 280,
      color: AppColors.surfaceContainerLow,
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Brand
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.bolt,
                        color: AppColors.primaryAction,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'NEXUS AI',
                      style: AppTypography.label.copyWith(
                        color: AppColors.onSurface,
                        fontSize: 13,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // New Chat button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onNewChat,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(
                      'NEW CHAT',
                      style: AppTypography.label.copyWith(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAction,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          // Recent Logs header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'RECENT LOGS',
                style: AppTypography.label.copyWith(
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
          // Conversation list
          Expanded(
            child: conversations.when(
              data: (list) => ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final conv = list[index];
                  final isActive = conv.id == activeId;
                  return _ConversationTile(
                    conversation: conv,
                    isActive: isActive,
                    onTap: () => onSelectConversation?.call(conv),
                    onDelete: () {
                      ref
                          .read(conversationsProvider.notifier)
                          .deleteConversation(conv.id);
                    },
                  );
                },
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryAction,
                  strokeWidth: 2,
                ),
              ),
              error: (e, _) => Center(
                child: Text(
                  'Failed to load',
                  style: AppTypography.monoSm.copyWith(color: AppColors.error),
                ),
              ),
            ),
          ),
          // User profile footer
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.surfaceContainerHigh,
                  child: Text(
                    (authState.email ?? 'U')[0].toUpperCase(),
                    style: AppTypography.label.copyWith(
                      color: AppColors.primaryAction,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authState.email ?? 'User',
                        style: AppTypography.monoSm.copyWith(
                          color: AppColors.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      NexusBadge(
                        text: authState.isAdmin ? 'ADMIN' : 'USER',
                        variant: authState.isAdmin
                            ? NexusBadgeVariant.admin
                            : NexusBadgeVariant.user,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.settings, size: 18),
                  color: AppColors.elevation2,
                  surfaceTintColor: Colors.transparent,
                  offset: const Offset(0, -120),
                  onSelected: (value) {
                    if (value == 'profile') {
                      _showProfileDialog(context, authState);
                    } else if (value == 'admin') {
                      context.go('/admin');
                    } else if (value == 'logout') {
                      final router = GoRouter.of(context);
                      ref.read(authProvider.notifier).logout().then((_) {
                        router.go('/login');
                      });
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'profile',
                      child: Row(
                        children: [
                          const Icon(Icons.person_outline, size: 16),
                          const SizedBox(width: 8),
                          Text('PROFILE', style: AppTypography.monoSm),
                        ],
                      ),
                    ),
                    if (authState.isAdmin)
                      PopupMenuItem(
                        value: 'admin',
                        child: Row(
                          children: [
                            const Icon(Icons.admin_panel_settings_outlined, size: 16),
                            const SizedBox(width: 8),
                            Text('ADMIN CONSOLE', style: AppTypography.monoSm),
                          ],
                        ),
                      ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'logout',
                      child: Row(
                        children: [
                          const Icon(Icons.logout, size: 16, color: AppColors.error),
                          const SizedBox(width: 8),
                          Text(
                            'LOGOUT',
                            style: AppTypography.monoSm.copyWith(color: AppColors.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileDialog(BuildContext context, AuthState authState) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.elevation2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: const BorderSide(color: AppColors.border),
          ),
          title: Row(
            children: [
              const Icon(Icons.account_circle, color: AppColors.primaryAction),
              const SizedBox(width: 8),
              Text(
                'OPERATOR PROFILE',
                style: AppTypography.label.copyWith(letterSpacing: 2),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _profileRow('NAME', authState.email?.split('@')[0] ?? 'Operator'),
              const SizedBox(height: 12),
              _profileRow('EMAIL ID', authState.email ?? 'Unknown'),
              const SizedBox(height: 12),
              _profileRow('ROLE', authState.isAdmin ? 'ADMINISTRATOR' : 'STANDARD OPERATOR'),
              const SizedBox(height: 12),
              _profileRow('TERMINAL NODE', 'NODE_04'),
              const SizedBox(height: 12),
              _profileRow('SYSTEM INTEGRITY', 'SYS_OK'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'CLOSE',
                style: AppTypography.label.copyWith(color: AppColors.onSurfaceVariant),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _profileRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.monoSm.copyWith(color: AppColors.onSurface),
        ),
      ],
    );
  }
}

class _ConversationTile extends StatefulWidget {
  final Conversation conversation;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ConversationTile({
    required this.conversation,
    required this.isActive,
    required this.onTap,
    required this.onDelete,
  });

  @override
  State<_ConversationTile> createState() => _ConversationTileState();
}

class _ConversationTileState extends State<_ConversationTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(bottom: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppColors.surfaceVariant
                : _isHovered
                    ? AppColors.secondaryContainer
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: widget.isActive
                ? const Border(
                    left: BorderSide(
                      color: AppColors.primaryAction,
                      width: 4,
                    ),
                  )
                : null,
          ),
          child: Row(
            children: [
              Icon(
                widget.isActive ? Icons.chat_bubble : Icons.history,
                size: 16,
                color: widget.isActive
                    ? AppColors.primaryAction
                    : AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.conversation.title,
                  style: AppTypography.bodySm.copyWith(
                    color: widget.isActive
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_isHovered)
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 14),
                  onPressed: widget.onDelete,
                  color: AppColors.error,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 24, minHeight: 24),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
