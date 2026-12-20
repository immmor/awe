import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/connector.dart';
import 'glass_card.dart';

class BackgroundOrbs extends StatelessWidget {
  const BackgroundOrbs({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -150,
            left: -120,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  color: colors.orbCool.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            right: -140,
            bottom: -170,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                width: 460,
                height: 460,
                decoration: BoxDecoration(
                  color: colors.orbWarm.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;
    final color = active ? colors.green : colors.accent;

    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 6),
        ],
      ),
    );
  }
}

class AppBadge extends StatelessWidget {
  const AppBadge({super.key, required this.connector, this.size = 36});

  final AppConnector connector;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = context.awe.brand(connector.color);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Icon(
        connector.icon,
        size: size * 0.48,
        color: color,
      ),
    );
  }
}

class SourceChip extends StatelessWidget {
  const SourceChip({super.key, required this.label, required this.connectors});

  final String label;
  final List<AppConnector> connectors;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;
    AppConnector? connector;
    for (final candidate in connectors) {
      if (candidate.name == label) {
        connector = candidate;
        break;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.ink.withValues(alpha: 0.07)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            connector?.icon ?? Icons.auto_awesome_outlined,
            size: 12,
            color: connector == null ? colors.ink : colors.brand(connector.color),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class DateDivider extends StatelessWidget {
  const DateDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Row(
      children: <Widget>[
        Expanded(child: Divider(height: 1, color: colors.hairline)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(label, style: colors.micro),
        ),
        Expanded(child: Divider(height: 1, color: colors.hairline)),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return SizedBox(
      width: 150,
      child: GlassCard(
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: colors.micro),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.8,
                color: colors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: colors.ink,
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
          const SizedBox(width: 10),
          const _AnimatedDots(),
        ],
      ),
    );
  }
}

class _AnimatedDots extends StatefulWidget {
  const _AnimatedDots({super.key});

  @override
  State<_AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<_AnimatedDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (var index = 0; index < 3; index++) ...[
          if (index > 0) const SizedBox(width: 4),
          _Dot(parent: _controller, index: index),
        ],
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.parent, required this.index});

  final Animation<double> parent;
  final int index;

  @override
  Widget build(BuildContext context) {
    final begin = index * 0.15;
    final animation = CurvedAnimation(
      parent: parent,
      curve: Interval(begin, begin + 0.55, curve: Curves.easeInOut),
    );

    return AnimatedBuilder(
      animation: animation,
      child: Container(
        width: 5,
        height: 5,
        decoration: BoxDecoration(
          color: context.awe.muted,
          shape: BoxShape.circle,
        ),
      ),
      builder: (context, child) {
        final value = animation.value;
        return Transform.scale(
          scale: 0.75 + value * 0.35,
          child: Opacity(
            opacity: 0.3 + value * 0.7,
            child: child,
          ),
        );
      },
    );
  }
}

class PromptChip extends StatelessWidget {
  const PromptChip({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: colors.ink.withValues(alpha: 0.08)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
