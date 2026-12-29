import 'package:flutter/material.dart';

import 'wrapped_avatar.dart';

/// Background and matching text colour of a slide.
typedef WrappedColors = ({Color background, Color foreground});

/// Common layout: a heading above centred content that scrolls if it must.
class WrappedSlide extends StatelessWidget {
  final String? title;
  final WrappedColors colors;
  final List<Widget> children;

  const WrappedSlide({
    super.key,
    this.title,
    required this.colors,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = colors.foreground;

    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(
          bodyColor: foreground,
          displayColor: foreground,
        ),
      ),
      child: Builder(
        builder: (context) => LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 32).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 32),
                  ],
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A large number with a caption below.
class WrappedBigNumber extends StatelessWidget {
  final String value;
  final String label;

  const WrappedBigNumber({super.key, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text(value, style: textTheme.displayLarge),
          Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

/// One row of a top list or a highlighted player.
class WrappedRow extends StatelessWidget {
  final int? rank;
  final String name;
  final String? imagePath;
  final String detail;

  const WrappedRow({
    super.key,
    this.rank,
    required this.name,
    this.imagePath,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          if (rank != null)
            SizedBox(
              width: 32,
              child: Text('$rank', style: textTheme.headlineMedium),
            ),
          WrappedAvatar(name: name, imagePath: imagePath),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                Text(detail, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
