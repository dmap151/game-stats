import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../utils/wrapped_calculator.dart';
import 'wrapped_motion.dart';
import 'wrapped_style.dart';

/// The twelve months as a hex board; busier months glow brighter.
class WrappedHoneycomb extends StatelessWidget {
  final WrappedStats stats;
  final WrappedColors colors;

  const WrappedHoneycomb({
    super.key,
    required this.stats,
    required this.colors,
  });

  static const int _columns = 4;
  static const double _gap = 4;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final months = DateFormat.MMM(locale).dateSymbols.STANDALONESHORTMONTHS;
    final empty = wrappedTheme.colorScheme.surfaceContainerHigh;
    final maxCount = stats.matchesPerMonth.reduce(math.max);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, 400.0);
        final pitch = width / (_columns + .5);
        final cell = Size(pitch - _gap, (pitch - _gap) * 1.1547);
        final rowPitch = pitch * 1.1547 * .75;

        return SizedBox(
          width: width,
          height: rowPitch * 2 + cell.height,
          child: Stack(
            children: [
              for (final (month, count) in stats.matchesPerMonth.indexed)
                Positioned(
                  left:
                      (month % _columns + (month ~/ _columns).isOdd.toHalf()) *
                      pitch,
                  top: (month ~/ _columns) * rowPitch,
                  width: cell.width,
                  height: cell.height,
                  child: WrappedReveal(
                    order: month ~/ 2,
                    child: _tile(
                      months[month],
                      count,
                      Color.lerp(empty, colors.accent, count / maxCount)!,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _tile(String month, int count, Color fill) {
    final foreground =
        ThemeData.estimateBrightnessForColor(fill) == Brightness.light
        ? wrappedTheme.colorScheme.onSecondary
        : wrappedTheme.colorScheme.onSurface;
    return CustomPaint(
      painter: _HexPainter(fill),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(
                month,
                style: wrappedTheme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                ),
              ),
              Text('$count', style: wrappedDisplay(22, foreground)),
            ],
          ),
        ),
      ),
    );
  }
}

extension on bool {
  double toHalf() => this ? .5 : 0;
}

class _HexPainter extends CustomPainter {
  final Color color;

  const _HexPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawPath(hexPath(size), Paint()..color = color);

  @override
  bool shouldRepaint(_HexPainter old) => old.color != color;
}
