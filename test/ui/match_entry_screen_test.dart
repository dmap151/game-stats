import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_stats/data/models/game.dart';
import 'package:game_stats/data/models/match_record.dart';
import 'package:game_stats/data/models/player.dart';
import 'package:game_stats/l10n/app_localizations.dart';
import 'package:game_stats/providers/providers.dart';
import 'package:game_stats/ui/screens/match_entry_screen.dart';
import 'package:game_stats/ui/widgets/player_entry_card.dart';
import 'package:game_stats/ui/widgets/primary_button.dart';

void main() {
  testWidgets('MatchEntryScreen has compact PrimaryButton in AppBar for new match', (
    tester,
  ) async {
    final player = Player()
      ..id = 1
      ..name = 'Alice';

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playersProvider.overrideWith((ref) => Stream.value([player])),
          matchRecordsProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('de'),
          home: MatchEntryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify AppBar contains the compact PrimaryButton in actions with "Speichern" label
    final appBarSaveFinder = find.descendant(
      of: find.byType(AppBar),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is PrimaryButton &&
            widget.label == 'Speichern' &&
            widget.isCompact == true &&
            widget.icon == Icons.save_outlined,
      ),
    );
    expect(appBarSaveFinder, findsOneWidget);

    // Verify text "Speichern" is displayed inside the AppBar button
    expect(
      find.descendant(
        of: appBarSaveFinder,
        matching: find.text('Speichern'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('MatchEntryScreen has compact PrimaryButton in AppBar for editing match', (
    tester,
  ) async {
    final game = Game()
      ..id = 1
      ..name = 'Catan';

    final player = Player()
      ..id = 1
      ..name = 'Alice';

    final existingMatch = MatchRecord()
      ..id = 101
      ..date = DateTime(2025, 5, 20)
      ..playerScores = [
        PlayerScore()
          ..playerId = 1
          ..playerName = 'Alice'
          ..placement = 1
          ..score = 10,
      ];
    existingMatch.game.value = game;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playersProvider.overrideWith((ref) => Stream.value([player])),
          matchRecordsProvider.overrideWith((ref) => Stream.value([existingMatch])),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: MatchEntryScreen(existingMatch: existingMatch),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify AppBar contains the compact PrimaryButton with "Änderungen speichern"
    final appBarSaveFinder = find.descendant(
      of: find.byType(AppBar),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is PrimaryButton &&
            widget.label == 'Änderungen speichern' &&
            widget.isCompact == true &&
            widget.icon == Icons.save_outlined,
      ),
    );
    expect(appBarSaveFinder, findsOneWidget);

    expect(
      find.descendant(
        of: appBarSaveFinder,
        matching: find.text('Änderungen speichern'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Removing a player keeps remaining entries intact', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final game = Game()
      ..id = 1
      ..name = 'Catan';

    final players = [
      Player()
        ..id = 1
        ..name = 'Alice',
      Player()
        ..id = 2
        ..name = 'Bob',
      Player()
        ..id = 3
        ..name = 'Carol',
      Player()
        ..id = 4
        ..name = 'Dave',
    ];

    final existingMatch = MatchRecord()
      ..id = 102
      ..date = DateTime(2025, 5, 20)
      ..playerScores = [
        PlayerScore()
          ..playerId = 1
          ..playerName = 'Alice'
          ..placement = 1
          ..score = 50,
        PlayerScore()
          ..playerId = 2
          ..playerName = 'Bob'
          ..placement = 2
          ..score = 40,
        PlayerScore()
          ..playerId = 3
          ..playerName = 'Carol'
          ..placement = 3
          ..score = 30,
        PlayerScore()
          ..playerId = 4
          ..playerName = 'Dave'
          ..placement = 4
          ..score = 20,
      ];
    existingMatch.game.value = game;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playersProvider.overrideWith((ref) => Stream.value(players)),
          matchRecordsProvider.overrideWith((ref) => Stream.value([existingMatch])),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: MatchEntryScreen(existingMatch: existingMatch),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Remove Bob (index 1)
    final removeButtons = find.descendant(
      of: find.byType(PlayerEntryCard),
      matching: find.byIcon(Icons.remove_circle_outline),
    );
    await tester.tap(removeButtons.at(1));
    await tester.pumpAndSettle();

    final cards = find.byType(PlayerEntryCard);
    expect(cards, findsNWidgets(3));

    List<String> cardFieldTexts(int index) {
      final fields = tester.widgetList<EditableText>(
        find.descendant(of: cards.at(index), matching: find.byType(EditableText)),
      );
      return fields.map((f) => f.controller.text).toList();
    }

    expect(cardFieldTexts(0), ['Alice', '1', '50']);
    expect(cardFieldTexts(1), ['Carol', '3', '30']);
    expect(cardFieldTexts(2), ['Dave', '4', '20']);
  });
}
