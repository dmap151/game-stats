import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/wrapped_calculator.dart';
import 'providers.dart';

const String _wrappedPlayerPrefKey = 'wrapped_player';

/// Current time; overridden in tests.
final wrappedClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Whether the dashboard should offer Wrapped: in time and with matches to show.
final wrappedAvailableProvider = Provider<bool>((ref) {
  if (!isWrappedAvailable(ref.watch(wrappedClockProvider)())) return false;
  final records = ref.watch(matchRecordsProvider).valueOrNull ?? const [];
  return records.any(
    (r) => r.date.year == wrappedYear && r.playerScores.isNotEmpty,
  );
});

/// The player picked via "Not you?", or null to detect the owner automatically.
class WrappedPlayerChoice extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_wrappedPlayerPrefKey);
    } catch (e) {
      debugPrint('Error loading wrapped player: $e');
      return null;
    }
  }

  Future<void> choose(WrappedPlayer player) async {
    state = AsyncData(player.key);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_wrappedPlayerPrefKey, player.key);
    } catch (e) {
      debugPrint('Error saving wrapped player: $e');
    }
  }
}

final wrappedPlayerChoiceProvider =
    AsyncNotifierProvider<WrappedPlayerChoice, String?>(
      WrappedPlayerChoice.new,
    );

final _wrappedCalculatorProvider = Provider<WrappedCalculator>((ref) {
  return WrappedCalculator(
    ref.watch(matchRecordsProvider).valueOrNull ?? const [],
    ref.watch(playersProvider).valueOrNull ?? const [],
  );
});

/// Everyone who took part in a match this year, most matches first.
final wrappedParticipantsProvider = Provider<List<PlayerCount>>((ref) {
  return ref.watch(_wrappedCalculatorProvider).participants();
});

/// The player this Wrapped is about, or null if the user has to choose.
final wrappedOwnerProvider = Provider<WrappedPlayer?>((ref) {
  final participants = ref.watch(wrappedParticipantsProvider);
  final chosen = ref.watch(wrappedPlayerChoiceProvider).valueOrNull;
  for (final participant in participants) {
    if (participant.player.key == chosen) return participant.player;
  }
  return WrappedCalculator.detectOwner(participants);
});

/// Wrapped figures for [wrappedOwnerProvider].
final wrappedStatsProvider = Provider<WrappedStats?>((ref) {
  final owner = ref.watch(wrappedOwnerProvider);
  if (owner == null) return null;
  return ref.watch(_wrappedCalculatorProvider).statsFor(owner);
});
