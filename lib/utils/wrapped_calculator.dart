import '../data/models/game.dart';
import '../data/models/match_record.dart';
import '../data/models/player.dart';

/// The year covered by the current Wrapped edition.
const int wrappedYear = 2026;

/// First moment at which Wrapped is no longer available (local time).
/// 7 January is the last day, which leaves time to look back after New Year's Eve.
final DateTime wrappedAvailableUntil = DateTime(wrappedYear + 1, 1, 8);

/// Whether Wrapped can be opened at [now].
bool isWrappedAvailable(DateTime now) =>
    now.year >= wrappedYear && now.isBefore(wrappedAvailableUntil);

/// A participant, identified by name because synced scores may lack a player id.
class WrappedPlayer {
  final String name;
  final String? imagePath;

  const WrappedPlayer({required this.name, this.imagePath});

  String get key => keyFor(name);

  static String keyFor(String name) => name.trim().toLowerCase();
}

/// A player together with a number of matches.
typedef PlayerCount = ({WrappedPlayer player, int count});

/// A game together with a number of matches.
typedef GameCount = ({Game game, int count});

/// All figures shown in one player's Wrapped.
class WrappedStats {
  final WrappedPlayer player;
  final int matches;
  final int differentGames;
  final int daysPlayed;
  final List<GameCount> topGames;
  final List<PlayerCount> topCoPlayers;
  final int wins;
  final int longestWinStreak;

  /// The player who most often finished ahead of [player].
  final PlayerCount? nemesis;

  /// The player whom [player] most often finished ahead of.
  final PlayerCount? favouriteOpponent;

  /// Matches per month; index 0 is January.
  final List<int> matchesPerMonth;

  /// 1 (January) to 12 (December).
  final int busiestMonth;

  /// [DateTime.monday] to [DateTime.sunday].
  final int favouriteWeekday;

  const WrappedStats({
    required this.player,
    required this.matches,
    required this.differentGames,
    required this.daysPlayed,
    required this.topGames,
    required this.topCoPlayers,
    required this.wins,
    required this.longestWinStreak,
    required this.nemesis,
    required this.favouriteOpponent,
    required this.matchesPerMonth,
    required this.busiestMonth,
    required this.favouriteWeekday,
  });

  int get winRatePercent => (wins / matches * 100).round();
}

/// Computes Wrapped figures from locally stored matches.
class WrappedCalculator {
  static const int _topCount = 5;

  final List<MatchRecord> matches;
  final Map<int, Player> _playersById;
  final Map<String, Player> _playersByKey;

  WrappedCalculator(List<MatchRecord> allMatches, List<Player> players)
    : matches = allMatches.where((m) => m.date.year == wrappedYear).toList()
        ..sort((a, b) {
          final byDate = a.date.compareTo(b.date);
          return byDate != 0 ? byDate : a.id.compareTo(b.id);
        }),
      _playersById = {for (final p in players) p.id: p},
      _playersByKey = {
        for (final p in players) WrappedPlayer.keyFor(p.name): p,
      };

  /// Everyone who took part this year, most matches first.
  List<PlayerCount> participants() {
    final tally = _PlayerTally();
    for (final match in matches) {
      _scoresByPlayer(match).values.forEach(tally.addEntry);
    }
    return tally.ranked();
  }

  /// The device owner: the player in the most matches, or null if that is a tie.
  static WrappedPlayer? detectOwner(List<PlayerCount> participants) {
    if (participants.isEmpty) return null;
    if (participants.length > 1 &&
        participants[0].count == participants[1].count) {
      return null;
    }
    return participants.first.player;
  }

  /// Figures for [player], or null if they have no matches this year.
  WrappedStats? statsFor(WrappedPlayer player) {
    final days = <DateTime>{};
    final gameCounts = <int, int>{};
    final games = <int, Game>{};
    final coPlayers = _PlayerTally();
    final lostTo = _PlayerTally();
    final beaten = _PlayerTally();
    final perMonth = List<int>.filled(12, 0);
    final perWeekday = List<int>.filled(7, 0);
    int played = 0;
    int wins = 0;
    int streak = 0;
    int longestStreak = 0;

    for (final match in matches) {
      final scores = _scoresByPlayer(match);
      final own = scores.remove(player.key);
      if (own == null) continue;

      played++;
      final date = match.date;
      days.add(DateTime(date.year, date.month, date.day));
      perMonth[date.month - 1]++;
      perWeekday[date.weekday - 1]++;

      final game = match.game.value;
      if (game != null) {
        games[game.id] = game;
        gameCounts[game.id] = (gameCounts[game.id] ?? 0) + 1;
      }

      if (own.placement == 1) {
        wins++;
        streak++;
        if (streak > longestStreak) longestStreak = streak;
      } else {
        streak = 0;
      }

      for (final other in scores.values) {
        coPlayers.addEntry(other);
        if (other.placement < own.placement) lostTo.addEntry(other);
        if (other.placement > own.placement) beaten.addEntry(other);
      }
    }

    if (played == 0) return null;

    final rankedGames = [
      for (final entry in gameCounts.entries)
        (game: games[entry.key]!, count: entry.value),
    ]..sort((a, b) {
        final byCount = b.count.compareTo(a.count);
        return byCount != 0
            ? byCount
            : a.game.name.toLowerCase().compareTo(b.game.name.toLowerCase());
      });

    return WrappedStats(
      player: player,
      matches: played,
      differentGames: games.length,
      daysPlayed: days.length,
      topGames: rankedGames.take(_topCount).toList(),
      topCoPlayers: coPlayers.ranked().take(_topCount).toList(),
      wins: wins,
      longestWinStreak: longestStreak,
      nemesis: lostTo.ranked().firstOrNull,
      favouriteOpponent: beaten.ranked().firstOrNull,
      matchesPerMonth: perMonth,
      busiestMonth: _indexOfMax(perMonth) + 1,
      favouriteWeekday: _indexOfMax(perWeekday) + 1,
    );
  }

  Map<String, _Entry> _scoresByPlayer(MatchRecord match) {
    final result = <String, _Entry>{};
    for (final score in match.playerScores) {
      final byId = _playersById[score.playerId];
      final name = byId?.name ?? score.playerName;
      if (name == null || name.trim().isEmpty) continue;
      final key = WrappedPlayer.keyFor(name);
      final profile = byId ?? _playersByKey[key];
      result.putIfAbsent(
        key,
        () => (
          player: WrappedPlayer(
            name: profile?.name ?? name.trim(),
            imagePath: profile?.imagePath,
          ),
          placement: score.placement,
        ),
      );
    }
    return result;
  }

  /// Index of the highest value; the earliest one wins a tie.
  static int _indexOfMax(List<int> values) {
    int best = 0;
    for (int i = 1; i < values.length; i++) {
      if (values[i] > values[best]) best = i;
    }
    return best;
  }
}

typedef _Entry = ({WrappedPlayer player, int placement});

class _PlayerTally {
  final _counts = <String, PlayerCount>{};

  void addEntry(_Entry entry) {
    final key = entry.player.key;
    _counts[key] = (
      player: entry.player,
      count: (_counts[key]?.count ?? 0) + 1,
    );
  }

  /// Highest count first; equal counts are sorted by name.
  List<PlayerCount> ranked() => _counts.values.toList()
    ..sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      return byCount != 0 ? byCount : a.player.key.compareTo(b.player.key);
    });
}
