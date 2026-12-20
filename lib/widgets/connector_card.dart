import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/connector.dart';
import 'common.dart';
import 'glass_card.dart';

class ConnectorCard extends StatelessWidget {
  const ConnectorCard({
    super.key,
    required this.connector,
    required this.onToggle,
    required this.onConfigure,
    required this.onRefresh,
  });

  final AppConnector connector;
  final VoidCallback onToggle;
  final VoidCallback onConfigure;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;
    final supported = connector.isSupported;
    final configured = connector.isConfigured;
    final enabled = configured && connector.enabled;
    final hasError = connector.error.isNotEmpty;

    final dark = supported && !enabled;
    final background = !supported
        ? colors.surfaceAlt
        : dark
            ? colors.ink
            : colors.surface.withValues(alpha: 0.8);
    final foreground = !supported
        ? colors.muted
        : dark
            ? colors.onInk
            : colors.ink;

    final label = !supported
        ? '即将支持'
        : connector.busy
            ? '连接中…'
            : !configured
                ? (connector.kind == ConnectorKind.calendar ? '授权读取' : '配置连接')
                : hasError
                    ? '重试'
                    : enabled
                        ? '已启用'
                        : '启用';

    return GlassCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              AppBadge(connector: connector, size: 38),
              const Spacer(),
              if (supported &&
                  configured &&
                  enabled &&
                  connector.error.isEmpty &&
                  !connector.busy)
                _MiniButton(
                  icon: Icons.refresh,
                  tooltip: '刷新',
                  onTap: onRefresh,
                ),
              const SizedBox(width: 2),
              StatusDot(active: enabled && connector.error.isEmpty),
            ],
          ),
          const Spacer(),
          Text(
            connector.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            connector.displayDetail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              height: 1.4,
              color: connector.error.isNotEmpty ? colors.accent : colors.muted,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: Material(
              color: background,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: !supported
                    ? null
                    : connector.busy
                        ? null
                        : !configured || hasError
                            ? onConfigure
                            : onToggle,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: enabled
                        ? Border.all(color: colors.ink.withValues(alpha: 0.12))
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (connector.busy)
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.6,
                            color: foreground,
                          ),
                        )
                      else
                        Icon(
                          !supported
                              ? Icons.hourglass_empty
                              : !configured
                                  ? (connector.kind == ConnectorKind.calendar
                                      ? Icons.lock_open
                                      : Icons.link)
                                  : hasError
                                      ? Icons.refresh
                                      : enabled
                                          ? Icons.check
                                          : Icons.add,
                          size: 13,
                          color: foreground,
                        ),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, size: 15),
      color: colors.muted,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 24, height: 24),
      visualDensity: VisualDensity.compact,
    );
  }
}
