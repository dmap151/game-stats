import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n_extension.dart';
import '../../../providers/wrapped_provider.dart';
import 'wrapped_avatar.dart';

/// Lets the user say which player they are.
class WrappedPlayerPicker extends ConsumerWidget {
  /// Called after a player was picked, e.g. to close a bottom sheet.
  final VoidCallback? onPicked;

  const WrappedPlayerPicker({super.key, this.onPicked});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final participants = ref.watch(wrappedParticipantsProvider);

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.wrappedWhoAreYou,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        for (final (:player, :count) in participants)
          ListTile(
            leading: WrappedAvatar(
              name: player.name,
              imagePath: player.imagePath,
            ),
            title: Text(player.name),
            subtitle: Text(l10n.matchCount(count)),
            onTap: () {
              ref.read(wrappedPlayerChoiceProvider.notifier).choose(player);
              onPicked?.call();
            },
          ),
      ],
    );
  }
}
