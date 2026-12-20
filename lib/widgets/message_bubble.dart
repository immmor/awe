import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/chat_message.dart';
import '../models/connector.dart';
import 'common.dart';
import 'glass_card.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.connectors,
  });

  /// 头像（30）与间距（10）合成的固定占位，让两侧气泡共享同一条宽度轨道。
  static const double _avatarSlot = 40;

  final ChatMessage message;
  final List<AppConnector> connectors;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    if (message.role == MessageRole.user) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(width: _avatarSlot),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colors.ink,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(6),
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: TextStyle(
                      color: colors.onInk,
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: _avatarSlot,
              child: Align(
                alignment: Alignment.centerRight,
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: colors.surfaceAlt,
                  child: Text(
                    '蓝',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: _avatarSlot,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: message.isError ? colors.accent : colors.ink,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Center(
                  child: Text(
                    'a',
                    style: TextStyle(
                      color: colors.onInk,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: GlassCard(
                radius: 18,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          message.isError
                              ? 'AWE · ERROR'
                              : 'AWE · ${message.providerLabel.toUpperCase()}',
                          style: colors.micro.copyWith(
                            color: message.isError ? colors.accent : colors.muted,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          message.time,
                          style: TextStyle(fontSize: 11, color: colors.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      message.text,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.62,
                        color: message.isError ? colors.accent : colors.ink,
                      ),
                    ),
                    if (message.sources.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          for (final source in message.sources)
                            SourceChip(label: source, connectors: connectors),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: _avatarSlot),
        ],
      ),
    );
  }
}
