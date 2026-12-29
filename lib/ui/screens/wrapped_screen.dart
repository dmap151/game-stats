import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n_extension.dart';
import '../../providers/providers.dart';
import '../../providers/wrapped_provider.dart';
import '../../services/wrapped_share_service.dart';
import '../../utils/game_image_helper.dart';
import '../../utils/wrapped_calculator.dart';
import '../widgets/wrapped/wrapped_avatar.dart';
import '../widgets/wrapped/wrapped_honeycomb.dart';
import '../widgets/wrapped/wrapped_motion.dart';
import '../widgets/wrapped/wrapped_player_picker.dart';
import '../widgets/wrapped/wrapped_slide.dart';
import '../widgets/wrapped/wrapped_style.dart';
import '../widgets/wrapped/wrapped_summary_card.dart';
import '../widgets/wrapped/wrapped_table.dart';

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

    final darkText =
        ThemeData.estimateBrightnessForColor(colors.foreground) ==
        Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: darkText ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Theme(
        data: wrappedTheme,
        child: Scaffold(
          body: Stack(
            children: [
              GestureDetector(
                onTapUp: (details) => _onTap(details, slides.length),
                child: PageView(
                  controller: _controller,
                  onPageChanged: (index) => setState(() => _page = index),
                  children: [
                    for (final (index, slide) in slides.indexed)
                      _buildPage(index, slide),
                  ],
                ),
              ),
              SafeArea(
                child: _buildHeader(
                  context,
                  page,
                  slides.length,
                  colors.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Backdrop whose pieces move slower than the slide while swiping.
  Widget _buildPage(int index, WrappedSlide slide) {
    return ColoredBox(
      color: slide.colors.background,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final position = _controller.position.haveDimensions
              ? _controller.page!
              : _page.toDouble();
          return CustomPaint(
            painter: WrappedPiecesPainter(
              color: slide.colors.accent,
              piece: slide.piece,
              splitColor: slide.splitColor,
              shift: index - position,
            ),
            child: child,
          );
        },
        child: slide,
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
    final scheme = wrappedTheme.colorScheme;
    final textTheme = wrappedTheme.textTheme;
    final locale = Localizations.localeOf(context).toString();
    final WrappedColors blue = (
      background: scheme.primaryContainer,
      foreground: scheme.onPrimaryContainer,
      accent: scheme.secondary,
    );
    final WrappedColors orange = (
      background: scheme.secondary,
      foreground: scheme.onSecondary,
      accent: scheme.secondaryContainer,
    );
    final WrappedColors forest = (
      background: scheme.tertiaryContainer,
      foreground: scheme.onTertiaryContainer,
      accent: scheme.tertiary,
    );
    final WrappedColors wood = (
      background: scheme.secondaryContainer,
      foreground: scheme.onSecondaryContainer,
      accent: scheme.secondary,
    );
    final WrappedColors green = (
      background: scheme.tertiary,
      foreground: scheme.onTertiary,
      accent: scheme.tertiaryContainer,
    );
    final WrappedColors red = (
      background: scheme.errorContainer,
      foreground: scheme.onErrorContainer,
      accent: scheme.error,
    );
    final WrappedColors night = (
      background: wrappedTheme.scaffoldBackgroundColor,
      foreground: scheme.onSurface,
      accent: scheme.secondary,
    );
    final nemesis = stats.nemesis;
    final favouriteOpponent = stats.favouriteOpponent;
    final gameImages = GameImageHelper.resolveGameImages(
      stats.topGames.map((entry) => entry.game),
      ref.read(matchRecordsProvider).valueOrNull ?? const [],
    );
    final topGame = stats.topGames.firstOrNull;

    return [
      WrappedSlide(
        colors: blue,
        piece: WrappedPiece.meeple,
        children: [
          Text('Wrapped', style: wrappedDisplay(34, blue.foreground)),
          WrappedReveal(
            child: FittedBox(
              child: Text(
                '$wrappedYear',
                style: wrappedDisplay(150, blue.accent),
              ),
            ),
          ),
          const SizedBox(height: 32),
          WrappedReveal(
            order: 2,
            child: CircleAvatar(
              radius: 62,
              backgroundColor: blue.accent,
              child: WrappedAvatar(
                name: stats.player.name,
                imagePath: stats.player.imagePath,
                radius: 56,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.wrappedIntro(stats.player.name),
            textAlign: TextAlign.center,
            style: wrappedDisplay(24, blue.foreground).copyWith(height: 1.2),
          ),
          const SizedBox(height: 12),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: blue.foreground),
            onPressed: _pickPlayer,
            child: Text(l10n.wrappedNotYou),
          ),
        ],
      ),
      WrappedSlide(
        colors: orange,
        piece: WrappedPiece.die,
        title: l10n.wrappedNumbersTitle,
        children: [
          WrappedHugeNumber(
            value: stats.matches,
            label: l10n.matchesPlayed,
            color: orange.foreground,
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(
                child: WrappedReveal(
                  order: 3,
                  child: WrappedTile(
                    value: stats.differentGames,
                    label: l10n.wrappedDifferentGames,
                    tilt: -.06,
                    background: scheme.primaryContainer,
                    foreground: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: WrappedReveal(
                  order: 5,
                  child: WrappedTile(
                    value: stats.daysPlayed,
                    label: l10n.wrappedDaysPlayed,
                    tilt: .05,
                    background: scheme.surface,
                    foreground: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      if (topGame != null)
        WrappedSlide(
          colors: forest,
          piece: WrappedPiece.hex,
          title: l10n.wrappedTopGamesTitle,
          children: [
            WrappedReveal(
              child: WrappedSpotlight(
                name: topGame.game.name,
                imagePath: gameImages[topGame.game.id],
                detail: l10n.matchCount(topGame.count),
                ring: forest.accent,
                foreground: forest.foreground,
                radius: 60,
              ),
            ),
            const SizedBox(height: 20),
            for (final (index, entry) in stats.topGames.indexed.skip(1))
              WrappedReveal(
                order: index + 1,
                child: WrappedGameBar(
                  rank: index + 1,
                  entry: entry,
                  maxCount: topGame.count,
                  imagePath: gameImages[entry.game.id],
                  colors: forest,
                ),
              ),
          ],
        ),
      if (stats.topCoPlayers.isNotEmpty)
        WrappedSlide(
          colors: wood,
          piece: WrappedPiece.meeple,
          title: l10n.wrappedCoPlayersTitle,
          children: [WrappedTable(stats: stats, colors: wood)],
        ),
      if (stats.wins > 0)
        WrappedSlide(
          colors: green,
          piece: WrappedPiece.die,
          title: l10n.wrappedWinsTitle,
          children: [
            WrappedHugeNumber(
              value: stats.wins,
              label: '${l10n.winRateLabel}: ${stats.winRatePercent}%',
              color: green.foreground,
            ),
            const SizedBox(height: 40),
            // One meeple per win in a row, as long as they fit comfortably.
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                for (int i = 0; i < stats.longestWinStreak && i < 14; i++)
                  WrappedReveal(
                    order: i,
                    child: MeepleIcon(size: 40, color: green.accent),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${l10n.wrappedWinStreak}: ${stats.longestWinStreak}',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(color: green.foreground),
            ),
          ],
        ),
      if (nemesis != null || favouriteOpponent != null)
        WrappedSlide(
          colors: nemesis != null ? red : blue,
          piece: WrappedPiece.meeple,
          splitColor: nemesis != null && favouriteOpponent != null
              ? blue.background
              : null,
          title: l10n.wrappedRivalsTitle,
          children: [
            if (nemesis != null)
              WrappedReveal(
                child: WrappedSpotlight(
                  name: nemesis.player.name,
                  imagePath: nemesis.player.imagePath,
                  detail: l10n.wrappedNemesis(nemesis.count),
                  ring: red.accent,
                  foreground: red.foreground,
                ),
              ),
            if (nemesis != null && favouriteOpponent != null)
              const SizedBox(height: 64),
            if (favouriteOpponent != null)
              WrappedReveal(
                order: 3,
                child: WrappedSpotlight(
                  name: favouriteOpponent.player.name,
                  imagePath: favouriteOpponent.player.imagePath,
                  detail: l10n.wrappedBeaten(favouriteOpponent.count),
                  ring: scheme.primary,
                  foreground: blue.foreground,
                ),
              ),
          ],
        ),
      WrappedSlide(
        colors: night,
        piece: WrappedPiece.hex,
        title: l10n.wrappedRhythmTitle,
        children: [
          WrappedHoneycomb(stats: stats, colors: night),
          const SizedBox(height: 32),
          for (final (label, value) in [
            (
              l10n.wrappedBusiestMonth,
              DateFormat.MMMM(
                locale,
              ).format(DateTime(wrappedYear, stats.busiestMonth)),
            ),
            (
              l10n.wrappedFavouriteWeekday,
              // 1 January 2024 was a Monday.
              DateFormat.EEEE(
                locale,
              ).format(DateTime(2024, 1, stats.favouriteWeekday)),
            ),
          ]) ...[
            Text(label, style: textTheme.titleSmall),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: wrappedDisplay(40, night.accent)),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
      WrappedSlide(
        colors: blue,
        piece: WrappedPiece.die,
        children: [
          WrappedReveal(
            child: RepaintBoundary(
              key: _cardKey,
              child: WrappedSummaryCard(stats: stats),
            ),
          ),
          const SizedBox(height: 16),
          Builder(
            builder: (buttonContext) => FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.secondary,
                foregroundColor: scheme.onSecondary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
              ),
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

  /// Puts the card on a coloured margin so its rounded corners aren't see-through.
  Future<ui.Image> _withBackground(ui.Image card) async {
    const margin = 48;
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(wrappedTheme.colorScheme.primaryContainer, BlendMode.src)
      ..drawImage(card, Offset(margin.toDouble(), margin.toDouble()), Paint());
    final picture = recorder.endRecording();
    final result = await picture.toImage(
      card.width + 2 * margin,
      card.height + 2 * margin,
    );
    picture.dispose();
    card.dispose();
    return result;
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
      final image = await _withBackground(await card.toImage(pixelRatio: 3));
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
