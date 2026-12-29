import 'package:flutter/material.dart';

import '../../../utils/wrapped_calculator.dart';
import 'wrapped_avatar.dart';
import 'wrapped_motion.dart';
import 'wrapped_style.dart';

/// Space kept free at the top for the progress bar and close button.
const double wrappedHeaderHeight = 56;

/// One full-screen page: coloured backdrop with pieces, title and content.
class WrappedSlide extends StatelessWidget {
  final String? title;
  final WrappedColors colors;
  final WrappedPiece piece;
  final Color? splitColor;
  final List<Widget> children;

  const WrappedSlide({
    super.key,
    this.title,
    required this.colors,
    required this.piece,
    this.splitColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: wrappedHeaderHeight),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 32).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Column(
                mainAxisAlignment: title == null
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.spaceBetween,
                children: [
                  if (title != null)
                    SizedBox(
                      width: double.infinity,
                      child: Text(
                        title!,
                        style: wrappedDisplay(38, colors.foreground),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(children: children),
                  ),
                  if (title != null) const SizedBox.shrink(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An oversized figure that shrinks to fit, with its label below.
class WrappedHugeNumber extends StatelessWidget {
  final int value;
  final String label;
  final Color color;

  const WrappedHugeNumber({
    super.key,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: WrappedCountUp(
            value: value,
            style: wrappedDisplay(170, color),
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: wrappedDisplay(22, color),
        ),
      ],
    );
  }
}

/// A slightly tilted tile with a figure, like a game tile on the table.
class WrappedTile extends StatelessWidget {
  final int value;
  final String label;
  final double tilt;
  final Color background;
  final Color foreground;

  const WrappedTile({
    super.key,
    required this.value,
    required this.label,
    required this.tilt,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tilt,
      child: Container(
        constraints: const BoxConstraints(minHeight: 140),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: WrappedCountUp(
                value: value,
                style: wrappedDisplay(52, foreground),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: wrappedTheme.textTheme.titleSmall?.copyWith(
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Large avatar with name and one line of detail.
class WrappedSpotlight extends StatelessWidget {
  final String name;
  final String? imagePath;
  final String detail;
  final Color ring;
  final Color foreground;
  final double radius;

  const WrappedSpotlight({
    super.key,
    required this.name,
    this.imagePath,
    required this.detail,
    required this.ring,
    required this.foreground,
    this.radius = 52,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: radius + 6,
          backgroundColor: ring,
          child: WrappedAvatar(
            name: name,
            imagePath: imagePath,
            radius: radius,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: wrappedDisplay(28, foreground),
        ),
        const SizedBox(height: 6),
        Text(
          detail,
          textAlign: TextAlign.center,
          style: wrappedTheme.textTheme.titleMedium?.copyWith(
            color: foreground,
          ),
        ),
      ],
    );
  }
}

/// A runner-up game whose bar is as long as its share of the top game.
class WrappedGameBar extends StatelessWidget {
  final int rank;
  final GameCount entry;
  final int maxCount;
  final String? imagePath;
  final WrappedColors colors;

  const WrappedGameBar({
    super.key,
    required this.rank,
    required this.entry,
    required this.maxCount,
    required this.imagePath,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = colors.foreground;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text('$rank', style: wrappedDisplay(22, colors.accent)),
          ),
          WrappedAvatar(name: entry.game.name, imagePath: imagePath),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.game.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: wrappedTheme.textTheme.titleMedium?.copyWith(
                          color: foreground,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${entry.count}',
                      style: wrappedDisplay(18, foreground),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                FractionallySizedBox(
                  widthFactor: entry.count / maxCount,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors.accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
