import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n_extension.dart';
import '../../providers/providers.dart';
import '../../providers/wrapped_provider.dart';
import '../../services/wrapped_share_service.dart';
import '../../utils/game_image_helper.dart';
import '../../utils/wrapped_calculator.dart';
import '../widgets/wrapped/wrapped_avatar.dart';
import '../widgets/wrapped/wrapped_month_chart.dart';
import '../widgets/wrapped/wrapped_player_picker.dart';
import '../widgets/wrapped/wrapped_slide.dart';
import '../widgets/wrapped/wrapped_summary_card.dart';

/// Full-screen, swipeable recap of the year.
class WrappedScreen extends ConsumerStatefulWidget {
  const WrappedScreen({super.key});

  @override
  ConsumerState<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends ConsumerState<WrappedScreen> {
  final _controller = PageController();
  final _cardKey = GlobalKey();
  int _page = 0;
  bool _sharing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready =
        ref.watch(matchRecordsProvider).hasValue &&
        !ref.watch(playersProvider).isLoading &&
        !ref.watch(wrappedPlayerChoiceProvider).isLoading;
    final stats = ref.watch(wrappedStatsProvider);

    if (!ready || stats == null) {
      final hasPlayers = ref.watch(wrappedParticipantsProvider).isNotEmpty;
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.wrappedTitle(wrappedYear))),
        body: !ready
            ? const Center(child: CircularProgressIndicator())
            : hasPlayers
            ? const WrappedPlayerPicker()
            : Center(child: Text(context.l10n.noMatchesYet)),
      );
    }

    final slides = _buildSlides(context, stats);
    final page = _page.clamp(0, slides.length - 1);
    final colors = slides[page].colors;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: colors.background,
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, page, slides.length, colors.foreground),
              Expanded(
                child: GestureDetector(
                  onTapUp: (details) => _onTap(details, slides.length),
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (index) => setState(() => _page = index),
                    children: slides,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tapping the left third goes back, anywhere else goes on.
  void _onTap(TapUpDetails details, int slideCount) {
    final back =
        details.globalPosition.dx < MediaQuery.sizeOf(context).width / 3;
    final target = _page + (back ? -1 : 1);
    if (target < 0 || target >= slideCount) return;
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildHeader(BuildContext context, int page, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
      child: Row(
        children: [
          for (int i = 0; i < count; i++)
            Expanded(
              child: Container(
                height: 4,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: i <= page ? 1 : 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            color: color,
            tooltip: context.l10n.close,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  List<WrappedSlide> _buildSlides(BuildContext context, WrappedStats stats) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final WrappedColors blue = (
      background: scheme.primaryContainer,
      foreground: scheme.onPrimaryContainer,
    );
    final WrappedColors orange = (
      background: scheme.secondaryContainer,
      foreground: scheme.onSecondaryContainer,
    );
    final WrappedColors green = (
      background: scheme.tertiaryContainer,
      foreground: scheme.onTertiaryContainer,
    );
    final nemesis = stats.nemesis;
    final favouriteOpponent = stats.favouriteOpponent;
    final gameImages = GameImageHelper.resolveGameImages(
      stats.topGames.map((entry) => entry.game),
      ref.read(matchRecordsProvider).valueOrNull ?? const [],
    );

    return [
      WrappedSlide(
        colors: blue,
        title: l10n.wrappedTitle(wrappedYear),
        children: [
          WrappedAvatar(
            name: stats.player.name,
            imagePath: stats.player.imagePath,
            radius: 64,
          ),
          const SizedBox(height: 24),
          Text(
            l10n.wrappedIntro(stats.player.name),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: blue.foreground,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: blue.foreground),
            onPressed: _pickPlayer,
            child: Text(l10n.wrappedNotYou),
          ),
        ],
      ),
      WrappedSlide(
        colors: orange,
        title: l10n.wrappedNumbersTitle,
        children: [
          WrappedBigNumber(
            value: '${stats.matches}',
            label: l10n.matchesPlayed,
          ),
          WrappedBigNumber(
            value: '${stats.differentGames}',
            label: l10n.wrappedDifferentGames,
          ),
          WrappedBigNumber(
            value: '${stats.daysPlayed}',
            label: l10n.wrappedDaysPlayed,
          ),
        ],
      ),
      if (stats.topGames.isNotEmpty)
        WrappedSlide(
          colors: green,
          title: l10n.wrappedTopGamesTitle,
          children: [
            for (final (index, entry) in stats.topGames.indexed)
              WrappedRow(
                rank: index + 1,
                name: entry.game.name,
                imagePath: gameImages[entry.game.id],
                detail: l10n.matchCount(entry.count),
              ),
          ],
        ),
      if (stats.topCoPlayers.isNotEmpty)
        WrappedSlide(
          colors: blue,
          title: l10n.wrappedCoPlayersTitle,
          children: [
            for (final (index, entry) in stats.topCoPlayers.indexed)
              WrappedRow(
                rank: index + 1,
                name: entry.player.name,
                imagePath: entry.player.imagePath,
                detail: l10n.wrappedMatchesTogether(entry.count),
              ),
          ],
        ),
      if (stats.wins > 0)
        WrappedSlide(
          colors: orange,
          title: l10n.wrappedWinsTitle,
          children: [
            WrappedBigNumber(value: '${stats.wins}', label: l10n.winsCount),
            WrappedBigNumber(
              value: '${stats.winRatePercent}%',
              label: l10n.winRateLabel,
            ),
            WrappedBigNumber(
              value: '${stats.longestWinStreak}',
              label: l10n.wrappedWinStreak,
            ),
          ],
        ),
      if (nemesis != null || favouriteOpponent != null)
        WrappedSlide(
          colors: green,
          title: l10n.wrappedRivalsTitle,
          children: [
            if (nemesis != null)
              WrappedRow(
                name: nemesis.player.name,
                imagePath: nemesis.player.imagePath,
                detail: l10n.wrappedNemesis(nemesis.count),
              ),
            if (favouriteOpponent != null)
              WrappedRow(
                name: favouriteOpponent.player.name,
                imagePath: favouriteOpponent.player.imagePath,
                detail: l10n.wrappedBeaten(favouriteOpponent.count),
              ),
          ],
        ),
      WrappedSlide(
        colors: blue,
        title: l10n.wrappedRhythmTitle,
        children: [
          WrappedMonthChart(stats: stats, color: blue.foreground),
          const SizedBox(height: 24),
          WrappedBigNumber(
            value: DateFormat.MMMM(
              locale,
            ).format(DateTime(wrappedYear, stats.busiestMonth)),
            label: l10n.wrappedBusiestMonth,
          ),
          WrappedBigNumber(
            // 1 January 2024 was a Monday.
            value: DateFormat.EEEE(
              locale,
            ).format(DateTime(2024, 1, stats.favouriteWeekday)),
            label: l10n.wrappedFavouriteWeekday,
          ),
        ],
      ),
      WrappedSlide(
        colors: orange,
        children: [
          RepaintBoundary(
            key: _cardKey,
            child: WrappedSummaryCard(stats: stats),
          ),
          const SizedBox(height: 24),
          Builder(
            builder: (buttonContext) => FilledButton.icon(
              onPressed: _sharing ? null : () => _share(buttonContext),
              icon: const Icon(Icons.share_rounded),
              label: Text(l10n.wrappedShare),
            ),
          ),
        ],
      ),
    ];
  }

  void _pickPlayer() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: WrappedPlayerPicker(onPicked: () => Navigator.pop(sheetContext)),
      ),
    );
  }

  Future<void> _share(BuildContext buttonContext) async {
    final messenger = ScaffoldMessenger.of(context);
    final errorText = context.l10n.wrappedShareError;
    final box = buttonContext.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    setState(() => _sharing = true);
    try {
      final card =
          _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await card.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await ref
          .read(wrappedShareServiceProvider)
          .shareImage(data!.buffer.asUint8List(), origin: origin);
    } catch (e) {
      debugPrint('Error sharing wrapped: $e');
      messenger.showSnackBar(SnackBar(content: Text(errorText)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}
