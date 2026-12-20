import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/chat_session.dart';
import '../state/awe_state.dart';
import 'glass_card.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.state,
    required this.compact,
    required this.onOpenSettings,
  });

  final AweState state;
  final bool compact;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;
    final label = switch (state.section) {
      AweSection.chat => '对话',
      AweSection.connectors => '连接器',
      AweSection.memory => '记忆',
      AweSection.today => '今日',
    };

    return Container(
      height: compact ? null : 74,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 18 : 32,
        vertical: compact ? 10 : 0,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.ink.withValues(alpha: 0.06))),
      ),
      child: compact
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          const TextSpan(text: 'awe'),
                          TextSpan(
                            text: '.',
                            style: TextStyle(color: colors.accent),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.0,
                        color: colors.ink,
                      ),
                    ),
                    const Spacer(),
                    if (state.section == AweSection.chat) ...<Widget>[
                      _NewSessionButton(state: state),
                      _SessionsButton(state: state),
                      _ClearButton(state: state),
                      const SizedBox(width: 4),
                    ],
                    _ThemeButton(state: state),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: onOpenSettings,
                      tooltip: 'AI 设置',
                      icon: const Icon(Icons.settings_outlined, size: 18),
                      color: colors.muted,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _CompactNav(state: state),
              ],
            )
          : Row(
              children: <Widget>[
                Text('AWE / $label', style: colors.micro),
                const Spacer(),
                if (state.section == AweSection.chat) ...<Widget>[
                  _NewSessionButton(state: state),
                  _SessionsButton(state: state),
                  _ClearButton(state: state),
                  const SizedBox(width: 4),
                ],
                _ThemeButton(state: state),
              ],
            ),
    );
  }
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.state});

  final AweState state;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: state.messages.isEmpty ? null : state.clearChat,
      tooltip: '清空对话',
      icon: const Icon(Icons.delete_outline, size: 17),
      color: context.awe.muted,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _ThemeButton extends StatelessWidget {
  const _ThemeButton({required this.state});

  final AweState state;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: state.toggleTheme,
      tooltip: state.isDark ? '切换到浅色' : '切换到深色',
      icon: Icon(
        state.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        size: 18,
      ),
      color: context.awe.muted,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _CompactNav extends StatelessWidget {
  const _CompactNav({required this.state});

  final AweState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _Item(
          label: '对话',
          selected: state.section == AweSection.chat,
          onTap: () => state.setSection(AweSection.chat),
        ),
        _Item(
          label: '连接器',
          selected: state.section == AweSection.connectors,
          onTap: () => state.setSection(AweSection.connectors),
        ),
        _Item(
          label: '记忆',
          selected: state.section == AweSection.memory,
          onTap: () => state.setSection(AweSection.memory),
        ),
        _Item(
          label: '今日',
          selected: state.section == AweSection.today,
          onTap: () => state.setSection(AweSection.today),
        ),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Padding(
      padding: const EdgeInsets.only(right: 18),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? colors.ink : colors.muted,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 18,
              height: 2,
              color: selected ? colors.ink : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

class _NewSessionButton extends StatelessWidget {
  const _NewSessionButton({required this.state});

  final AweState state;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => state.createSession(),
      tooltip: '新建会话',
      icon: const Icon(Icons.add_comment_outlined, size: 17),
      color: context.awe.muted,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _SessionsButton extends StatelessWidget {
  const _SessionsButton({required this.state});

  final AweState state;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => _showSessionsDialog(context, state),
      tooltip: '会话历史',
      icon: const Icon(Icons.history_outlined, size: 17),
      color: context.awe.muted,
      visualDensity: VisualDensity.compact,
    );
  }
}

void _showSessionsDialog(BuildContext context, AweState state) {
  showDialog<void>(
    context: context,
    builder: (_) => _SessionsDialog(state: state),
  );
}

class _SessionsDialog extends StatelessWidget {
  const _SessionsDialog({required this.state});

  final AweState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: GlassCard(
              radius: 24,
              opacity: 0.96,
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 560),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          '会话历史',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close, size: 18),
                          color: colors.muted,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '对话会保存在本机。点击切换，重命名或删除不需要的会话。',
                      style: colors.caption,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 360,
                      child: ListView.builder(
                        itemCount: state.sessions.length,
                        itemBuilder: (context, index) {
                          return _sessionRow(
                            context,
                            state,
                            state.sessions[index],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => state.createSession(),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('新建会话', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.ink,
                        side: BorderSide(color: colors.ink.withValues(alpha: 0.18)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

Widget _sessionRow(BuildContext context, AweState state, ChatSession session) {
  final colors = context.awe;
  final active = session.id == state.activeSessionId;

  return Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: active
          ? colors.ink.withValues(alpha: 0.05)
          : colors.surfaceAlt.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: active
            ? colors.ink.withValues(alpha: 0.28)
            : colors.ink.withValues(alpha: 0.07),
      ),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          state.selectSession(session.id);
          Navigator.of(context).pop();
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
          child: Row(
            children: <Widget>[
              Icon(
                active ? Icons.chat_bubble : Icons.chat_bubble_outline,
                size: 16,
                color: active ? colors.ink : colors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            session.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colors.ink,
                            ),
                          ),
                        ),
                        if (active) ...<Widget>[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.ink,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '当前',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: colors.onInk,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      session.preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: colors.caption,
                    ),
                    Text(
                      '${session.messageCount} 条消息 · ${_sessionTimeLabel(session.updatedAt)}',
                      style: colors.micro,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _renameSession(context, state, session),
                tooltip: '重命名',
                icon: const Icon(Icons.edit_outlined, size: 16),
                color: colors.muted,
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: () => _confirmDeleteSession(context, state, session),
                tooltip: '删除',
                icon: const Icon(Icons.delete_outline, size: 16),
                color: colors.muted,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> _renameSession(
  BuildContext context,
  AweState state,
  ChatSession session,
) async {
  final colors = context.awe;
  final controller = TextEditingController(text: session.title);
  final title = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: colors.surface,
      title: Text(
        '重命名会话',
        style: TextStyle(fontSize: 16, color: colors.ink),
      ),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLines: 1,
        style: TextStyle(fontSize: 13, color: colors.ink),
        decoration: InputDecoration(
          filled: true,
          fillColor: colors.surfaceAlt,
          border: OutlineInputBorder(
            borderSide: BorderSide(color: colors.hairline),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
          child: const Text('保存'),
        ),
      ],
    ),
  );
  controller.dispose();
  if (title != null && title.isNotEmpty) {
    state.renameSession(session.id, title);
  }
}

Future<void> _confirmDeleteSession(
  BuildContext context,
  AweState state,
  ChatSession session,
) async {
  final colors = context.awe;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: colors.surface,
      title: Text(
        '删除会话？',
        style: TextStyle(fontSize: 16, color: colors.ink),
      ),
      content: Text(
        '「${session.title}」的消息会从本机删除。',
        style: TextStyle(fontSize: 13, color: colors.muted),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text('删除', style: TextStyle(color: colors.accent)),
        ),
      ],
    ),
  );
  if (confirmed == true) state.deleteSession(session.id);
}

String _sessionTimeLabel(DateTime time) {
  final now = DateTime.now();
  final sameDay = time.year == now.year &&
      time.month == now.month &&
      time.day == now.day;
  if (sameDay) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
  return '${time.month}月${time.day}日';
}
