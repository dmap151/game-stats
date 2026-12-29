import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';

/// Wrapped always uses the cinematic dark theme, whatever the app is set to.
final ThemeData wrappedTheme = AppTheme.darkTheme;

/// Colours of one slide.
typedef WrappedColors = ({Color background, Color foreground, Color accent});

/// Heavy headline type used for titles and oversized figures.
TextStyle wrappedDisplay(double size, Color color) => GoogleFonts.montserrat(
  fontSize: size,
  fontWeight: FontWeight.w900,
  height: 1,
  letterSpacing: -size * 0.03,
  color: color,
);

/// Board game pieces used as decoration.
enum WrappedPiece { meeple, die, hex }

/// Outline of a meeple inside a square of the given [size].
Path meeplePath(double size) {
  final body = Path()
    ..moveTo(.36, .34)
    ..cubicTo(.2, .38, .02, .44, .02, .54)
    ..cubicTo(.02, .63, .16, .62, .3, .6)
    ..lineTo(.1, .9)
    ..quadraticBezierTo(.06, .98, .15, .98)
    ..lineTo(.38, .98)
    ..quadraticBezierTo(.43, .98, .45, .93)
    ..lineTo(.5, .82)
    ..lineTo(.55, .93)
    ..quadraticBezierTo(.57, .98, .62, .98)
    ..lineTo(.85, .98)
    ..quadraticBezierTo(.94, .98, .9, .9)
    ..lineTo(.7, .6)
    ..cubicTo(.84, .62, .98, .63, .98, .54)
    ..cubicTo(.98, .44, .8, .38, .64, .34)
    ..close();
  final head = Path()
    ..addOval(Rect.fromCircle(center: const Offset(.5, .2), radius: .19));
  return Path.combine(
    PathOperation.union,
    body,
    head,
  ).transform(Matrix4.diagonal3Values(size, size, 1).storage);
}

/// Outline of a hexagon standing on its tip, filling [size].
Path hexPath(Size size) => Path()
  ..moveTo(size.width / 2, 0)
  ..lineTo(size.width, size.height * .25)
  ..lineTo(size.width, size.height * .75)
  ..lineTo(size.width / 2, size.height)
  ..lineTo(0, size.height * .75)
  ..lineTo(0, size.height * .25)
  ..close();

/// Outline of a die showing five; the pips are holes.
Path _diePath(double size) {
  final path = Path()
    ..fillType = PathFillType.evenOdd
    ..addRRect(
      RRect.fromRectAndRadius(
        Offset.zero & Size.square(size),
        Radius.circular(size * .2),
      ),
    );
  for (final pip in const [
    Offset(.25, .25),
    Offset(.75, .25),
    Offset(.5, .5),
    Offset(.25, .75),
    Offset(.75, .75),
  ]) {
    path.addOval(Rect.fromCircle(center: pip * size, radius: size * .09));
  }
  return path;
}

/// Scatters large pieces along the edges, leaving the middle to the content.
class WrappedPiecesPainter extends CustomPainter {
  final Color color;
  final WrappedPiece piece;

  /// Horizontal shift in screen widths, used for parallax while swiping.
  final double shift;

  /// Fills the area below a diagonal, for the versus slide.
  final Color? splitColor;

  const WrappedPiecesPainter({
    required this.color,
    required this.piece,
    this.shift = 0,
    this.splitColor,
  });

  /// Centre (relative to the canvas), size (relative to its shorter side),
  /// rotation in turns and depth.
  static const _layout = [
    (x: .95, y: .16, size: .62, turn: .06, depth: .5),
    (x: .02, y: .9, size: .74, turn: -.05, depth: .35),
    (x: .06, y: .2, size: .2, turn: -.08, depth: .9),
    (x: .93, y: .8, size: .26, turn: .1, depth: .8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    if (splitColor != null) {
      canvas.drawPath(
        Path()
          ..moveTo(0, size.height * .62)
          ..lineTo(size.width, size.height * .48)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
        Paint()..color = splitColor!,
      );
    }
    final paint = Paint()..color = color.withValues(alpha: .16);
    for (final spot in _layout) {
      final extent = spot.size * size.shortestSide;
      canvas
        ..save()
        ..translate(
          (spot.x + shift * spot.depth) * size.width,
          spot.y * size.height,
        )
        ..rotate(spot.turn * 2 * math.pi)
        ..translate(-extent / 2, -extent / 2)
        ..drawPath(switch (piece) {
          WrappedPiece.meeple => meeplePath(extent),
          WrappedPiece.die => _diePath(extent),
          WrappedPiece.hex => hexPath(Size(extent * .87, extent)),
        }, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(WrappedPiecesPainter old) =>
      old.color != color ||
      old.piece != piece ||
      old.shift != shift ||
      old.splitColor != splitColor;
}

/// A single solid meeple.
class MeepleIcon extends StatelessWidget {
  final double size;
  final Color color;

  const MeepleIcon({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _MeeplePainter(color));
}

class _MeeplePainter extends CustomPainter {
  final Color color;

  const _MeeplePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawPath(meeplePath(size.shortestSide), Paint()..color = color);

  @override
  bool shouldRepaint(_MeeplePainter old) => old.color != color;
}
