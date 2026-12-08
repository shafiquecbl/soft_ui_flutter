import 'dart:math' as math;

import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

class WeeklyDial extends StatelessWidget {
  const WeeklyDial({super.key, required this.current});
  final bool current;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final pct = current ? 72 : 68;
    return Semantics(
      label: 'Weekly activity $pct percent',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, bounds) => ConstrainedBox(
            constraints: BoxConstraints(minHeight: bounds.maxWidth / 2 + 8),
            child: SoftAnimatedValue(
              value: pct / 100,
              builder: (context, v) => CustomPaint(
                painter: _DialPainter(v, t.colorScheme),
                child: Padding(
                  padding: const EdgeInsets.only(top: 24, bottom: 8),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(v * 100).round()}%',
                          style: t.textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.w300,
                            height: 1.05,
                          ),
                        ),
                        Text('Weekly activity', style: t.textTheme.bodySmall),
                        AnimatedOpacity(
                          opacity: current ? 1 : 0,
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          child: Text(
                            '+4% this week',
                            style: t.textTheme.labelSmall?.copyWith(
                              color: t.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter(this.value, this.colors);
  final double value;
  final ColorScheme colors;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 2);
    final r = size.width / 2 - 1;
    final active = Color.lerp(colors.primary, colors.onSurface, .43)!;
    const count = 65;
    for (var i = 0; i < count; i++) {
      final fraction = i / (count - 1);
      final angle = math.pi * (1 - fraction);
      final axis = Offset(math.cos(angle), -math.sin(angle));
      final marker = i == (value * (count - 1)).round();
      final paint = Paint()
        ..color = marker
            ? colors.onSurface
            : (fraction < value ? active : colors.outlineVariant)
        ..strokeWidth = marker ? 2.1 : 1.5;
      canvas.drawLine(
        center + axis * (r - (marker ? 23 : 13)),
        center + axis * r,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.value != value || old.colors != colors;
}
