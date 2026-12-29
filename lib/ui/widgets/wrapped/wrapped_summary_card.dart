import 'package:flutter/material.dart';

import '../../../l10n/l10n_extension.dart';
import '../../../utils/wrapped_calculator.dart';
import 'wrapped_avatar.dart';
import 'wrapped_style.dart';

/// The playing card that is shared as an image.
class WrappedSummaryCard extends StatelessWidget {
  final WrappedStats stats;

  const WrappedSummaryCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = wrappedTheme.colorScheme;
    final textTheme = wrappedTheme.textTheme;
    final topGame = stats.topGames.firstOrNull;
    final topCoPlayer = stats.topCoPlayers.firstOrNull;

    Widget figure(int value, String label, Color color) => Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('$value', style: wrappedDisplay(40, color)),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium,
          ),
        ],
      ),
    );

    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: textTheme.bodyMedium)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ColoredBox(
              color: scheme.secondary,
              child: CustomPaint(
                painter: WrappedPiecesPainter(
                  color: scheme.onSecondary,
                  piece: WrappedPiece.meeple,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.wrappedTitle(wrappedYear),
                              style: textTheme.titleMedium?.copyWith(
                                color: scheme.onSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              stats.player.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: wrappedDisplay(32, scheme.onSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      WrappedAvatar(
                        name: stats.player.name,
                        imagePath: stats.player.imagePath,
                        radius: 36,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      figure(
                        stats.matches,
                        l10n.matchesCount,
                        scheme.secondary,
                      ),
                      figure(
                        stats.differentGames,
                        l10n.games,
                        scheme.onPrimaryContainer,
                      ),
                      figure(stats.wins, l10n.winsCount, scheme.tertiary),
                    ],
                  ),
                  const SizedBox(height: 8),
                  line(l10n.winRateLabel, '${stats.winRatePercent}%'),
                  if (topGame != null)
                    line(l10n.mostPlayedGame, topGame.game.name),
                  if (topCoPlayer != null)
                    line(l10n.wrappedTopCoPlayer, topCoPlayer.player.name),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MeepleIcon(size: 16, color: scheme.secondary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.appTitle,
                          style: textTheme.labelSmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
