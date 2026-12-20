import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/awe_state.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.state,
    required this.onOpenSettings,
  });

  final AweState state;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.44),
        border: Border(right: BorderSide(color: colors.ink.withValues(alpha: 0.06))),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 26, 18, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                letterSpacing: -0.8,
                color: colors.ink,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('YOUR PERSONAL AI', style: colors.micro),
            ),
            const SizedBox(height: 42),
            _NavItem(
              index: '01',
              label: '对话',
              icon: Icons.chat_bubble_outline,
              selected: state.section == AweSection.chat,
              onTap: () => state.setSection(AweSection.chat),
            ),
            _NavItem(
              index: '02',
              label: '连接器',
              icon: Icons.apps_outlined,
              selected: state.section == AweSection.connectors,
              onTap: () => state.setSection(AweSection.connectors),
            ),
            _NavItem(
              index: '03',
              label: '记忆',
              icon: Icons.psychology_outlined,
              selected: state.section == AweSection.memory,
              onTap: () => state.setSection(AweSection.memory),
            ),
            _NavItem(
              index: '04',
              label: '今日',
              icon: Icons.grid_view_outlined,
              selected: state.section == AweSection.today,
              onTap: () => state.setSection(AweSection.today),
            ),
            const Spacer(),
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 16,
                  backgroundColor: colors.surfaceAlt,
                  child: Icon(
                    Icons.set_meal,
                    size: 17,
                    color: colors.muted,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '蓝鱼',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onOpenSettings,
                  tooltip: 'AI 设置',
                  icon: const Icon(Icons.settings_outlined, size: 18),
                  color: colors.muted,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.index,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String index;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? colors.ink.withValues(alpha: 0.06) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: <Widget>[
                Icon(icon, size: 18, color: selected ? colors.ink : colors.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? colors.ink : colors.muted,
                    ),
                  ),
                ),
                Text(
                  index,
                  style: colors.micro.copyWith(
                    color: selected ? colors.ink : colors.hairline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
