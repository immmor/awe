import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/sample_data.dart';
import '../models/agenda_item.dart';
import '../widgets/glass_card.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;
    final horizontal = compact ? 16.0 : 32.0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(horizontal, compact ? 18 : 28, horizontal, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '今日',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -1.1,
                  color: colors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '以下为本地示例上下文，可在对话中让当前 AI 供应商基于这些信息整理今天的安排。',
                style: TextStyle(fontSize: 14, color: colors.muted, height: 1.6),
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 720) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _agendaCard(context),
                        const SizedBox(height: 16),
                        _summaryCards(context),
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 3, child: _agendaCard(context)),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: _summaryCards(context)),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _agendaCard(BuildContext context) {
    final colors = context.awe;

    return GlassCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '时间线',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 20),
          for (final item in sampleAgenda) _AgendaRow(item: item),
        ],
      ),
    );
  }

  Widget _summaryCards(BuildContext context) {
    final colors = context.awe;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('INBOX', style: colors.micro),
              const SizedBox(height: 12),
              Text(
                '12',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                  color: colors.ink,
                  letterSpacing: -1.4,
                ),
              ),
              Text(
                '封未读邮件 · 3 封需要今天回复',
                style: colors.caption,
              ),
              const SizedBox(height: 14),
              Divider(height: 1, color: colors.hairline),
              const SizedBox(height: 12),
              Text(
                'Lin · 设计改动说明',
                style: TextStyle(fontSize: 12, color: colors.ink),
              ),
              const SizedBox(height: 6),
              Text(
                'Billing · 发票今天截止',
                style: TextStyle(fontSize: 12, color: colors.ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('FOCUS', style: colors.micro),
              const SizedBox(height: 12),
              Text(
                '10:00 – 10:20',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: colors.ink,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '今天唯一的空档，适合做准备和深度工作。',
                style: colors.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AgendaRow extends StatelessWidget {
  const _AgendaRow({required this.item});

  final AgendaItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 44,
            child: Text(
              item.time,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.ink,
              ),
            ),
          ),
          Container(width: 1, height: 54, color: colors.hairline),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(item.detail, style: colors.caption),
                const SizedBox(height: 8),
                Text(item.source, style: colors.micro),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
