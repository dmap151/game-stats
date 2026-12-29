import 'dart:io';

import 'package:flutter/material.dart';

/// Round picture with the first letter of [name] as a fallback.
class WrappedAvatar extends StatelessWidget {
  final String name;
  final String? imagePath;
  final double radius;

  const WrappedAvatar({
    super.key,
    required this.name,
    this.imagePath,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initial = Text(
      name.isEmpty ? '?' : name.characters.first.toUpperCase(),
      style: TextStyle(
        color: colors.onSurface,
        fontSize: radius * 0.8,
        fontWeight: FontWeight.bold,
      ),
    );

    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.surfaceContainerHighest,
      child: imagePath == null || imagePath!.isEmpty
          ? initial
          : ClipOval(
              child: Image.file(
                File(imagePath!),
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                cacheWidth: 200,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => initial,
              ),
            ),
    );
  }
}
