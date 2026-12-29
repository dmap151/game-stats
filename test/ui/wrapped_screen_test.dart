import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_stats/data/models/game.dart';
import 'package:game_stats/data/models/match_record.dart';
import 'package:game_stats/data/models/player.dart';
import 'package:game_stats/l10n/l10n_extension.dart';
import 'package:game_stats/providers/providers.dart';
import 'package:game_stats/providers/wrapped_provider.dart';
import 'package:game_stats/services/wrapped_share_service.dart';
import 'package:game_stats/ui/screens/dashboard_screen.dart';
import 'package:game_stats/ui/screens/wrapped_screen.dart';
import 'package:game_stats/ui/widgets/wrapped/wrapped_player_picker.dart';
import 'package:game_stats/ui/widgets/wrapped/wrapped_summary_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeShareService implements WrappedShareService {
  final shared = <Uint8List>[];

  @override
  Future<void> shareImage(Uint8List png, {Rect? origin}) async {
    shared.add(png);
  }
}

MatchRecord _match(int id, Map<String, int> placements) {
  final match = MatchRecord()
    ..id = id
    ..date = DateTime(2026, 6, id)
    ..numberOfPlayers = placements.length
    ..playerScores = [
      for (final entry in placements.entries)
        PlayerScore()
          ..playerName = entry.key
          ..placement = entry.value,
    ];
  match.game.value = Game()
    ..id = 1
    ..name = 'Catan';
  return match;
}

final _matches = [
  _match(1, {'Finn': 1, 'Alex': 2}),
  _match(2, {'Finn': 2, 'Mia': 1}),
  _match(3, {'Finn': 1, 'Alex': 2}),
];

Widget _app(
  Widget home, {
  List<MatchRecord>? matches,
  DateTime? now,
  WrappedShareService? shareService,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: [
      matchRecordsProvider.overrideWith(
        (ref) => Stream.value(matches ?? _matches),
      ),
      playersProvider.overrideWith((ref) => Stream.value(<Player>[])),
      wrappedClockProvider.overrideWithValue(
        () => now ?? DateTime(2026, 12, 29),
      ),
      if (shareService != null)
        wrappedShareServiceProvider.overrideWithValue(shareService),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

Future<void> _swipe(WidgetTester tester) async {
  await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('dashboard banner opens Wrapped', (tester) async {
    await tester.pumpWidget(_app(const DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Wrapped 2026'));
    await tester.pumpAndSettle();

    expect(find.byType(WrappedScreen), findsOneWidget);
    expect(find.text('Finn, this was your year in games!'), findsOneWidget);
  });

  testWidgets('dashboard banner is hidden after the end date', (tester) async {
    await tester.pumpWidget(
      _app(const DashboardScreen(), now: DateTime(2027, 1, 8)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Wrapped 2026'), findsNothing);
  });

  testWidgets('dashboard banner disappears when the app resumes too late', (
    tester,
  ) async {
    DateTime now = DateTime(2027, 1, 7, 23);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchRecordsProvider.overrideWith((ref) => Stream.value(_matches)),
          wrappedClockProvider.overrideWithValue(() => now),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Wrapped 2026'), findsOneWidget);

    now = DateTime(2027, 1, 8);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('Wrapped 2026'), findsNothing);
  });

  testWidgets('dashboard banner is hidden without matches', (tester) async {
    await tester.pumpWidget(_app(const DashboardScreen(), matches: []));
    await tester.pumpAndSettle();
    expect(find.text('Wrapped 2026'), findsNothing);
  });

  testWidgets('swipes through all slides and shares the summary', (
    tester,
  ) async {
    final shareService = _FakeShareService();
    await tester.pumpWidget(
      _app(const WrappedScreen(), shareService: shareService),
    );
    await tester.pumpAndSettle();

    for (final title in [
      'Your year in numbers',
      'Your top games',
      'Who you played with',
      'Your wins',
      'Your rivals',
      'Your rhythm',
    ]) {
      await _swipe(tester);
      expect(find.text(title), findsOneWidget);
    }
    await _swipe(tester);
    expect(find.byType(WrappedSummaryCard), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);

    await tester.ensureVisible(find.text('Share'));
    await tester.runAsync(() async {
      await tester.tap(find.text('Share'));
      for (int i = 0; i < 50 && shareService.shared.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pumpAndSettle();

    // PNG signature
    expect(shareService.shared.single.sublist(1, 4), 'PNG'.codeUnits);
  });

  testWidgets('fits a small phone with large German text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      _app(const WrappedScreen(), locale: const Locale('de')),
    );
    await tester.pumpAndSettle();
    for (int i = 0; i < 7; i++) {
      expect(tester.takeException(), isNull);
      await tester.fling(find.byType(PageView), const Offset(-250, 0), 1500);
      await tester.pumpAndSettle();
    }
    expect(find.byType(WrappedSummaryCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('taps move forward and back', (tester) async {
    await tester.pumpWidget(_app(const WrappedScreen()));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(700, 500));
    await tester.pumpAndSettle();
    expect(find.text('Your year in numbers'), findsOneWidget);

    await tester.tapAt(const Offset(20, 500));
    await tester.pumpAndSettle();
    expect(find.text('Not you?'), findsOneWidget);
  });

  testWidgets('"Not you?" switches the player and remembers it', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const WrappedScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Not you?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mia'));
    await tester.pumpAndSettle();

    expect(find.text('Mia, this was your year in games!'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('wrapped_player'), 'mia');
  });

  testWidgets('asks who you are when it is a tie', (tester) async {
    await tester.pumpWidget(
      _app(
        const WrappedScreen(),
        matches: [
          _match(1, {'Finn': 1, 'Alex': 2}),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(WrappedPlayerPicker), findsOneWidget);

    await tester.tap(find.text('Finn'));
    await tester.pumpAndSettle();
    expect(find.text('Finn, this was your year in games!'), findsOneWidget);
  });

  testWidgets('shows a message without matches', (tester) async {
    await tester.pumpWidget(_app(const WrappedScreen(), matches: []));
    await tester.pumpAndSettle();
    expect(find.text('No matches yet'), findsOneWidget);
  });
}
