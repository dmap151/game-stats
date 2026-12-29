import 'package:flutter/material.dart';

Duration _duration(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);

/// Pops its child in once; a higher [order] starts later.
class WrappedReveal extends StatelessWidget {
  final int order;
  final Widget child;

  const WrappedReveal({super.key, this.order = 0, required this.child});

  @override
  Widget build(BuildContext context) {
    final delay = 100 + order * 90;
    final total = delay + 450;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: _duration(context, total),
      curve: Interval(delay / total, 1),
      builder: (context, t, child) => Opacity(
        opacity: Curves.easeOut.transform(t),
        child: Transform.scale(
          scale: .7 + .3 * Curves.easeOutBack.transform(t),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Counts up to [value] once.
class WrappedCountUp extends StatelessWidget {
  final int value;
  final TextStyle style;

  const WrappedCountUp({super.key, required this.value, required this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: _duration(context, 1000),
      curve: Curves.easeOutCubic,
      builder: (context, current, _) => Text('$current', style: style),
    );
  }
}
