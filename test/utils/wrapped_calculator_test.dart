import 'package:flutter_test/flutter_test.dart';
import 'package:game_stats/data/models/game.dart';
import 'package:game_stats/data/models/match_record.dart';
import 'package:game_stats/data/models/player.dart';
import 'package:game_stats/utils/wrapped_calculator.dart';

int _nextId = 1;

/// Builds a match; [placements] maps player names to placements.
MatchRecord _match(DateTime date, Map<String, int> placements, {Game? game}) {
  final match = MatchRecord()
    ..id = _nextId++
    ..date = date
    ..numberOfPlayers = placements.length
    ..playerScores = [
      for (final entry in placements.entries)
        PlayerScore()
          ..playerName = entry.key
          ..placement = entry.value,
    ];
  match.game.value = game;
  return match;
}

Game _game(int id, String name) => Game()
  ..id = id
  ..name = name;

const _finn = WrappedPlayer(name: 'Finn');

void main() {
  group('isWrappedAvailable', () {
    test('ends after 7 January of the following year', () {
      expect(isWrappedAvailable(DateTime(2025, 12, 31, 23, 59)), isFalse);
      expect(isWrappedAvailable(DateTime(2026, 1, 1)), isTrue);
      expect(isWrappedAvailable(DateTime(2026, 12, 31, 23, 59)), isTrue);
      expect(isWrappedAvailable(DateTime(2027, 1, 7, 23, 59)), isTrue);
      expect(isWrappedAvailable(DateTime(2027, 1, 8)), isFalse);
    });
  });

  group('WrappedCalculator', () {
    test('only counts matches from 1 January to 31 December', () {
      final calculator = WrappedCalculator([
        _match(DateTime(2025, 12, 31, 23, 59), {'Finn': 1}),
        _match(DateTime(2026, 1, 1), {'Finn': 1}),
        _match(DateTime(2026, 12, 31, 23, 59), {'Finn': 1}),
        _match(DateTime(2027, 1, 1), {'Finn': 1}),
      ], []);

      expect(calculator.statsFor(_finn)!.matches, 2);
    });

    test('detects the owner, but not when there is a tie', () {
      final day = DateTime(2026, 3, 1);
      final matches = [
        _match(day, {'Finn': 1, 'Alex': 2}),
        _match(day, {'Finn': 1, 'Alex': 2}),
      ];
      expect(
        WrappedCalculator.detectOwner(
          WrappedCalculator(matches, []).participants(),
        ),
        isNull,
      );

      matches.add(_match(day, {'Finn': 2, 'Mia': 1}));
      expect(
        WrappedCalculator.detectOwner(
          WrappedCalculator(matches, []).participants(),
        )!.name,
        'Finn',
      );
      expect(WrappedCalculator.detectOwner([]), isNull);
    });

    test('ranks games and co-players, sorting ties by name', () {
      final azul = _game(1, 'Azul');
      final catan = _game(2, 'Catan');
      final chess = _game(3, 'Chess');
      final day = DateTime(2026, 3, 1);
      final stats = WrappedCalculator([
        _match(day, {'Finn': 1, 'Mia': 2, 'Alex': 3}, game: chess),
        _match(day, {'Finn': 1, 'Mia': 2, 'Alex': 3}, game: catan),
        _match(day, {'Finn': 1, 'Zoe': 2}, game: catan),
        _match(day, {'Finn': 1}, game: azul),
        _match(day, {'Finn': 1}),
        // Without Finn, so it must not count.
        _match(day, {'Mia': 1, 'Zoe': 2}, game: azul),
      ], []).statsFor(_finn)!;

      expect(stats.matches, 5);
      expect(stats.differentGames, 3);
      expect(stats.daysPlayed, 1);
      expect(
        stats.topGames.map((e) => '${e.game.name} ${e.count}'),
        ['Catan 2', 'Azul 1', 'Chess 1'],
      );
      expect(
        stats.topCoPlayers.map((e) => '${e.player.name} ${e.count}'),
        ['Alex 2', 'Mia 2', 'Zoe 1'],
      );
    });

    test('computes wins and the longest streak in date order', () {
      final stats = WrappedCalculator([
        _match(DateTime(2026, 5, 4), {'Finn': 1}),
        _match(DateTime(2026, 5, 1), {'Finn': 1}),
        _match(DateTime(2026, 5, 3), {'Finn': 2}),
        _match(DateTime(2026, 5, 5), {'Finn': 1}),
        _match(DateTime(2026, 5, 2), {'Finn': 1}),
        _match(DateTime(2026, 5, 6), {'Finn': 1}),
      ], []).statsFor(_finn)!;

      expect(stats.wins, 5);
      expect(stats.longestWinStreak, 3);
      expect(stats.winRatePercent, 83);
    });

    test('finds rivals and ignores equal placements', () {
      final day = DateTime(2026, 3, 1);
      final stats = WrappedCalculator([
        _match(day, {'Finn': 2, 'Mia': 1, 'Alex': 3, 'Zoe': 2}),
        _match(day, {'Finn': 2, 'Mia': 1, 'Alex': 3, 'Zoe': 2}),
      ], []).statsFor(_finn)!;

      expect(stats.nemesis!.player.name, 'Mia');
      expect(stats.nemesis!.count, 2);
      expect(stats.favouriteOpponent!.player.name, 'Alex');
      expect(stats.favouriteOpponent!.count, 2);
    });

    test('has no rivals when playing alone', () {
      final stats = WrappedCalculator([
        _match(DateTime(2026, 3, 1), {'Finn': 1}),
      ], []).statsFor(_finn)!;

      expect(stats.nemesis, isNull);
      expect(stats.favouriteOpponent, isNull);
      expect(stats.topCoPlayers, isEmpty);
      expect(stats.topGames, isEmpty);
    });

    test('finds the busiest month and favourite weekday', () {
      final stats = WrappedCalculator([
        _match(DateTime(2026, 1, 5), {'Finn': 1}), // Monday
        _match(DateTime(2026, 6, 5), {'Finn': 1}), // Friday
        _match(DateTime(2026, 6, 12), {'Finn': 1}), // Friday
      ], []).statsFor(_finn)!;

      expect(stats.matchesPerMonth, [1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0]);
      expect(stats.busiestMonth, 6);
      expect(stats.favouriteWeekday, DateTime.friday);
    });

    test('merges scores with and without id and keeps deleted players', () {
      final finn = Player()
        ..id = 7
        ..name = 'Finn'
        ..imagePath = '/finn.png';
      final withOldName = _match(DateTime(2026, 2, 1), {'Finni': 1, 'Gone': 2});
      withOldName.playerScores.first.playerId = 7;
      final withoutId = _match(DateTime(2026, 2, 2), {'finn ': 1, 'Gone': 2});

      final calculator = WrappedCalculator([withOldName, withoutId], [finn]);
      final stats = calculator.statsFor(_finn)!;

      expect(calculator.participants(), hasLength(2));
      expect(stats.matches, 2);
      expect(calculator.participants().first.player.imagePath, '/finn.png');
      expect(stats.topCoPlayers.single.player.name, 'Gone');
    });

    test('returns nothing without matches', () {
      final calculator = WrappedCalculator([], []);
      expect(calculator.participants(), isEmpty);
      expect(calculator.statsFor(_finn), isNull);
    });
  });
}
