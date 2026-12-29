import 'package:flutter/material.dart';

import '../../../l10n/l10n_extension.dart';
import '../../../utils/wrapped_calculator.dart';
import 'wrapped_avatar.dart';

/// The card that is shared as an image, so it paints its own background.
class WrappedSummaryCard extends StatelessWidget {
  final WrappedStats stats;

  const WrappedSummaryCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    );
    final topGame = stats.topGames.firstOrNull;
    final topCoPlayer = stats.topCoPlayers.firstOrNull;

    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: textTheme.bodyMedium)),
          const SizedBox(width: 16),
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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      color: colors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WrappedAvatar(
            name: stats.player.name,
            imagePath: stats.player.imagePath,
            radius: 32,
          ),
          const SizedBox(height: 12),
          Text(
            stats.player.name,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          Text(
            l10n.wrappedTitle(wrappedYear),
            style: textTheme.titleMedium?.copyWith(color: colors.primary),
          ),
          const SizedBox(height: 16),
          line(l10n.matchesPlayed, '${stats.matches}'),
          line(l10n.wrappedDifferentGames, '${stats.differentGames}'),
          line(l10n.winsCount, '${stats.wins} (${stats.winRatePercent}%)'),
          if (topGame != null) line(l10n.mostPlayedGame, topGame.game.name),
          if (topCoPlayer != null)
            line(l10n.wrappedTopCoPlayer, topCoPlayer.player.name),
          const SizedBox(height: 8),
          Text(l10n.appTitle, style: textTheme.labelSmall),
        ],
      ),
    );
  }
}
