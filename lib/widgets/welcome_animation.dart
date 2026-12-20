import 'package:flutter/material.dart';

import '../core/theme.dart';

/// 启动欢迎动画：红点先落下，领着 "awe" 写出来，最后停在词尾变成 logo 的句点。
class AweWelcome extends StatefulWidget {
  const AweWelcome({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<AweWelcome> createState() => _AweWelcomeState();
}

class _AweWelcomeState extends State<AweWelcome>
    with SingleTickerProviderStateMixin {
  static const double _fontSize = 64;
  static const double _settledDotSize = 11;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );

  late final Animation<double> _dotIn = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.10, curve: Curves.easeOutBack),
  );
  late final Animation<double> _write = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.10, 0.45, curve: Curves.easeInOutCubic),
  );
  late final Animation<double> _settle = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.45, 0.59, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _subtitle = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.49, 0.62, curve: Curves.easeOut),
  );
  late final Animation<double> _outro = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.915, 1.0, curve: Curves.easeInOutCubic),
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onDone();
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _skip() {
    if (!_controller.isCompleted) {
      _controller.animateTo(
        1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.awe;
    final textStyle = TextStyle(
      fontSize: _fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: -2.0,
      color: colors.ink,
    );
    final painter = TextPainter(
      text: TextSpan(text: 'awe', style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final logoWidth = painter.width + 3 + _settledDotSize;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final reveal = _write.value.clamp(0.0, 1.0).toDouble();
        final settle = _settle.value.clamp(0.0, 1.0).toDouble();
        final dotScale = _dotIn.value.clamp(0.0, 1.5).toDouble();

        return Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _skip,
            child: Opacity(
              opacity: 1 - _outro.value,
              child: Material(
                color: colors.paper,
                child: Align(
                  alignment: const Alignment(0, -0.08),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        width: logoWidth,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            ClipRect(
                              clipBehavior: Clip.hardEdge,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                widthFactor: reveal,
                                child: Text('awe', style: textStyle),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Text.rich(
                                TextSpan(
                                  children: <InlineSpan>[
                                    TextSpan(
                                      text: 'awe',
                                      style: textStyle.copyWith(
                                        color: Colors.transparent,
                                      ),
                                    ),
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.baseline,
                                      baseline: TextBaseline.alphabetic,
                                      child: Transform.translate(
                                        offset: Offset(
                                          -painter.width * (1 - reveal) + 3,
                                          0,
                                        ),
                                        child: _WelcomeDot(
                                          scale: dotScale,
                                          settle: settle,
                                          color: colors.accent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                style: textStyle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Opacity(
                        opacity: _subtitle.value.clamp(0.0, 1.0).toDouble(),
                        child: Text(
                          'YOUR PERSONAL AI',
                          style: colors.micro.copyWith(
                            fontSize: 11,
                            letterSpacing: 2.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeDot extends StatelessWidget {
  const _WelcomeDot({
    required this.scale,
    required this.settle,
    required this.color,
  });

  final double scale;
  final double settle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = (18.0 - 7.0 * settle) * scale;

    return Baseline(
      baseline: size,
      baselineType: TextBaseline.alphabetic,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: color.withValues(alpha: 0.35 * (1 - settle)),
              blurRadius: 18 * (1 - settle),
              spreadRadius: 2 * (1 - settle),
            ),
          ],
        ),
      ),
    );
  }
}
