import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/l10n_extension.dart';
import '../../../utils/wrapped_calculator.dart';
import 'wrapped_avatar.dart';
import 'wrapped_motion.dart';
import 'wrapped_style.dart';

/// The player at a round table, with co-players seated around it.
/// The more matches together, the bigger the seat.
class WrappedTable extends StatelessWidget {
  final WrappedStats stats;
  final WrappedColors colors;

  const WrappedTable({super.key, required this.stats, required this.colors});

  static const double _seatWidth = 104;

  @override
  Widget build(BuildContext context) {
    final guests = stats.topCoPlayers;
    final maxCount = guests.first.count;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, 400.0);
        final height = width * 1.2;
        final center = Offset(width / 2, height / 2);
        final tableSize = width * .4;

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fromRect(
                rect: Rect.fromCircle(center: center, radius: tableSize / 2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.accent,
                    border: Border.all(
                      color: colors.foreground.withValues(alpha: .35),
                      width: 6,
                      strokeAlign: BorderSide.strokeAlignInside,
                    ),
                  ),
                  child: Center(
                    child: WrappedAvatar(
                      name: stats.player.name,
                      imagePath: stats.player.imagePath,
                      radius: width * .1,
                    ),
                  ),
                ),
              ),
              for (final (index, guest) in guests.indexed)
                _seat(
                  context,
                  guest,
                  index,
                  center +
                      Offset.fromDirection(
                        -math.pi / 2 + index * 2 * math.pi / guests.length,
                      ).scale(width * .36, height * .39),
                  radius: width * (.065 + .045 * guest.count / maxCount),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _seat(
    BuildContext context,
    PlayerCount guest,
    int index,
    Offset position, {
    required double radius,
  }) {
    final textTheme = wrappedTheme.textTheme;
    return Positioned(
      left: position.dx - _seatWidth / 2,
      top: position.dy,
      width: _seatWidth,
      child: FractionalTranslation(
        translation: const Offset(0, -.5),
        child: WrappedReveal(
          order: index,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: radius + 3,
                backgroundColor: colors.foreground,
                child: WrappedAvatar(
                  name: guest.player.name,
                  imagePath: guest.player.imagePath,
                  radius: radius,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                guest.player.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(color: colors.foreground),
              ),
              Text(
                context.l10n.matchCount(guest.count),
                style: textTheme.bodySmall?.copyWith(color: colors.foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
