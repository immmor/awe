import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/sample_data.dart';
import '../state/awe_state.dart';
import '../widgets/common.dart';
import '../widgets/composer.dart';
import '../widgets/glass_card.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.state,
    required this.compact,
    required this.onOpenSettings,
  });

  final AweState state;
  final bool compact;
  final VoidCallback onOpenSettings;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  int? _lastMessageCount;
  bool? _lastLoading;

  @override
  void initState() {
    super.initState();
    _lastMessageCount = widget.state.messages.length;
    _lastLoading = widget.state.isLoading;
    widget.state.addListener(_onStateChanged);
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      oldWidget.state.removeListener(_onStateChanged);
      widget.state.addListener(_onStateChanged);
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    final count = widget.state.messages.length;
    final loading = widget.state.isLoading;
    if (count == _lastMessageCount && loading == _lastLoading) return;
    _lastMessageCount = count;
    _lastLoading = loading;
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  void _sendPrompt(String prompt) {
    _controller.clear();
    widget.state.sendMessage(prompt);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final colors = context.awe;
    final horizontal = widget.compact ? 16.0 : 32.0;

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(
              horizontal,
              widget.compact ? 18 : 28,
              horizontal,
              12,
            ),
            children: <Widget>[
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _Welcome(state: state, onPrompt: _sendPrompt),
                      if (state.messages.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 26),
                        const DateDivider(label: '今天'),
                        const SizedBox(height: 20),
                        for (final message in state.messages)
                          MessageBubble(
                            message: message,
                            connectors: state.connectors,
                          ),
                      ],
                      if (state.isLoading) const TypingIndicator(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (state.error != null)
          Padding(
            padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 8),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: GlassCard(
                  radius: 16,
                  opacity: 0.9,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.error_outline, size: 16, color: colors.accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.error!,
                          style: TextStyle(fontSize: 11, color: colors.accent),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: state.dismissError,
                        icon: const Icon(Icons.close, size: 14),
                        color: colors.muted,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Composer(
          controller: _controller,
          focusNode: _focusNode,
          state: state,
          compact: widget.compact,
          onOpenSettings: widget.onOpenSettings,
        ),
      ],
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.state, required this.onPrompt});

  final AweState state;
  final ValueChanged<String> onPrompt;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '早上好，蓝鱼。',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            letterSpacing: -1.2,
            color: colors.ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          state.isOnline
              ? '${state.providerLabel} 已就绪（${state.model}）。告诉我今天想处理什么，我会结合已启用的应用上下文回答。'
              : '当前未检测到 ${state.providerLabel}。点击右上角设置服务地址、API Key 与模型后即可开始对话。',
          style: TextStyle(fontSize: 14, color: colors.muted, height: 1.6),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final prompt in starterPrompts)
              PromptChip(label: prompt, onTap: () => onPrompt(prompt)),
          ],
        ),
      ],
    );
  }
}
