import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/memory_item.dart';
import '../state/awe_state.dart';
import '../widgets/glass_card.dart';

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({
    super.key,
    required this.state,
    required this.compact,
  });

  final AweState state;
  final bool compact;

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _editingId;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    if (_editingId == null) {
      widget.state.addMemory(text);
    } else {
      widget.state.updateMemory(_editingId!, text);
    }
    _resetForm();
  }

  void _startEdit(MemoryItem memory) {
    setState(() {
      _editingId = memory.id;
      _controller.text = memory.text;
    });
  }

  void _resetForm() {
    _controller.clear();
    setState(() => _editingId = null);
  }

  Future<void> _confirmDelete(MemoryItem memory) async {
    final colors = context.awe;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        title: Text(
          '删除这条记忆？',
          style: TextStyle(fontSize: 16, color: colors.ink),
        ),
        content: Text(
          memory.text,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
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
    if (confirmed == true) widget.state.deleteMemory(memory.id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;
    final memories = widget.state.memories;
    final enabledCount = memories.where((memory) => memory.enabled).length;
    final horizontal = widget.compact ? 16.0 : 32.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        horizontal,
        widget.compact ? 20 : 30,
        horizontal,
        24,
      ),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  '长期记忆',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -1.2,
                    color: colors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '这些条目会在每次对话时加入 system prompt。适合记录称呼、语言偏好、常用项目和固定工作流；敏感信息请谨慎填写。',
                  style: TextStyle(fontSize: 13, color: colors.muted, height: 1.6),
                ),
                const SizedBox(height: 8),
                Text(
                  '$enabledCount 条已启用 · 共 ${memories.length} 条',
                  style: colors.micro,
                ),
                const SizedBox(height: 20),
                GlassCard(
                  radius: 18,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextField(
                        controller: _controller,
                        maxLines: 3,
                        style: TextStyle(fontSize: 13, color: colors.ink, height: 1.5),
                        decoration: InputDecoration(
                          hintText: '例如：我通常用中文回复，称呼我为蓝鱼。',
                          filled: true,
                          fillColor: colors.surfaceAlt,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: colors.hairline),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          if (_editingId != null) ...<Widget>[
                            TextButton(
                              onPressed: _resetForm,
                              child: const Text('取消', style: TextStyle(fontSize: 12)),
                            ),
                            const SizedBox(width: 8),
                          ],
                          FilledButton(
                            onPressed: _save,
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.ink,
                              foregroundColor: colors.onInk,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              _editingId == null ? '添加记忆' : '保存修改',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (memories.isEmpty)
                  GlassCard(
                    radius: 18,
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      '还没有长期记忆。添加后，Awe 会在每次对话中自动带上这些偏好。',
                      style: colors.caption.copyWith(height: 1.6),
                    ),
                  )
                else
                  for (final memory in memories)
                    _MemoryRow(
                      memory: memory,
                      onToggle: () => widget.state.setMemoryEnabled(
                        memory.id,
                        !memory.enabled,
                      ),
                      onEdit: () => _startEdit(memory),
                      onDelete: () => _confirmDelete(memory),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MemoryRow extends StatelessWidget {
  const _MemoryRow({
    required this.memory,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final MemoryItem memory;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: colors.surfaceAlt.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.ink.withValues(alpha: 0.07)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            IconButton(
              onPressed: onToggle,
              tooltip: memory.enabled ? '停用' : '启用',
              icon: Icon(
                memory.enabled ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 18,
                color: memory.enabled ? colors.ink : colors.muted,
              ),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                memory.text,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: memory.enabled ? colors.ink : colors.muted,
                  decoration: memory.enabled ? null : TextDecoration.lineThrough,
                ),
              ),
            ),
            IconButton(
              onPressed: onEdit,
              tooltip: '编辑',
              icon: const Icon(Icons.edit_outlined, size: 16),
              color: colors.muted,
              visualDensity: VisualDensity.compact,
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: '删除',
              icon: const Icon(Icons.delete_outline, size: 16),
              color: colors.muted,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}
