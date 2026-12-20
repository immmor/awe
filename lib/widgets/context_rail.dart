import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/connector.dart';
import '../state/awe_state.dart';
import 'common.dart';
import 'glass_card.dart';

class ContextRail extends StatelessWidget {
  const ContextRail({
    super.key,
    required this.state,
    required this.onOpenSettings,
  });

  final AweState state;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;
    final active = state.connectors.where((connector) => connector.enabled).toList();

    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: colors.ink.withValues(alpha: 0.06))),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('CONTEXT', style: colors.micro),
              const SizedBox(height: 16),
              GlassCard(
                radius: 18,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '今日概览',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.ink,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _RailStat(value: '4', label: '个日程'),
                    const _RailStat(value: '12', label: '封未读'),
                    const _RailStat(value: '3', label: '条提及'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GlassCard(
                radius: 18,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '已启用来源',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.ink,
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final connector in active.take(5))
                      _RailAppRow(connector: connector),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => state.setSection(AweSection.connectors),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            '管理来源',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.ink,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward, size: 12, color: colors.ink),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GlassCard(
                radius: 18,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        StatusDot(active: state.isOnline),
                        const SizedBox(width: 8),
                        Text(
                          state.providerLabel.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      state.model,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.baseUrl,
                      style: colors.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 34,
                      child: Material(
                        color: colors.ink,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          onTap: () => state.askAboutFocusBlock(),
                          borderRadius: BorderRadius.circular(10),
                          child: Center(
                            child: Text(
                              '让 AI 规划准备时间',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: colors.onInk,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 34,
                      child: OutlinedButton(
                        onPressed: onOpenSettings,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.ink,
                          side: BorderSide(color: colors.ink.withValues(alpha: 0.15)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('管理 AI 供应商', style: TextStyle(fontSize: 11)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailStat extends StatelessWidget {
  const _RailStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          SizedBox(
            width: 38,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: colors.ink,
                letterSpacing: -0.8,
              ),
            ),
          ),
          Text(label, style: colors.caption),
        ],
      ),
    );
  }
}

class _RailAppRow extends StatelessWidget {
  const _RailAppRow({required this.connector});

  final AppConnector connector;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          AppBadge(connector: connector, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              connector.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.ink,
              ),
            ),
          ),
          const StatusDot(active: true),
        ],
      ),
    );
  }
}
