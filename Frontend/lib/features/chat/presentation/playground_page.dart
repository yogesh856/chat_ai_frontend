import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/chat_models.dart';
import '../providers/chat_provider.dart';
import 'widgets/chat_input.dart';
import 'widgets/chat_sidebar.dart';
import 'widgets/message_bubble.dart';
import 'widgets/settings_panel.dart';
import 'widgets/typing_indicator.dart';

class PlaygroundPage extends ConsumerStatefulWidget {
  final int? conversationId;

  const PlaygroundPage({super.key, this.conversationId});

  @override
  ConsumerState<PlaygroundPage> createState() => _PlaygroundPageState();
}

class _PlaygroundPageState extends ConsumerState<PlaygroundPage> {
  final _scrollController = ScrollController();
  bool _showSettings = true;
  bool _showSidebar = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatProvider.notifier).connectWebSocket();
      ref.read(conversationsProvider.notifier).refresh();

      if (widget.conversationId != null) {
        ref.read(activeConversationIdProvider.notifier).state =
            widget.conversationId;
        ref
            .read(chatProvider.notifier)
            .loadMessages(widget.conversationId!);
      }
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final modelConfig = ref.watch(modelConfigProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final isTablet = screenWidth >= 768 && screenWidth < 1200;

    // Auto-hide panels on smaller screens
    if (isMobile) {
      _showSidebar = false;
      _showSettings = false;
    } else if (isTablet) {
      _showSettings = false;
    }

    ref.listen<ChatState>(chatProvider, (prev, next) {
      if ((prev?.messages.length ?? 0) < next.messages.length) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isMobile
          ? Drawer(
              backgroundColor: AppColors.surfaceContainerLow,
              child: ChatSidebar(
                onNewChat: _handleNewChat,
                onSelectConversation: _handleSelectConversation,
              ),
            )
          : null,
      endDrawer: isMobile
          ? Drawer(
              backgroundColor: AppColors.surfaceContainerLow,
              width: 320,
              child: const SettingsPanel(),
            )
          : null,
      body: Row(
        children: [
          // Left sidebar
          if (_showSidebar && !isMobile)
            ChatSidebar(
              onNewChat: _handleNewChat,
              onSelectConversation: _handleSelectConversation,
            ),
          if (_showSidebar && !isMobile)
            const VerticalDivider(width: 1, thickness: 1),
          // Main chat area
          Expanded(
            child: Column(
              children: [
                // Top bar
                _buildTopBar(chatState, isMobile),
                // Messages
                Expanded(
                  child: chatState.messages.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          itemCount: chatState.messages.length +
                              (chatState.isWaitingForAI ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == chatState.messages.length &&
                                chatState.isWaitingForAI) {
                              return const Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  child: TypingIndicator(),
                                ),
                              );
                            }
                            return MessageBubble(
                              message: chatState.messages[index],
                              modelName: chatState.messages[index].isUser
                                  ? null
                                  : modelConfig.model,
                            );
                          },
                        ),
                ),
                // Error
                if (chatState.error != null)
                  Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.errorContainer.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppColors.error, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            chatState.error!,
                            style: AppTypography.monoSm
                                .copyWith(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                // Input
                ChatInput(
                  onSend: _handleSendMessage,
                  isWaiting: chatState.isWaitingForAI,
                ),
              ],
            ),
          ),
          // Right settings panel
          if (_showSettings && !isMobile)
            const VerticalDivider(width: 1, thickness: 1),
          if (_showSettings && !isMobile) const SettingsPanel(),
        ],
      ),
    );
  }

  Widget _buildTopBar(ChatState chatState, bool isMobile) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.menu, size: 20),
              onPressed: () => Scaffold.of(context).openDrawer(),
              color: AppColors.onSurfaceVariant,
            ),
          if (!isMobile)
            IconButton(
              icon: Icon(
                _showSidebar ? Icons.menu_open : Icons.menu,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _showSidebar = !_showSidebar),
              color: AppColors.onSurfaceVariant,
            ),
          const SizedBox(width: 8),
          Text(
            'Playground',
            style: AppTypography.headlineSm.copyWith(
              color: AppColors.onSurface,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 12),
          if (chatState.isConnected)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'CONNECTED',
                    style: AppTypography.label.copyWith(
                      color: AppColors.success,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          const Spacer(),
          if (!isMobile)
            IconButton(
              icon: Icon(
                _showSettings ? Icons.close : Icons.tune,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _showSettings = !_showSettings),
              color: AppColors.onSurfaceVariant,
            ),
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.tune, size: 20),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
              color: AppColors.onSurfaceVariant,
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bolt,
            size: 64,
            color: AppColors.primaryAction.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'NEXUS AI TERMINAL',
            style: AppTypography.headlineMd.copyWith(
              color: AppColors.onSurface.withValues(alpha: 0.5),
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Initialize a new conversation',
            style: AppTypography.monoSm.copyWith(
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }

  void _handleNewChat() {
    ref.read(chatProvider.notifier).clearMessages();
  }

  void _handleSelectConversation(Conversation conv) {
    ref.read(activeConversationIdProvider.notifier).state = conv.id;
    ref.read(chatProvider.notifier).loadMessages(conv.id);
  }

  void _handleSendMessage(String content) {
    final config = ref.read(modelConfigProvider);
    if (config.apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter your API key in the settings panel',
            style: AppTypography.monoSm,
          ),
          backgroundColor: AppColors.errorContainer,
        ),
      );
      return;
    }
    ref.read(chatProvider.notifier).sendMessage(
          content: content,
          apiKey: config.apiKey,
          model: config.model,
        );
  }
}
