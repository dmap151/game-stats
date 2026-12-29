import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n_extension.dart';
import '../../../providers/wrapped_provider.dart';
import '../../../utils/wrapped_calculator.dart';
import '../../screens/wrapped_screen.dart';
import 'wrapped_style.dart';

/// Dashboard entry point; takes no space while Wrapped is unavailable.
class WrappedBanner extends ConsumerStatefulWidget {
  const WrappedBanner({super.key});

  @override
  ConsumerState<WrappedBanner> createState() => _WrappedBannerState();
}

class _WrappedBannerState extends ConsumerState<WrappedBanner> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The app can stay in memory past the end date, so check again on return.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(wrappedAvailableProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(wrappedAvailableProvider)) return const SizedBox.shrink();

    final l10n = context.l10n;
    final colors = wrappedTheme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Material(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: WrappedPiecesPainter(
            color: colors.secondary,
            piece: WrappedPiece.meeple,
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            iconColor: colors.secondary,
            textColor: colors.onPrimaryContainer,
            leading: MeepleIcon(size: 40, color: colors.secondary),
            title: Text(
              l10n.wrappedTitle(wrappedYear),
              style: wrappedDisplay(24, colors.onPrimaryContainer),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l10n.wrappedBannerSubtitle),
            ),
            trailing: const Icon(Icons.arrow_forward_rounded),
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute<void>(
                builder: (context) => const WrappedScreen(),
                fullscreenDialog: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
